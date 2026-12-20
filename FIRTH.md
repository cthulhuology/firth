
## System Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                        forth (ELF executable)                       │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  12 KB ELF wrapper  (pages 0-2)                              │   │
│  │  ┌─────────────┐  ┌────────────────┐  ┌──────────────────┐   │   │
│  │  │  ELF header │  │ startup        │  │ dynamic linker   │   │   │
│  │  │  + phdrs    │  │ trampoline     │  │ metadata         │   │   │
│  │  └─────────────┘  └────────────────┘  └──────────────────┘   │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  Canonical image  (page 3 onwards, ~640 KB)                  │   │
│  │  ┌──────────┐  ┌────────────┐  ┌────────────┐  ┌─────────┐   │   │
│  │  │  header  │  │    code    │  │ dictionary │  │ source  │   │   │
│  │  │  64B     │  │  ~2048KB   │  │  ~1024KB   │  │ ~2048KB │   │   │
│  │  └──────────┘  └────────────┘  └────────────┘  └─────────┘   │   │
│  └──────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Source Organization

```
core.f  -- forth kernel ( to be compiled first, self-hosting )
alu.f   -- forth VM functions (+ - * / mod and or xor not neg swap ...)
asm.f   -- forth x86_64 assembler (requires only 29 words)


```
### Register Allocations

rax - tos, syscall 
rbx - org, reserved         <-- set via org, during startup
rcx - count, 
rdx - tmp, sys_arg3
rsp - return stack pointer  <-- processor native return stack
rbp - data stack pointer    <-- [rbp-8] is next on stack, rbp points at free data stack
rsi - src, sys_arg2
rdi - dst, sys_arg1
r8  - scratch, sys_arg5
r9  - scratch, sys_arg6
r10 - scratch, sys_arg4
r11 - scratch
r12 - 'code, reserved       <-- initial value from 'CODE #CODE +
r13 - 'data, reserved       <-- initial value from 'DATA #DATA +
r14 - 'dict, reserved       <-- initial value from 'DICT #DICT +
r15 - 'source, reserved     <-- initial value from 'SOURCE #SOURCE +


### Memory Layout

```
Byte offset   Size Bytes  Pages       Content
───────────   ──────────  ─────────   ──────────────────────────────────────────────
0             64          0           Image header (see below)
64            4032        0           Header padding (zeroed) → page boundary at 4096
4096          2048000     1-500       Code section  (x86-64 machine code) 500 pages
2052096       1024000     501-750     Dictionary section
3076096       2048000     751-1250    Source section (verbatim forth.f text)
5124096       4096        1251        Stack guard
5128192       8192        1252-1253   Data stack
5136384       4096        1254        Stack guard
5140480       8192        1255-1256   Return stack
5148672       4096        1257        Stack guard
5152768       8192        1258-1259   Signal stack
5160960       2048000     1260+       Data section
```

Page 0 (0–4095) holds the header; the code starts on page 1.
Page 0 address is stored in rbx, and is copied to page 751
which is the start of the data segment on boot.

```
Field               Value / Meaning         Offset
────────── ───────────────────────────────  ──────  
LIBDL      libdl pointer                    +0
ARGC       command line arugment count      +8
ARGV       command line argument vector     +16
#DS        size of data stack               +24
SP0        data stack back pointer          +32
#RS        size of return stack             +40
RP0        resturn stack base poitner       +48
#CODE      size of code segment             +56
'CODE      code segment pointer             +64
>CODE      code segment offset              +72
#DATA      size of data segment             +80
'DATA      data segment poitner             +88
>DATA      data segement offset             +96
#DICT      size of dictionary               +104
'DICT      dictionary segment pointer       +112
>DICT      dictionary offset                +120
#SOURCE    source segment size              +128
'SOURCE    source segment pointer           +136
>SOURCE    source offset                    +144
>LAST      compiling word offest            +152
#TIB       length of input buffer           +160
'TIB       address of input buffer          +168
>IN        offset in input buffer           +176
#IN        length of parsed word            +184
IN>        offset of parsed word            +192
#LINE      line number                      +200
'LINE      address of line                  +208
#SCRATCH   size of scratch buffer           +216
'SCRATCH   address of scratch buffer        +224
>SCRATCH   scratch segment offset           +232
'MAIN      xt to execute on startup         +240
>ACCEPT    xt to accept input               +248
>LOOKUP    xt to find a word                +256
>NUMBER    xt to conver a word to literal   +264
>COMPILE,  xt to compile an xt              +272
>EXECUTE,  xt to comile a scratch call      +280
>ERROR     xt to compile quit on error      +288
```

### Dictionary

```
The dictionary consists of 3 cells:

+------------------------------------------------------+
| 0  |   4 | offset of word quit in source 'SOURCE 4 + |   <--- 'DICT
| xt | len | offset of word in source                  |
| ...                                                  |
| xt | len | offset oflast word defined in source      |   <--- >LAST
| ... free dictionary                                  |   <--- r14   == 'DICT #DICT +
|                                                      |   <--- 
+------------------------------------------------------+   <--- 'SOURCE
```

Fields:
xt     - offset to word relative to 'CODE
-xt    - immediate word, negate to get offest from 'CODE 
len    - length of the word in source
offset - offset in 'SOURCE to word

def ( "word" -- )  creates a dictionary entry like FORTH CREATE
but doesn't do anything other than:

def def
    parse call,             \ call parse
    [r14] r12 mov,          \ save xt in dict
    rcx #IN [r13] mov,      \ load #IN
    8 [r14] rcx mov,        \ save #IN in dict
    rdx IN> [r13] mov,      \ load IN>
    16 [r14] rdx mov,       \ save IN> in dict
    >LAST [r13] r14 mov,    \ update >LAST to point at new entry
    r14 24 add,             \ advance r14 past end
    ret 
end


The entry point for the elf is a routine at the start of the code segment
which looks up the value of the xt in 'MAIN in the header and then jumps to 
the code segment relative xt address. The header value 'MAIN is modifable by 
a word called 'program:'

program: word

which consumes the next work in the input and generates a new copy of the elf
with the current dictionary and code segment (and initialized data segment,
and sets the header value of 'MAIN in the new image to the xt associated with
that word and names the resulting binary the same word, setting it mode 0755


Stateless Compiler && JIT interpreter
-------------------------------------

Unlike traditional Forths, this system uses a scratch compilation technique for
immediate words.  The word [ is an immedate word that redirects the code compilation
pointer >CODE to a scratch region, (preserving the 'CODE offset in >SCRATCH for 
future recovery) and returns to the main >ACCEPT input loop.  Compiling words then compile
to the 'SCRATCH segment via the >CODE pointer as they normally wold and the routine
pointed to by >COMPILE, writes to the 'SCRATCH + >CODE address.  Immediate words 
encountered during this process are executed via a 'CODE + -xt jump, where as normal
words are simply compiled via >COMPILE, as a call to the 'CODE + xt address.

Whe the word ] is encountered, the value of >SCRATCH is restored to >CODE and >SCRATCH
is zeroed, a final return instruction is compiled and the ] jumps to 'SCRATCH.  The
compiled code in 'STRATCH is then executed.  This dual compilation strategy means that
a lot of STATE aware words in traditional forths only have a single behavoir but
by the same tokens, many words that only work in a colon definition context work 
naturally in both contexts. 



