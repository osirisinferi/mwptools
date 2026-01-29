const std = @import("std");

pub const Parser = struct {
    const RADIO_ADDRESS: u8 = 0xea;
    const MSP_SYNC: u8 = 0xc8;
    const TELEMETRY_RX_PACKET_SIZE: u8 = 128;

    const ATTITODEG: comptime_float = 57.29578 / 10000.0;

    const SRFMODE0 = [_]u16{ 4, 50, 150 };
    const SRFMODE2 = [_]u16{ 4, 25, 50, 100, 150, 200, 250, 500, 1000 };
    const SRFMODE3 = [_]u16{ 4, 25, 50, 100, 150, 200, 250, 333, 500, 250, 500, 500, 1000 };

    const SUPTXPWR = [_]u16{ 10, 25, 50, 100, 250, 500, 1000, 2000 };

    const FuncCode = enum(u8) {
        Zero = 0,
        GPS_Id = 0x02,
        Vario_Id = 0x07,
        Bat_Id = 0x08,
        BaroAlt_Id = 0x09,
        Airspeed_Id = 0x0a,
        LinkStats_Id = 0x14,
        Atti_Id = 0x1e,
        FM_Id = 0x21,
        Dev_Id = 0x29,
        Radio_Id = 0x3a,
        Ardupoint_Id = 0x80,
    };

    const State = enum {
        Addr,
        Len,
        Func,
        Data,
        Crc,
    };

    pub const ParserAction = enum(u8) { DISPLAY, CONVERT, REWRITE };
    pub const ParserExtra = union {
        f: [2]f64,
        s: []const u8,
        u: usize,
    };

    len: u8,
    count: u8,
    crc: u8,
    state: State,
    func: FuncCode,
    payload: [256]u8,
    rftype: u8,

    pub fn init() @This() {
        return .{
            .len = 0,
            .count = 0,
            .crc = 0,
            .state = State.Addr,
            .func = FuncCode.Zero,
            .payload = .{0} ** 256,
            .rftype = 0,
        };
    }

    fn crc8_dvb_s2(c: u8, a: u8) u8 {
        var crc = c;
        crc ^= a;
        for (0..8) |_| {
            if ((crc & 0x80) != 0) {
                crc = (crc << 1) ^ 0xd5;
            } else {
                crc <<= 1;
            }
        }
        return crc;
    }

    fn reset(self: *@This()) void {
        self.len = 0;
        self.count = 0;
        self.crc = 0;
        self.func = FuncCode.Zero;
        self.state = State.Addr;
        self.rftype = 0;
    }

    pub fn parse(self: *@This(), data: []u8, offset: ?*f64, op: ParserAction, writer: *std.Io.Writer, args: ParserExtra) !void {
        for (data) |e| {
            switch (self.state) {
                State.Addr => {
                    if (e == RADIO_ADDRESS or e == MSP_SYNC) {
                        self.reset();
                        self.state = State.Len;
                    }
                },
                State.Len => {
                    if (e > 2 and e < TELEMETRY_RX_PACKET_SIZE - 2) {
                        self.state = State.Func;
                        self.len = e - 2; // exclude type and crc (i.e. payload only)
                    } else {
                        self.reset();
                    }
                },
                State.Func => {
                    self.state = State.Data;
                    self.func = @as(FuncCode, @enumFromInt(e));
                    self.crc = crc8_dvb_s2(0, e);
                },
                State.Data => {
                    self.payload[self.count] = e;
                    self.crc = crc8_dvb_s2(self.crc, e);
                    self.count += 1;
                    if (self.count == self.len) {
                        self.state = State.Crc;
                    }
                },

                State.Crc => {
                    if (e == self.crc) {
                        if (op == .DISPLAY) {
                            try self.describe(writer, offset, args);
                        } else {
                            try self.rewrite(writer, offset, args);
                        }
                    } else {
                        var fbuf: [256]u8 = undefined;
                        const fstr = try std.fmt.bufPrint(&fbuf, "CRC fail type={} len={} calc-crc={} msg-crc={} framelength={}", .{
                            self.func,
                            self.len,
                            self.crc,
                            e,
                            data.len,
                        });
                        if (offset) |x| {
                            std.debug.print("{d:7.2}s: ", .{x.*});
                        }
                        std.debug.print("{s}\n", .{fstr});
                    }
                    self.reset();
                },
            }
        }
    }

    pub fn rewrite(self: *@This(), iowr: *std.Io.Writer, offset: ?*f64, args: ParserExtra) !void {
        const Header = packed struct {
            offset: f64,
            ulen: u16,
            dirn: u8,
        };

        var pl = self.payload;
        var buf: [1024]u8 = undefined;
        buf[0] = RADIO_ADDRESS;
        buf[1] = self.len + 2;
        buf[2] = @intFromEnum(self.func);
        var crc: u8 = self.crc;

        if (self.func == .GPS_Id) {
            const dlat = args.f[0];
            const dlon = args.f[1];
            var ival: i32 = @as(i32, std.mem.readInt(i32, self.payload[0..4], .big));
            var lat: f64 = @as(f64, @floatFromInt(ival)) / 1e7;
            ival = @as(i32, std.mem.readInt(i32, self.payload[4..8], .big));
            var lon: f64 = @as(f64, @floatFromInt(ival)) / 1e7;
            lat += dlat;
            lon += dlon;
            ival = @as(i32, @intFromFloat(lat * 1e7));
            std.mem.writeInt(i32, pl[0..4], ival, .big);
            ival = @as(i32, @intFromFloat(lon * 1e7));
            std.mem.writeInt(i32, pl[4..8], ival, .big);
            crc = crc8_dvb_s2(0, buf[2]);
            for (pl[0..self.len]) |e| {
                crc = crc8_dvb_s2(crc, e);
            }
        }
        @memcpy(buf[3 .. self.len + 3], pl[0..self.len]);
        buf[3 + self.len] = crc;

        const hdr = Header{ .offset = offset.?.*, .ulen = self.len + 4, .dirn = 'i' };
        const phdr = std.mem.asBytes(&hdr);
        try iowr.writeAll(phdr[0..11]);
        try iowr.writeAll(buf[0 .. self.len + 4]);
    }

    pub fn describe(self: *@This(), writer: *std.Io.Writer, offset: ?*f64, args: anytype) !void {
        _ = args;
        var fbuf: [1024]u8 = undefined;
        var sptr: []u8 = undefined;
        switch (self.func) {
            FuncCode.GPS_Id => {
                if (self.count == 15) {
                    var ival: i32 = @as(i32, std.mem.readInt(i32, self.payload[0..4], .big));
                    const lat: f64 = @as(f64, @floatFromInt(ival)) / 1e7;

                    ival = @as(i32, std.mem.readInt(i32, self.payload[4..8], .big));
                    const lon: f64 = @as(f64, @floatFromInt(ival)) / 1e7;
                    var v16: u16 = @as(u16, std.mem.readInt(u16, self.payload[8..10], .big));
                    var gspeed: f64 = 0.0;
                    if (v16 != 0xffff) {
                        gspeed = @as(f64, @floatFromInt(v16)) / 36.0;
                    }
                    v16 = @as(u16, std.mem.readInt(u16, self.payload[10..12], .big));
                    var hdr: f64 = 0.0;
                    if (v16 != 0xffff) {
                        hdr = @as(f64, @floatFromInt(v16)) / 100.0;
                    }
                    const alt: i16 = @as(i16, std.mem.readInt(i16, self.payload[12..14], .big)) - 1000;

                    sptr = try std.fmt.bufPrint(&fbuf, "GPS: {d:.6} {d:.6} {}m {d:.1}m/s {d:.1}° {} sats", .{
                        lat,
                        lon,
                        alt,
                        gspeed,
                        hdr,
                        self.payload[14],
                    });
                } else {
                    sptr = @constCast("GPS decode error");
                }
            },
            FuncCode.Vario_Id => {
                if (self.count == 2) {
                    const vario: i16 = @as(i16, std.mem.readInt(i16, self.payload[0..2], .big));
                    sptr = try std.fmt.bufPrint(&fbuf, "VARIO {d} cm/s", .{vario});
                } else {
                    sptr = @constCast("Vario decode error");
                }
            },
            FuncCode.Bat_Id => {
                if (self.count > 6) {
                    var v16: u16 = @as(u16, std.mem.readInt(u16, self.payload[0..2], .big));
                    var volts: f64 = 0.0;
                    if (v16 != 0xffff) {
                        volts = @as(f64, @floatFromInt(v16)) / 10.0;
                    }
                    v16 = @as(u16, std.mem.readInt(u16, self.payload[2..4], .big));
                    var amps: f64 = 0.0;
                    if (v16 != 0xffff) {
                        amps = @as(f64, @floatFromInt(v16)) / 10.0;
                    }
                    const capa: u32 = (@as(u32, self.payload[4]) << 16) |
                        (@as(u32, self.payload[5]) << 8) | @as(u32, self.payload[6]);

                    var pct: []u8 = undefined;
                    if (self.count > 7) {
                        var pctbuf: [32]u8 = undefined;
                        pct = try std.fmt.bufPrint(&pctbuf, " {d}%", .{self.payload[7]});
                    } else {
                        pct = "";
                    }
                    sptr = try std.fmt.bufPrint(&fbuf, "BAT: {d:.2}V {d:.2}A {d}mah{s}", .{ volts, amps, capa, pct });
                } else {
                    sptr = @constCast("BAT_ID decode error");
                }
            },
            FuncCode.BaroAlt_Id => {
                if (self.count > 1) {
                    var baroalt: f64 = 0.0;
                    var barovario: f64 = 0.0;

                    const baroraw: u16 = @as(u16, std.mem.readInt(u16, self.payload[0..2], .big));
                    if ((baroraw & 0x8000) == 0x8000) {
                        baroalt = @as(f64, @floatFromInt((baroraw & 0x7fff)));
                    } else {
                        baroalt = @as(f64, @floatFromInt(baroraw)) / 10.0 - 1000.0;
                    }
                    if (self.count == 4) {
                        const variob: i16 = @as(i16, std.mem.readInt(i16, self.payload[2..4], .big));
                        barovario = @as(f64, @floatFromInt(variob)) / 100.0;
                        sptr = try std.fmt.bufPrint(&fbuf, "BAROALTV {d:.2} m {d:.1}cm/s", .{ baroalt, barovario });
                    } else {
                        sptr = try std.fmt.bufPrint(&fbuf, "BAROALT {d:.2} m", .{baroalt});
                    }
                } else {
                    sptr = @constCast("BAROAlt decode error");
                }
            },
            FuncCode.Airspeed_Id => {
                if (self.count == 2) {
                    const iaspd = @as(u16, std.mem.readInt(u16, self.payload[0..2], .big));
                    const asp: f64 = @as(f64, @floatFromInt(iaspd)) / 36.0;
                    sptr = try std.fmt.bufPrint(&fbuf, "Airspeed {} m/s", .{asp});
                } else {
                    sptr = @constCast("AIRSPEED decode error");
                }
            },
            FuncCode.LinkStats_Id => {
                if (self.count == 10) {
                    var smode: []u8 = undefined;
                    const rfidx: usize = @as(usize, self.payload[5]);
                    if (self.rftype < 2 and rfidx >= SRFMODE0.len and rfidx < SRFMODE2.len) {
                        self.rftype = 2;
                    }

                    if (self.rftype < 3 and rfidx >= SRFMODE2.len and rfidx < SRFMODE3.len) {
                        self.rftype = 3;
                    }

                    var rfbuf: [32]u8 = undefined;
                    switch (self.rftype) {
                        2 => {
                            if (rfidx < SRFMODE2.len) {
                                smode = try std.fmt.bufPrint(&rfbuf, "{d}", .{SRFMODE2[rfidx]});
                            }
                        },
                        3 => {
                            if (rfidx < SRFMODE3.len) {
                                smode = try std.fmt.bufPrint(&rfbuf, "{d}", .{SRFMODE3[rfidx]});
                            }
                        },
                        else => {
                            if (rfidx < SRFMODE0.len) {
                                smode = try std.fmt.bufPrint(&rfbuf, "{d}", .{SRFMODE0[rfidx]});
                            }
                        },
                    }

                    var txbuf: [32]u8 = undefined;
                    var txpwr: []u8 = undefined;
                    if (@as(u32, self.payload[6]) < SUPTXPWR.len) {
                        txpwr = try std.fmt.bufPrint(&txbuf, "{d}mW", .{SUPTXPWR[self.payload[6]]});
                    } else {
                        txpwr = @constCast("??");
                    }
                    sptr = try std.fmt.bufPrint(&fbuf, "LINKSTATS: rssi1 {d} rssi2 {d} UpLQ {d} UpSNR {d} ActAnt {d} RFMode {s}Hz TXPwr {s} DnRSSI {d} DnLQ {d} DnSNR {d}", .{
                        self.payload[0],
                        self.payload[1],
                        self.payload[2],
                        self.payload[3],
                        self.payload[4],
                        smode,
                        txpwr,
                        self.payload[7],
                        self.payload[8],
                        self.payload[9],
                    });
                } else {
                    sptr = @constCast("LINKSTAT_ID decode error");
                }
            },
            FuncCode.Atti_Id => {
                if (self.count > 5) {
                    var ival: i16 = @as(i16, std.mem.readInt(i16, self.payload[0..2], .big));
                    const pitch: f64 = @as(f64, @floatFromInt(ival)) * ATTITODEG;
                    ival = @as(i16, std.mem.readInt(i16, self.payload[2..4], .big));
                    const roll: f64 = @as(f64, @floatFromInt(ival)) * ATTITODEG;
                    ival = @as(i16, std.mem.readInt(i16, self.payload[4..6], .big));

                    const yaw: f64 = @mod((@as(f64, @floatFromInt(ival)) * ATTITODEG + 180.0), 360.0);
                    sptr = try std.fmt.bufPrint(&fbuf, "ATTI: p {d:.2} r {d:.2} y {d:.2}", .{ pitch, roll, yaw });
                } else {
                    sptr = @constCast("ATTI failed to decide");
                }
            },
            FuncCode.FM_Id => {
                const ptr0: [*:0]u8 = @ptrCast(&self.payload);
                sptr = try std.fmt.bufPrint(&fbuf, "FM: {s}", .{ptr0});
            },
            FuncCode.Dev_Id => {
                const ptr0: [*:0]u8 = @ptrCast(&self.payload);
                sptr = try std.fmt.bufPrint(&fbuf, "DEV: {s}", .{ptr0});
            },
            FuncCode.Radio_Id => {
                if (self.count > 10) {
                    if (self.payload[0] == RADIO_ADDRESS and self.payload[2] == 0x10) {
                        const update: u32 = @divTrunc(@as(u32, std.mem.readInt(u32, self.payload[3..7], .big)), 10);
                        const ioffset: i32 = @divTrunc(@as(i32, std.mem.readInt(i32, self.payload[7..11], .big)), 10);
                        sptr = try std.fmt.bufPrint(&fbuf, "RADIO: rate {d}us offset {d}us", .{ update, ioffset });
                    } else {
                        sptr = @constCast("RADIO: failed to decode");
                    }
                } else {
                    sptr = @constCast("RADIO: failed to decode");
                }
            },
            FuncCode.Ardupoint_Id => {
                sptr = try std.fmt.bufPrint(&fbuf, "ARDUPILOT_RESP: {d} bytes", .{self.len});
            },
            else => {
                sptr = try std.fmt.bufPrint(&fbuf, "Unknown function {any}", .{self.func});
            },
        }
        if (offset) |x| {
            try writer.print("{d:7.2}s: ", .{x.*});
        }
        try writer.print("{s}\n", .{sptr});
    }
};
