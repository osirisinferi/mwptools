const std = @import("std");

pub const Header = packed struct {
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

pub fn convert(iowr: *std.Io.Writer, hdr: *Header, rd: usize, rbuf: []u8, suffix: []const u8, alloc: std.mem.Allocator) !void {
    if (std.mem.eql(u8, "raw", suffix)) {
        try iowr.writeAll(rbuf[0..rd]);
    } else if (std.mem.eql(u8, "mwpv2", suffix)) {
        const phdr = std.mem.asBytes(hdr);
        try iowr.writeAll(phdr[0..11]);
        try iowr.writeAll(rbuf[0..rd]);
    } else if (std.mem.eql(u8, "json", suffix)) {
        const b64 = std.base64.Base64Encoder.init(std.base64.standard_alphabet_chars, '=');
        const bsize = b64.calcSize(rd);
        const bbuf = try alloc.alloc(u8, bsize);
        const encoded = b64.encode(bbuf, rbuf[0..rd]);
        defer alloc.free(bbuf);
        const jsrec: JSRec = .{
            .stamp = hdr.offset,
            .length = @intCast(rd),
            .direction = hdr.dirn,
            .rawdata = @constCast(encoded),
        };
        const fmt = std.json.fmt(jsrec, .{});
        var swriter = std.Io.Writer.Allocating.init(alloc);
        try fmt.format(&swriter.writer);
        const json_string = try swriter.toOwnedSlice();
        try iowr.print("{s}\n", .{json_string});
        alloc.free(json_string);
    }
}

pub const LogReader = struct {
    start: std.Io.Timestamp,
    file: std.Io.File,
    typ: Ftype,

    pub fn init(fname: []const u8, io: std.Io) !@This() {
        var f: std.Io.File = undefined;
        var typ: Ftype = .RAW;
        if (std.mem.eql(u8, fname, "-")) {
            f = std.Io.File.stdin();
            typ = .STDIN;
        } else {
            f = try std.Io.Dir.openFile(std.Io.Dir.cwd(), io, fname, .{ .mode = .read_only });
        }

        return .{
            .file = f,
            .typ = typ,
            .start = std.Io.Timestamp.now(io, .awake),
        };
    }

    pub fn deinit(self: *@This(), io: std.Io) void {
        if (self.typ != .STDIN) {
            self.file.close(io);
        }
    }

    pub fn getFile(self: @This()) std.Io.File {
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

    pub fn next(self: *@This(), io: std.Io, reader: *std.Io.Reader, alloc: std.mem.Allocator, rbuf: []u8, hdr: *Header) !usize {
        var rd: usize = 0;

        switch (self.typ) {
            .STDIN, .RAW => {
                const now = std.Io.Timestamp.now(io, .awake);
                const iet = std.Io.Timestamp.durationTo(self.start, now);
                rd = try reader.readSliceShort(rbuf[0..64]);
                const et: f64 = @floatFromInt(std.Io.Duration.toNanoseconds(iet));
                hdr.*.offset = et / 1e9;
                hdr.*.ulen = @intCast(rd);
                hdr.*.dirn = 'i';
            },
            .MWP2 => {
                const phdr = std.mem.asBytes(hdr);
                const rlen = try reader.readSliceShort(phdr[0..11]);
                if (rlen == 11) {
                    rd = try reader.readSliceShort(rbuf[0..hdr.ulen]);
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
                hdr.*.offset = v.stamp;
                hdr.*.ulen = @intCast(rd);
                hdr.*.dirn = v.direction;
            },
        }
        if (rd == 0) {
            return error.EndOfStream;
        } else {
            return rd;
        }
    }
};
