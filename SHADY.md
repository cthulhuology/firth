# Firth Slug

`./firth-shady` reads a TrueType file and renders quadratic outlines with Eric Lengyel's Slug coverage. The coverage implementation is the public-domain form of that algorithm. Composite glyphs and hinting are skipped. The CPU reference and the gfx1151 kernels live in `shady/`. `RDNA.md` describes the GPU runtime they dispatch through. `haiku.md` describes the salon language used by the crawl.

The canvas is 256×256. One wave32 thread writes one pixel. y grows upward. A glyph is a list of quadratic curves in em units. Eight horizontal bands partition y and eight vertical bands partition x. `banded-coverage` walks those bands. `brute-coverage` walks every curve. The GPU kernels implement the same coverage.

## Build

From the repository root, with SwiftForth on `PATH`:

```sh
make
```

`./firth-shady` is `./firth-haiku-rdna` running `firth-shady.f`. That parent is `./firth-rdna` running `firth-haiku-rdna.f`, and `./firth-rdna` is `./firth-raylib` running `firth-rdna.f`. Edited files under `shady/` are picked up by running `firth-shady.f` again from `./firth-haiku-rdna`. A later rebuild of `./firth-shady` alone recompiles the copy already inside it.

```sh
./firth-haiku-rdna 's" firth-shady.f" run'
```

`firth-shady` is gitignored. A window needs `libraylib.so` and a display. A GPU picture also needs `/opt/amd/lib/libhsa-runtime64.so` and an agent whose name is `gfx1151`, as in `RDNA.md`. `ttf-dump` and `slug-check` stay on the CPU.

## Checks

Every word below takes the font path as a counted string already on the stack. Run them from the repository root. A failed check prints the diagnostic and exits with status 1.

```sh
./firth-shady 's" /usr/share/fonts/TTF/DejaVuSans.ttf" ttf-dump bye'
./firth-shady 's" /usr/share/fonts/TTF/DejaVuSans.ttf" slug-check bye'
./firth-shady 's" /usr/share/fonts/TTF/DejaVuSans.ttf" slug-gpu bye'
./firth-shady 's" /usr/share/fonts/TTF/DejaVuSans.ttf" slug-band bye'
```

`ttf-dump` prints the quadratic outline of A, O, B, and space. `slug-check` samples A, O, B, and g on a 32×32 grid. Banded coverage must stay within `1e-6` of `brute-coverage`. `slug-gpu` dispatches the unbanded kernel and `slug-band` dispatches the banded kernel. Each of the 65536 pixels is compared with `brute-coverage`. The gap must stay within `1e-2`.

`sf tests/image.f` also builds the raylib, shared RDNA, haiku, and Shady layers in a private temporary directory. It runs `tests/shady.f` without a GPU, font, or display: synthetic outlines check coverage and atlas packing, while host checks cover grid placement, colors, error paths, branch fixups, and all five kernel builders. The complete Shady image must rebuild byte for byte. To run just the native assertions in an existing image, use `./firth-shady 's" tests/shady.f" run'`.

The band loops mask exhausted lanes before fetching curve indices or coordinates. Atlas capacity is checked before writing each glyph. Glyphs are limited to 64 contours, 2048 source points, and 2048 packed curves; the demos allocate 64 KiB each for atlas curves and bands. Fonts that exceed those limits fail with a diagnostic.

## Pictures

These words load the font, dispatch, and write a PNG. They do not open a window.

```sh
./firth-shady 's" /usr/share/fonts/TTF/DejaVuSans.ttf" slug-shot bye'
./firth-shady 's" /usr/share/fonts/TTF/DejaVuSans.ttf" slug-grid bye'
./firth-shady 's" /usr/share/fonts/TTF/DejaVuSans.ttf" slug-crawl bye'
./firth-shady '1 s" /usr/share/fonts/TTF/DejaVuSans.ttf" slug-frames bye'
```

`slug-shot` writes glyph A to `/tmp/slug.png`. `slug-view` writes that same file, then opens a window. Space cycles A, O, B, and g. Q closes the window.

`frame-limit` also applies to `slug-view` and `slug-show`. Zero runs until quit; `1 frame-limit !` draws one frame and closes the window, for a display smoke check.

`slug-grid` writes `/tmp/grid.png`. The atlas string starts with a space, so empty cells are blank. The text is FORTH, GPU, and RDNA.

`slug-crawl` writes one perspective frame to `/tmp/crawl.png`. `slug-frames` takes a frame count under the font path and writes the last frame to `/tmp/sw.png`. The crawl scrolls 0.12 em per frame and wraps from 25 back to -4.

## Haiku crawl

`slug-show` uses the crawl as a mask over a haiku. The salon directory is `haiku/salon`, relative to the repository root. The canvas stays 256×256 because the composite kernel flips y with `gid xor 0xFF00`.

```sh
./firth-shady 's" /usr/share/fonts/TTF/DejaVuSans.ttf" slug-show'
```

The window is 512×512. Q closes it. The next haiku loads when `GetTime` crosses another 8 seconds. The first drawn haiku is the second salon file that compiles: the player compiles one file while opening, then the unset cycle counter advances once before the first painted frame. `slug-frames` does not take that extra step. Its first frame is the first file that compiles. A file that fails to compile is skipped. The path is printed only after a successful compile.
