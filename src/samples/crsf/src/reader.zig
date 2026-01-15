const std = @import("std");

const Header = packed struct {
    offset: f64,
    ulen: u16,
    dirn: u8,
};

pub const JSRec = struct {
    stamp: f64,
    length: u16,
    direction: u8,
    rawdata: []u8,
};

const Ftype = enum {
    STDIN,
    RAW,
    MWP2,
    JSON,
};

pub const LogReader = struct {
    start: std.time.Instant,
    file: std.fs.File,
    typ: Ftype,

    pub fn init(fname: []const u8) !@This() {
        var f: std.fs.File = undefined;
        var typ: Ftype = .RAW;
        if (std.mem.eql(u8, fname, "-")) {
            f = std.fs.File.stdin();
            typ = .STDIN;
        } else {
            f = try std.fs.cwd().openFile(fname, .{ .mode = .read_only });
        }
        return .{
            .file = f,
            .typ = typ,
            .start = try std.time.Instant.now(),
        };
    }

    pub fn deinit(self: *@This()) void {
        if (self.typ != .STDIN) {
            self.file.close();
        }
    }

    pub fn getFile(self: @This()) std.fs.File {
        return self.file;
    }

    pub fn set_reader(self: *@This(), reader: *std.Io.Reader) !void {
        if (self.typ != .STDIN) {
            const sbuf = try reader.peek(3);
            if (sbuf[0] == 0x76 and sbuf[1] == 0x32 and sbuf[2] == 0xa) {
                self.typ = .MWP2;
                reader.toss(3);
            } else if (std.mem.eql(u8, sbuf, "{\"s")) {
                self.typ = .JSON;
            }
        }
        std.debug.print("Reader set to {any}\n", .{self.typ});
    }

    pub fn next(self: *@This(), reader: *std.Io.Reader, alloc: std.mem.Allocator, rbuf: []u8, offset: *f64) !usize {
        var rd: usize = 0;

        switch (self.typ) {
            .STDIN, .RAW => {
                const now = try std.time.Instant.now();
                const iet = now.since(self.start);
                const et: f64 = @floatFromInt(iet);
                offset.* = et / std.time.ns_per_s;
                rd = try reader.readSliceShort(rbuf[0..64]);
            },
            .MWP2 => {
                var hdr: Header = undefined;
                const phdr = std.mem.asBytes(&hdr);
                const rlen = try reader.readSliceShort(phdr[0..11]);
                if (rlen == 11) {
                    rd = try reader.readSliceShort(rbuf[0..hdr.ulen]);
                    offset.* = hdr.offset;
                }
            },
            .JSON => {
                const line = try reader.takeDelimiterExclusive('\n');
                reader.toss(1);
                const rec = try std.json.parseFromSlice(JSRec, alloc, line, .{});
                const v = rec.value;
                try std.base64.standard.Decoder.decode(rbuf[0..], v.rawdata);
                rec.deinit();
                rd = v.length;
                offset.* = v.stamp;
            },
        }
        if (rd == 0) {
            return error.EndOfStream;
        } else {
            return rd;
        }
    }
};
