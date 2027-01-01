//! search-library: ISBN から図書館の蔵書状況と通販の価格を横断チェックする CLI。
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buffer: [256]u8 = undefined;
    var file_writer: std.Io.File.Writer = .init(.stdout(), init.io, &buffer);
    const stdout = &file_writer.interface;

    try stdout.print("search-library: 環境構築の確認用。ここから実装を始める\n", .{});
    try stdout.flush();
}

test "環境構築の確認" {
    try std.testing.expect(true);
}
