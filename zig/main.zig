const std = @import("std");

const Vec4 = struct {
    x: f32,
    y: f32,
    z: f32,
    w: f32,
};

const Mat4 = struct {
    m: [16]f32,
};

fn matMul(M: *const Mat4, v: Vec4) Vec4 {
    return Vec4{
        .x = M.m[0] * v.x + M.m[4] * v.y + M.m[8] * v.z + M.m[12] * v.w,
        .y = M.m[1] * v.x + M.m[5] * v.y + M.m[9] * v.z + M.m[13] * v.w,
        .z = M.m[2] * v.x + M.m[6] * v.y + M.m[10] * v.z + M.m[14] * v.w,
        .w = 1.0,
    };
}

fn dot3(a: Vec4, b: Vec4) f32 {
    return a.x * b.x + a.y * b.y + a.z * b.z;
}

pub fn main() !void {
    const N: usize = 10_000_000;
    var allocator = std.heap.page_allocator;

    const verts = try allocator.alloc(Vec4, N);
    defer allocator.free(verts);
    const norms = try allocator.alloc(Vec4, N);
    defer allocator.free(norms);
    const light = try allocator.alloc(f32, N);
    defer allocator.free(light);

    for (0..N) |i| {
        const idxF: f32 = @floatFromInt(i & 1023);
        verts[i] = Vec4{
            .x = idxF * 0.001,
            .y = 0.0,
            .z = 0.0,
            .w = 1.0,
        };
        norms[i] = Vec4{
            .x = 0.577,
            .y = 0.577,
            .z = 0.577,
            .w = 0.0,
        };
    }

    const M = Mat4{
        .m = .{
            1, 0, 0, 0,
            0, 1, 0, 0,
            0, 0, 1, 0,
            1, 2, 3, 1,
        },
    };

    const light_dir = Vec4{ .x = 0.3, .y = 0.6, .z = 0.7, .w = 0.0 };

    for (0..N) |i| {
        const p = matMul(&M, verts[i]);
        var d = dot3(norms[i], light_dir);
        if (d < 0) d = 0;
        light[i] = d * (p.x + p.y + p.z);
    }

    std.debug.print("{:.6}\n", .{light[N - 1]});
}
