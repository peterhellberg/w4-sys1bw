const std = @import("std");
const w4 = @import("w4");

const Palette = enum {
    OneBitMonitorGlow, // https://lospec.com/palette-list/1bit-monitor-glow
    ObraDinnIBM8503, // https://lospec.com/palette-list/obra-dinn-ibm-8503
    MacPaint, // https://lospec.com/palette-list/mac-paint
    Note2C, // https://lospec.com/palette-list/note-2c
    IBM51, // https://lospec.com/palette-list/ibm-51
    DesertSunset, // https://lospec.com/palette-list/desert-sunset

    fn colors(self: Palette) [2]u32 {
        return switch (self) {
            .OneBitMonitorGlow => .{ 0xf0f6f0, 0x222323 },
            .ObraDinnIBM8503 => .{ 0xebe5ce, 0x2e3037 },
            .MacPaint => .{ 0x8bc8fe, 0x051b2c },
            .Note2C => .{ 0xedf2e2, 0x222a3d },
            .IBM51 => .{ 0xd3c9a1, 0x323c39 },
            .DesertSunset => .{ 0xffc787, 0x0b0012 },
        };
    }

    fn next(self: Palette) Palette {
        return switch (self) {
            .OneBitMonitorGlow => .ObraDinnIBM8503,
            .ObraDinnIBM8503 => .MacPaint,
            .MacPaint => .Note2C,
            .Note2C => .IBM51,
            .IBM51 => .DesertSunset,
            .DesertSunset => .OneBitMonitorGlow,
        };
    }
};

/// 8x8 1BPP sprite: one byte per row, most significant bit is the leftmost pixel.
const Pattern = [8]u8;

const pattern_total = 38;
// pattern_00 is a solid fill and pattern_19 is blank, so both are skipped.
const skipped_patterns = [_]usize{ 0, 19 };
const pattern_count = pattern_total - skipped_patterns.len;

/// Decode a P1 (ASCII) PBM into 1BPP sprite data at compile time.
fn decodePbm(comptime path: []const u8) Pattern {
    const text = @embedFile(path);

    var rows: Pattern = @splat(0);

    // Skip the "P1" magic and the "8 8" dimensions lines.
    var i: usize = 0;
    var newlines: usize = 0;

    while (i < text.len and newlines < 2) : (i += 1) {
        if (text[i] == '\n') newlines += 1;
    }

    var y: usize = 0;
    var x: usize = 0;

    while (i < text.len and y < 8) : (i += 1) {
        const c = text[i];

        if (c != '0' and c != '1') continue;

        if (c == '1') rows[y] |= @as(u8, 1) << @as(u3, @intCast(7 - x));

        x += 1;

        if (x == 8) {
            x = 0;
            y += 1;
        }
    }

    return rows;
}

const patterns = blk: {
    var all: [pattern_count]Pattern = undefined;

    var n: usize = 0;

    for (0..pattern_total) |pattern| {
        if (std.mem.indexOfScalar(usize, &skipped_patterns, pattern) != null) continue;

        const path = std.fmt.comptimePrint("pbm/pattern_{d:0>2}.pbm", .{pattern});

        all[n] = decodePbm(path);
        n += 1;
    }

    break :blk all;
};

var button: w4.Button = .{};
var palette: Palette = .OneBitMonitorGlow;
var pattern_index: usize = 0;
var inverted: bool = false;

fn applyPalette() void {
    const c = palette.colors();

    w4.palette(.{ c[0], c[1], c[0], c[1] });
}

export fn start() void {
    applyPalette();
}

export fn update() void {
    button.update();

    if (button.pressed(0, w4.BUTTON_1)) {
        palette = palette.next();

        applyPalette();
    }

    if (button.pressed(0, w4.BUTTON_2)) inverted = !inverted;

    if (button.pressed(0, w4.BUTTON_RIGHT) or button.pressed(0, w4.BUTTON_DOWN)) {
        pattern_index = (pattern_index + 1) % patterns.len;
    } else if (button.pressed(0, w4.BUTTON_LEFT) or button.pressed(0, w4.BUTTON_UP)) {
        pattern_index = (pattern_index + patterns.len - 1) % patterns.len;
    }

    draw();
}

fn draw() void {
    w4.clear(1);

    // 1BPP: bit 0 uses draw color 1, bit 1 uses draw color 2.
    // Each draw color occupies a nibble of DRAW_COLORS.
    // Normally PBM 1 (black) -> palette color 2 (dark); 0 -> palette color 1 (light).
    w4.color(if (inverted) 0x12 else 0x21);

    const sprite = &patterns[pattern_index];

    for (0..20) |ty| {
        for (0..20) |tx| {
            w4.blit(sprite, @intCast(tx * 8), @intCast(ty * 8), 8, 8, w4.BLIT_1BPP);
        }
    }
}
