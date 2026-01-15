const std = @import("std");
const rdr = @import("reader");
const parser = @import("parser").Parser;

const config = @import("config");
const argsParser = @import("args");

const native_os = @import("builtin").os.tag;

pub fn readLog(arg: []const u8, stdout: *std.Io.Writer, alloc: std.mem.Allocator) !void {
    var p = parser.init();
    var l = try rdr.LogReader.init(arg);
    defer l.deinit();

    const f = l.getFile();
    var read_buf: [32 * 1024]u8 = undefined;
    var wrapper = f.reader(&read_buf);
    const reader: *std.Io.Reader = &wrapper.interface;

    try l.set_reader(reader);

    var rbuf: [4096]u8 = undefined;
    var offset: f64 = 0.0;
    while (l.next(reader, alloc, rbuf[0..], &offset)) |rd| {
        try p.parse(stdout, rbuf[0..rd], &offset);
    } else |err| {
        if (err != error.EndOfStream)
            std.debug.print("Read error {any}\n", .{err});
    }
}

const BANNER = "crsfparser [options] [fileles..]|-";

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const alloc = gpa.allocator();

    var buffer: [32 * 1024]u8 = undefined;
    var writer = std.fs.File.stdout().writer(&buffer);
    const stdout = &writer.interface;

    const Options = struct {
        version: bool = false,
        help: bool = false,

        pub const shorthands = .{
            .h = "help",
            .v = "version",
        };

        pub const meta = .{
            .option_docs = .{
                .version = "show version",
                .help = "this help",
            },
        };
    };

    const options = argsParser.parseForCurrentProcess(Options, alloc, .print) catch return;
    defer options.deinit();

    if (options.options.version) {
        std.debug.print("crsfparser: {s}\n", .{config.version});
        return;
    }
    defer stdout.flush() catch unreachable;

    if (options.options.help) {
        try argsParser.printHelp(Options, BANNER, stdout);
        return;
    }

    if (options.positionals.len > 0) {
        for (options.positionals) |arg| {
            try readLog(@ptrCast(@constCast(arg)), stdout, alloc);
        }
    } else {
        if (native_os != .windows) {
            if (std.posix.isatty(std.posix.STDIN_FILENO)) {
                std.debug.print(BANNER ++ "\n", .{});
            } else {
                try readLog("-", stdout, alloc);
            }
        } else {
            std.debug.print(BANNER ++ "\n", .{});
        }
    }
}
