const std = @import("std");
const PI = std.math.pi;
const EPSILON = 1e-5;

pub const vec2 = Vector(2, f32);
pub const vec3 = Vector(3, f32);
pub const vec4 = Vector(4, f32);

pub fn Vector(N: usize, T: type) type {
    const Data = @Vector(N, T);

    return struct {
        const Self = @This();

        v: [N]T,

        pub fn init(elements: [N]T) Self {
            return .{
                .v = elements,
            };
        }

        pub inline fn x(self: Self) T {
            if (N < 1) @compileError("Number of elements must be at least " ++ 1);

            return self.v[0];
        }

        pub inline fn y(self: Self) T {
            if (N < 2) @compileError("Number of elements must be at least " ++ 2);

            return self.v[1];
        }

        pub inline fn z(self: Self) T {
            if (N < 3) @compileError("Number of elements must be at least " ++ 3);

            return self.v[2];
        }

        pub fn with_x(self: Self, value: T) Self {
            if (N < 1) @compileError("Number of elements must be at least " ++ 1);

            return Self{ .v = .{ value, self.v[1], self.v[2] } };
        }

        pub fn with_y(self: Self, value: T) Self {
            if (N < 2) @compileError("Number of elements must be at least " ++ 2);

            return Self{ .v = .{ self.v[0], value, self.v[2] } };
        }

        pub fn with_z(self: Self, value: T) Self {
            if (N < 3) @compileError("Number of elements must be at least " ++ 3);

            return Self{ .v = .{ self.v[0], self.v[1], value } };
        }

        pub fn add(self: Self, other: Self) Self {
            const self_v: Data = self.v;
            const other_v: Data = other.v;

            return .{ .v = self_v + other_v };
        }

        pub fn sub(self: Self, other: Self) Self {
            const self_v: Data = self.v;
            const other_v: Data = other.v;

            return .{ .v = self_v - other_v };
        }

        pub fn mul(self: Self, other: T) Self {
            const self_v: Data = self.v;
            const other_v: Data = @splat(other);

            return .{ .v = self_v * other_v };
        }

        pub fn div(self: Self, other: T) Self {
            const self_v: Data = self.v;
            const other_v: Data = @splat(other);

            return .{ .v = self_v / other_v };
        }

        pub fn hada(self: Self, other: Self) Self {
            const self_v: Data = self.v;
            const other_v: Data = other.v;

            return .{ .v = self_v * other_v };
        }

        pub fn eql(self: Self, other: anytype) bool {
            const self_v: Data = self.v;
            const other_v: Data = other.v;

            return @reduce(.And, self_v == other_v);
        }

        pub fn dot(self: Self, other: Self) T {
            const self_v: Data = self.v;
            const other_v: Data = other.v;

            return @reduce(.Add, self_v * other_v);
        }

        pub fn project(self: Self, onto: Self) Self {
            return onto.mul(self.dot(onto) / onto.dot(onto));
        }

        pub fn magnitude(self: Self) T {
            const v: Data = self.hada(self).v;
            return @sqrt(@reduce(.Add, v));
        }

        pub fn normalize(self: Self) Self {
            return self.div(self.magnitude());
        }

        // 2D Vector Only
        pub fn normal(self: Self) Self {
            return .{ .v = .{ -self.v[1], self.v[0] } };
        }
    };
}

test "init" {
    const v = vec2.init(.{ 1, 2 });

    try std.testing.expectEqual(1, v.v[0]);
    try std.testing.expectEqual(2, v.v[1]);
}

test "equal" {
    const v_one = vec2.init(.{ 1, 1 });
    const v_two = vec2.init(.{ 1, 1 });

    try std.testing.expect(v_one.eql(v_two));
}

test "not equal" {
    const v_one = vec2.init(.{ 1, 1 });
    const v_two = vec2.init(.{ 1, 2 });

    try std.testing.expect(!v_one.eql(v_two));
}

test "add" {
    const v_one = vec2.init(.{ 1, 1 });
    const v_two = vec2.init(.{ 3, 4 });

    const result = v_one.add(v_two);

    try std.testing.expect(vec2.init(.{ 4, 5 }).eql(result));
}

test "sub" {
    const v_one = vec2.init(.{ 1, 1 });
    const v_two = vec2.init(.{ 3, 4 });

    const result = v_one.sub(v_two);

    try std.testing.expect(vec2.init(.{ -2, -3 }).eql(result));
}

test "hada" {
    const v_one = vec2.init(.{ 2, 4 });
    const v_two = vec2.init(.{ 3, 4 });

    const result = v_one.hada(v_two);

    try std.testing.expect(vec2.init(.{ 6, 16 }).eql(result));
}

test "mul" {
    const v_one = vec2.init(.{ 2, 4 });
    const scalar = 10;

    const result = v_one.mul(scalar);

    try std.testing.expect(vec2.init(.{ 20, 40 }).eql(result));
}

test "div" {
    const v_one = vec2.init(.{ 2, 4 });
    const scalar = 2;

    const result = v_one.div(scalar);

    try std.testing.expect(vec2.init(.{ 1, 2 }).eql(result));
}

test "normalize" {
    const v: vec2 = .init(.{ 2, 0 });

    const u_v = v.normalize();

    try std.testing.expectEqual(vec2.init(.{1, 0}), u_v);
}
