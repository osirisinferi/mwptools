const std = @import("std");
const rdr = @import("reader");
const parser = @import("parser").Parser;

const config = @import("config");

const native_os = @import("builtin").os.tag;

pub fn readLog(io: std.Io, alloc: std.mem.Allocator, fname: []const u8, op: parser.ParserAction, iowr: *std.Io.Writer, args: parser.ParserExtra) !void {
    var p = parser.init();
    var l = try rdr.LogReader.init(fname, io);
    defer l.deinit(io);

    const f = l.getFile();
    var read_buf: [32 * 1024]u8 = undefined;
    var wrapper = f.reader(io, &read_buf);
    const reader: *std.Io.Reader = &wrapper.interface;

    try l.set_reader(reader);

    var rbuf: [4096]u8 = undefined;
    var hdr: rdr.Header = undefined;
    var offset: f64 = 0.0;
    while (l.next(io, reader, alloc, rbuf[0..], &hdr)) |rd| {
        if (op == .CONVERT) {
            try rdr.convert(iowr, &hdr, rd, &rbuf, args.s, alloc);
        } else {
            offset = hdr.offset;
            try p.parse(rbuf[0..rd], &offset, op, iowr, args);
        }
    } else |err| {
        if (err != error.EndOfStream)
            std.debug.print("Read error {any}\n", .{err});
    }
}

pub fn main(init: std.process.Init) !void {
    const help_str =
        \\Usage: crsfparser [options] [file|-]
        \\ Options:
        \\  -v, --version         show version
        \\  -h, --help            this help
        \\
        \\  --out file            output file for rewrite / convert
        \\  --convert format      new file type [mwpv2, json, raw]
        \\  --rewrite dlat,dlon   rewrite data with dlat, dlon offsets
    ;

    var buffer: [32 * 1024]u8 = undefined;
    var iowr: *std.Io.Writer = undefined;

    const args = try init.minimal.args.toSlice(init.arena.allocator());
    if (args.len > 1) {
        var op: parser.ParserAction = .DISPLAY;
        var ifile: ?*[]const u8 = null;
        var ofile: ?*[]const u8 = null;
        var fmt: ?*[]const u8 = null;
        var ia: usize = 1;
        var diff = [2]f64{ 0, 0 };

        while (ia < args.len) {
            if (std.mem.eql(u8, "-v", args[ia]) or std.mem.eql(u8, "--version", args[ia])) {
                std.debug.print("crsfparser: {s}\n", .{config.version});
                return;
            }
            if (std.mem.eql(u8, "-h", args[ia]) or std.mem.eql(u8, "--help", args[ia])) {
                std.debug.print(help_str ++ "\n", .{});
                return;
            }

            if (std.mem.eql(u8, "--convert", args[ia])) {
                ia += 1;
                fmt = @ptrCast(@constCast(&args[ia]));
                op = .CONVERT;
            } else if (std.mem.eql(u8, "--out", args[ia])) {
                ia += 1;
                ofile = @ptrCast(@constCast(&args[ia]));
            } else if (std.mem.eql(u8, "--rewrite", args[ia])) {
                ia += 1;
                op = .REWRITE;
                var it = std.mem.splitAny(u8, args[ia], ",");
                diff[0] = try std.fmt.parseFloat(f64, it.next().?);
                diff[1] = try std.fmt.parseFloat(f64, it.next().?);
            } else {
                ifile = @ptrCast(@constCast(&args[ia]));
            }
            ia += 1;
        }

        if (ifile == null) {
            return error.FileNotFound;
        }
        if ((op == .CONVERT or op == .REWRITE) and ofile == null) {
            return error.Unexpected;
        }

        switch (op) {
            .DISPLAY => {
                var writer = std.Io.File.stdout().writer(init.io, &buffer);
                iowr = &writer.interface;
                try readLog(init.io, init.gpa, ifile.?.*, op, iowr, parser.ParserExtra{ .u = 0 });
            },
            .CONVERT => {
                const of = try std.Io.Dir.createFile(std.Io.Dir.cwd(), init.io, ofile.?.*, .{});
                var writer = of.writer(init.io, &buffer);
                iowr = &writer.interface;
                if (std.mem.eql(u8, fmt.?.*, "mwpv2")) {
                    try iowr.writeAll("v2\n");
                }
                try readLog(init.io, init.gpa, ifile.?.*, op, iowr, parser.ParserExtra{ .s = fmt.?.* });
            },
            .REWRITE => {
                const of = try std.Io.Dir.createFile(std.Io.Dir.cwd(), init.io, ofile.?.*, .{});
                var writer = of.writer(init.io, &buffer);
                iowr = &writer.interface;
                try iowr.writeAll("v2\n");
                try readLog(init.io, init.gpa, ifile.?.*, op, iowr, parser.ParserExtra{ .f = diff });
            },
        }
        defer iowr.flush() catch unreachable;
    } else {
        if (native_os != .windows) {
            if (try std.Io.File.isTty(std.Io.File.stdin(), init.io)) {
                std.debug.print(help_str ++ "\n", .{});
            } else {
                var writer = std.Io.File.stdout().writer(init.io, &buffer);
                iowr = &writer.interface;
                try readLog(init.io, init.gpa, "-", .DISPLAY, iowr, parser.ParserExtra{ .u = 0 });
            }
        } else {
            std.debug.print(help_str ++ "\n", .{});
        }
    }
}
