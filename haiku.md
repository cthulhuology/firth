# Firth Haiku

Firth Haiku compiles [Forth Salon](https://forthsalon.appspot.com/) programs to GLSL and shows them with raylib. The player is `./firth-haiku`. Haiku programs stay ordinary source files. They are not Firth dictionary words.

The local gallery is `haiku/salon`: 2499 `.forth` files, `catalog.tsv`, and a matching PNG under `haiku/salon/samples/`. Three small programs used while bringing the compiler up live in `haiku/samples/`.

## Build

`./firth-haiku` is built from `./firth-raylib`, which is built from `./firth`. From the repository root, with SwiftForth on `PATH`:

```sh
make
```

`make` writes `./firth-kernel`, `./firth`, `./firth-raylib`, `./firth-haiku`, `./firth-rdna`, `./firth-haiku-rdna`, and `./firth-shady`. The raylib image is `./firth` running `firth-raylib.f`. The haiku image is `./firth-raylib` running `firth-haiku.f`, which stages `haiku/glsl.f`, `haiku/compile.f`, and `haiku/run.f`. Later rebuilds use the source embedded in that image, so the `.f` files are not read again until you extend a fresh image.

`./firth-rdna` is `./firth-raylib` running `firth-rdna.f`. `./firth-haiku-rdna` is that backend running `firth-haiku-rdna.f`. It compiles the same haiku sources to RDNA 3.5 machine code instead of GLSL. `haiku` and `salon` take the same counted paths. A frame needs a display and the AMD HSA runtime. `RDNA.md` describes the compiler, the runtime, and the libraries it needs.

The image dlopens `libraylib`. It is not linked against it. A window needs a display. `curl` is used only when a URL is played.

Check the fixed point, then remove the copy:

```sh
./firth-haiku 's" firth-haiku.next" rebuild'
cmp firth-haiku firth-haiku.next
rm firth-haiku.next
```

`firth-haiku` is gitignored. Rebuild it after changing `haiku/glsl.f`, `haiku/compile.f`, `haiku/run.f`, or the raylib sources those files sit on. Start that rebuild from `./firth` when a lower layer changed. Edited haiku sources are not picked up by rebuilding `./firth-haiku` alone.

## Run

Run from the repository root. `haiku`, `salon`, `samples`, `play`, and `haiku-url` each take a counted string that is already on the stack. `s"` parses the path. Several arguments on one command are one source line.

Play the gallery:

```sh
./firth-haiku 's" haiku/salon" salon'
```

Show one file:

```sh
./firth-haiku 's" haiku/salon/minimal.forth" haiku'
./firth-haiku 's" haiku/samples/branch.forth" haiku'
```

`play` selects from the string. A directory is a salon, a file is one haiku, and a string containing `://` is fetched:

```sh
./firth-haiku 's" haiku/salon" play'
./firth-haiku 's" haiku/salon/invaders.forth" play'
./firth-haiku 's" https://forthsalon.appspot.com/haiku-view/ag5mb3J0aHNhbG9uLWhyZHINCxIFSGFpa3UY9fgRDA" play'
```

A Forth Salon `haiku-view` page is HTML. The player takes the `<textarea>` and unescapes it. A raw text URL is shown as it arrived. A URL that contains `'` is rejected. The download is `curl` writing `/tmp/firth-haiku-body`.

These two do not pass a path, and `salon` then reads whatever is on the stack:

```sh
./firth-haiku salon
./firth-haiku salon haiku/salon
```

The first faults. The second runs `salon` before the path is parsed, then reports the path as an unknown word.

Same words at the prompt, after `./firth-haiku`:

```forth
s" haiku/salon" salon
```

## Controls

One file opens at 512×512. A salon opens at 800×800. Both run at 60 frames per second until Esc, Q, or the window closes. Editing the current file rebuilds its shader when the modification time changes.

In a salon, Right or N advances, Left or P goes back, Space pauses, and F11 toggles fullscreen. `dwell` is how long a slide stays up, in seconds. It starts at 8. The old `haiku salon 12` dwell is `to` on that value:

```sh
./firth-haiku '12e to dwell s" haiku/salon" salon'
```

`haiku-frames` stops a showing after that many frames. Zero, the default, runs until quit:

```sh
./firth-haiku '2 to haiku-frames s" haiku/salon/minimal.forth" haiku'
```

`salon` reads `haiku/salon/catalog.tsv` first. The header is skipped. The second field of each row is the filename, and slides follow that rank order. Any other `*.forth` in the directory is appended. The playlist holds 1024 entries. The gallery is larger, so the rest prints `playlist full` and the window counts slides out of 1024. The first slide is `minimal.forth`.

## Samples and the shader text

`samples` walks the same playlist in a hidden window, draws two frames, and writes `samples/<name>.png` next to the sources. A PNG that is already there is left alone. The line it prints is made, skipped, failed:

```sh
./firth-haiku 's" haiku/samples" samples'
```

`haiku/salon/samples/` already holds a PNG for every gallery program. Running `samples` on `haiku/salon` only fills gaps among the 1024 playlist entries.

Compile without a window, then print the GLSL:

```sh
./firth-haiku 's" haiku/salon/minimal.forth" haiku-compile .shader cr bye'
```

`haiku-bad` is 0 after a clean compile. A compiler error prints a diagnostic and sets `haiku-bad`. It does not exit the process.

## What a haiku is

A haiku is a stack program run once per pixel. The values it leaves become the colour: red, green, blue, and alpha. Missing channels are 0, except alpha, which is 1. `haiku/salon/minimal.forth` is:

```forth
x y t sin 2 / 0.5 +
```

`x` and `y` are the pixel in 0..1, with `y` growing upward. `t` is local seconds since midnight. `dt` is the frame delta. `mx`, `my`, and `button` follow the mouse. The left button is 0 or 1. Names such as `+`, `if`, and `:` belong to the haiku while its source is compiled. They do not replace those Firth words.

An unknown haiku token is the literal 0.0. The newest `:` definition wins. Inside a definition the new name is unpublished until `;`, so the body still calls the previous word. `\` and `( )` comments are stripped. `sample`, `bwsample`, and `audio` compile, print that they are stubbed, and push stand-in values. They do not load the salon's textures or audio.
