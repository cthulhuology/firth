# Firth RDNA 3.5

`./firth-haiku-rdna` compiles [Forth Salon](https://forthsalon.appspot.com/) programs to gfx1151 machine code and shows them with raylib. The haiku text is the same source the GLSL player reads. It is not a Firth dictionary, and it is not a GLSL shader. `haiku.md` describes the language and the gallery. This file describes the native compiler, the GPU runtime, and the libraries a frame needs.

One workitem runs the program for one pixel. The values it leaves are red, green, blue, and alpha, as float32. Missing colour channels are 0. A missing alpha is 1. The viewer compiles in permissive mode, so channels past four are dropped. The host turns the four floats into an RGBA8 texture and raylib draws it. The GPU work goes through ROCr, not through OpenGL.

## Dependencies

Build the image from the repository root. SwiftForth has to be on `PATH` for the first bootstrap. After that, `make` is enough:

```sh
make
```

That writes `./firth-kernel`, `./firth`, `./firth-raylib`, `./firth-haiku`, `./firth-rdna`, `./firth-haiku-rdna`, and `./firth-shady`. The backend image is `./firth-raylib` running `firth-rdna.f`. The native haiku image is `./firth-rdna` running `firth-haiku-rdna.f`. A later rebuild uses the source embedded in the image:

```sh
./firth-raylib 's" firth-rdna.f" run'
./firth-rdna 's" firth-haiku-rdna.f" run'
./firth-haiku-rdna 's" firth-haiku-rdna.next" rebuild'
cmp firth-haiku-rdna firth-haiku-rdna.next
rm firth-haiku-rdna.next
```

`firth-rdna` and `firth-haiku-rdna` are gitignored. Edited files under `rdna/` are picked up by running `firth-rdna.f` again from `./firth-raylib`, then rebuilding the haiku image from `./firth-rdna`. Edited files under `haiku-rdna/` are picked up by running `firth-haiku-rdna.f` from `./firth-rdna`. Rebuilding an image alone recompiles the copy already inside it.

A window needs three runtime pieces, all loaded by name. Nothing here is linked against them.

- `libraylib.so`, found by the dynamic loader. The window is raylib on the current display. The tested stack was raylib 5.5, GLFW, and an X11 display.
- `/opt/amd/lib/libhsa-runtime64.so`, the ROCr runtime. The compiler asks HSA for an agent whose name is `gfx1151`. Another GPU name does not match.
- `libdrm.so.2` and `libdrm_amdgpu.so.1`, also found by the dynamic loader. The first HSA open loads both with `RTLD_NOW|RTLD_GLOBAL` before `hsa_init`, so a libdrm bundled with ROCr cannot sit in front of Mesa.

The OpenGL driver is only the raylib window. The haiku itself is a compute dispatch. A headless `export-haiku` still opens the GPU, and it still needs the same three libraries. It does not open a window.

## How a haiku is compiled

`firth-rdna.f` stages the GPU backend onto `./firth-raylib` in this order: `compat/host.f`, `rdna/compat.f`, the gfx1151 assembler, the scalar helpers, the direct branches, the kernel buffer, the VGPR model, the kernel prologue helper, the AMDHSA writer, the HSA queue, float and complex emitters, predicated branches, and the random step. `firth-haiku-rdna.f` stages the haiku language onto `./firth-rdna`: the token scanner, the colon-definition language, the per-pixel scratch ABI, the haiku words, and the viewer. `compat/core.f` and `compat/host.f` supply the shared SwiftForth compatibility words. `rdna/compat.f` keeps the DRM preload helper. Haiku names live in a side wordlist, so `+`, `if`, and `:` in a haiku do not replace the Firth words. The Slug renderer in `SHADY.md` is a later image, `./firth-shady`, and it emits these instructions directly.

`compile-native-haiku ( a u -- )` takes the source address and length. The scanner splits whitespace and drops `\` and `( )` comments. A token is resolved in three steps:

1. A haiku word becomes the execution token captured for that name.
2. A float literal becomes its float32 bits.
3. Anything else is the literal 0 in permissive mode, or a throw in strict mode. The viewer turns permissive mode on. Strict mode is `false native-permissive !` before `compile-native-haiku`.

A `:` definition stores the actions it resolved and the name stays unpublished until `;`. A later call sees the new word. A call inside the body still sees the previous one. Definitions do not escape the source that created them.

Each haiku word appends gfx1151 VALU instructions. The compiler keeps a model stack of VGPR numbers on the host. It does not run the haiku on the CPU. `x` is v3, `y` is v4, and `t` is v5. Temporaries start at v6. Permissive compilation allows 256 model slots and 256 registers. Strict compilation allows 64 of each. The ELF field is that count rounded up to a multiple of 8, from 8 through 256.

`if` / `else` / `then` emit both arms and select with a per-lane mask. Nesting stops at 16. `/` is a reciprocal followed by a multiply. `sqrt` and `log` apply `abs` first, matching the salon. `sample` pushes `0`, `0.9`, `0.7`. `bwsample` pushes `0.608`. `audio` drops its argument. Those three do not read textures or audio. `@` and `!` use a 16-cell scratch record in the pixel. `random` keeps its seed there too.

The prologue turns the linear workitem id into pixel-center `x` and `y` in 0..1. `y` grows upward. `t` is the time uniform. The epilogue pads the stack to four channels, clamps each channel to 0..1, and stores four float32 values. The kernel ends with `s_endpgm`.

`make-code-object` wraps those bytes in an AMDHSA v5 ELF for gfx1151. The kernel symbol is `experiment.kd`. The ELF buffer is 128 KiB. The instruction bytes themselves must be a whole number of dwords and at most 64 KiB. The loader rejects a different machine, a private-scratch field, or a kernarg larger than the context allocated: 96 bytes for the haiku viewer and 128 for Shady.

## How a frame is displayed

`haiku ( a n -- )` shows one file. The path is a counted string already on the stack:

```sh
./firth-haiku-rdna 's" haiku/samples/minimal.forth" haiku'
```

The window is 256×256 and titled `Forth Haiku - native RDNA 3.5`. The compute canvas is 512×512, then scaled to the window. `salon ( a u -- )` plays a directory at 800×800 for both the window and the canvas:

```sh
./firth-haiku-rdna 's" haiku/salon" salon'
```

Set `requested-width` and `requested-height` before `haiku` or `salon` to choose another canvas. Each side must be from 1 to 16384, and the product must be at most 11,184,800. The dispatch count is the pixel count rounded up to a multiple of 32. A haiku that uses `@`, `!`, or `random` writes 96 bytes per pixel. Otherwise it writes 16.

Opening the GPU enumerates HSA agents, keeps the CPU agent and the `gfx1151` GPU agent, and allocates a 96-byte kernarg plus the output buffer. Both buffers are host-visible and the GPU is granted access. The first 8 bytes of the kernarg are the output pointer. The next 88 bytes are time, frame delta, mouse x, mouse y, buttons, and 16 memory slots. `haiku` and `salon` refill the live values every frame. Time is seconds since midnight. Mouse y follows the haiku, so the bottom of the window is 0.

Each frame loads the ELF if the kernel is new, submits one wave32 AQL dispatch, and waits on the completion signal. The host deadline is 10 seconds. A timeout prints a diagnostic, leaves the dispatch marked in flight, and does not free the GPU memory. Exit the process after that. A normal completion copies the floats into an RGBA8 image, flipping rows so texture row 0 is the top, and `UpdateTexture` hands that image to raylib. The window runs at 60 frames per second until the window closes, Q is pressed, or `frame-limit` is reached. Zero, the default, runs until quit:

```sh
./firth-haiku-rdna '1 frame-limit ! s" haiku/samples/minimal.forth" haiku bye'
```

Saving the source file recompiles it when the modification time changes. A failed reload keeps the previous kernel and prints the diagnostic.

`salon` reads `catalog.tsv` first when that file is present. The header is skipped. The second field of each row is the filename. Other `*.forth` files in the directory follow, in raylib's directory order. The playlist holds 4096 paths and 512 KiB of name storage. Past that it prints `playlist full`. Right or N advances, Left or P goes back, Space pauses the advance, and F11 toggles fullscreen. Shaders keep running while paused. `dwell` is the seconds between advances. The first salon sets it to 8 unless it is already nonzero:

```sh
./firth-haiku-rdna '12e dwell sf! s" haiku/salon" salon'
```

A source that fails to compile is skipped. The window title and the status line name the file that did load.

`export-haiku ( src-a src-n dst-a dst-n -- )` writes one PNG and does not open a window. The float under the call is the shader time in seconds. The canvas is 256×256:

```sh
./firth-haiku-rdna '0e s" haiku/samples/minimal.forth" s" /tmp/minimal.png" export-haiku bye'
```

A compiler or HSA failure is caught. A message thrown as `-2` is printed as text. Any other code is printed as `error` and the number. The window and the GPU context are closed when nothing is left in flight.

## Reusable model compute

`make firth-rdna-compute` builds the model-independent compute extension onto
`firth-gguf-rdna`. It adds tensor conversions, normalization, FP32/F16/BF16/Q8
products, Q5/Q4_K/IQ4 quantized kernels, RoPE/IMRoPE, attention and KV owners,
causal convolution/DeltaNet/GDN state, HC/PLE, pooling and block selection,
host routing, batched experts, LoRA, and retained static/kernel workspaces.
The numerical modules remain in `rdna/`; they contain no LLM chat policy.
GGUF products and grouped staging reuse the checked parser and ownership layer.

`make firth-llm` adds the separate `$HOME/rdna/llm` checkout. Override
`FIRTH_LLM_DIR` to select another source location. This preserves the existing
Llama/Mistral and pinned Qwen4Exp inference, prompt, session and serving paths.
The external README gives commands and library contracts. Editor visualization,
new API design and training are separate follow-up work.

Runtime ownership stays serial. Nested `gpu-chain-run` scopes borrow an
enclosing scope and only its owner ends it. Prepared kernel caches use
explicitly prefixed private names, preserving standard words such as `count`.
Callable observer/policy defaults use ordinary runtime words instead of
execution tokens for immediate compiler emitters. Queue pointers, ROCr handles
and allocation records are volatile, so saved images cannot resume stale
resources. Saving a live Llama image and reopening the model in a fresh process
is part of the external model suite.
