# w4-sys1bw :black_large_square:

A [WASM-4](https://wasm4.org/) cart, written in [Zig](https://ziglang.org/), that
tiles classic Macintosh black-and-white patterns across the whole 160×160 screen.

> [!NOTE]
> The 38 patterns in [`src/pbm/`](src/pbm/) come from
> [classic-mac-patterns](https://github.com/paulsmith/classic-mac-patterns).
> Each 8×8 PBM file is decoded at compile time into a 1BPP sprite and drawn as
> a 20×20 grid. The solid-fill `pattern_00` and blank `pattern_19` are skipped,
> leaving 36 in the rotation.

## Controls

| Input | Action |
| --- | --- |
| Left / Up | Step to the previous pattern (wraps around) |
| Right / Down | Step to the next pattern (wraps around) |
| Z / button 1 | Switch to the next palette (wraps around) |
| X / button 2 | Toggle inverted colors |

The palettes are two-color [Lospec](https://lospec.com/) palettes:

- [1-bit Monitor Glow](https://lospec.com/palette-list/1bit-monitor-glow)
- [Obra Dinn IBM 8503](https://lospec.com/palette-list/obra-dinn-ibm-8503)
- [MacPaint](https://lospec.com/palette-list/mac-paint)
- [Note 2C](https://lospec.com/palette-list/note-2c)
- [IBM 51](https://lospec.com/palette-list/ibm-51)
- [Desert Sunset](https://lospec.com/palette-list/desert-sunset)

## Development

File watcher can be started by calling:
```sh
zig build --watch
```

Running the cart in WASM-4:
```sh
zig build run
```

Deploy:
```
make deploy
```

## Resources

- https://paulsmith.github.io/classic-mac-patterns/
  - https://github.com/paulsmith/classic-mac-patterns
  - https://pauladamsmith.com/blog/2025/09/classic-mac-patterns.html
