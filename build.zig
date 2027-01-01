const std = @import("std");

// ビルドの定義。`zig build` が読み、下の各ステップ(run / test)を実行する。
pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // CLI の実行ファイル。成果物は zig-out/bin/search-library に置かれる
    const exe = b.addExecutable(.{
        .name = "search-library",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    b.installArtifact(exe);

    // zig build run -- <引数>
    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();
    const run_step = b.step("run", "CLI を実行する");
    run_step.dependOn(&run_cmd.step);

    // zig build test
    // ThreadSanitizer を有効にして、スレッド間のデータ競合を検出する(Go の -race に相当)
    const tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .sanitize_thread = true,
        }),
    });
    const test_step = b.step("test", "テストを実行する");
    test_step.dependOn(&b.addRunArtifact(tests).step);
}
