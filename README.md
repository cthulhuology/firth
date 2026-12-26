Firth
=====

Firth is a Forth dialect designed to be understandable.  

Getting Started
---------------

Right now to bootstrap firth, you either need firth or SwiftForth:

```sh
    make
```
Or you can build by hand:

```sh
    sf build.f
    ./firth-kernel 's" extended.f" run'
    ./firth
```

`make` builds firth-kernel, firth, the graphics/RDNA images, and firth-host,
firth-curl, firth-gguf, firth-sqlite, and firth-fuse. The commands above build
firth-kernel and then firth. The native library ports have their own usage notes:
[curl](curl/README.md), [GGUF](gguf/README.md), [SQLite](sqlite/README.md), and
[FUSE](fuse/README.md). `make firth-gguf-rdna` adds the optional GPU tensor handoff.

You can verify that the firth build is correct:

```sh
    ./firth 's" firth.next" rebuild'
```

Which will produce a firth.next image from the internal source.

```sh
    diff ./firth ./firth.next
```

Should return no difference at all. (unless you modified from the original)

You can run firth code form the command line or stdin:

```sh
./firth 20 22 + . cr bye
./firth ': answer 20 22 + ; [ answer . cr bye'
./firth words bye
./firth help bye
./firth selftest bye
printf '20\n22 + . cr\n' | ./firth
```

Firth is of Forth
-----------------

Unlike more traditional forths, Firth uses a segmented memory model,
inspired by Harvard architecture computers.  It has 'CODE, 'DATA,
'DICT, and 'SOURCE segments in which code, data, meta-data, and source
code are all separated but available.  All of the code and segments
are written in position independent fashions, and all addressing is
segment relative.  Also unlike traditional Forths, Firth doesn't have
an interpreter per se, but just in time compiles to a 'SCRATCH region
and then calls the temporarily compiled code. 

Some other notable differences include, like in Colorforth, definitions
may fall through into each other, and a definition may have multiple 
returns.  Peephole tailcall optimizations are made in Firth, and a 
blank lines indicate the end of definitions.  Words are also
visible during defintion, so recursive definitions are natural and the
norm.  While the typical forth flow control constructs are availble,
recusion is a natural for many loops.

Programming Style
-----------------

Firth has a prefered programming style that is recognized by the internal
developer tooling.  Each Firth definition takes a form of:

\ a end of line comment describing the definition and it's use
: word ( stack -- comment )
    body of the word
    ; \ return if you really want to

\ note the blank line above is the equivalent of writing [ 

Words like "locate" will include the comments preceeding the definition so
that the programmer gets all of the relevant context when search the source
which is always available.  In fact, the dictionary entry will point to the
actual offset of the word "word" above and store it's length 4 in the 
dictionary entry.  Every Firth program contains all of its own source code
and can rebuilt itself and verify its own integrity.

This concept is extended into the runtime environment.  As you type code in
the cli, it is appended to the 'SOURCE segement.  A word like "where" can
be used to find every reference to the following word, not only in the source,
but in your entire session history. The full command history is save to the
source segment, allowing for recreation of the full session in another image.

Firth will be adding an internal editor, and tooling for pruning images and
history, but the choice of making the source code an intrinsic part of the
programming environment is intentional.  A user should be able to inspect at
any time what their program does, and verify that the program does what it
says it does.  If no one can understand a program, it should not be run.


Programming Philsophy
---------------------

Firth is a language designed to meet the standards of http://humanecomputing.org

    humane computing (noun) The art of designing computer systems such that 
        they can be understood by a single human mind

    If no one can understand a system, no one can be responsible for it.
    If no one is responsible for it, it must not run.

This philosophy informs our core design decisions.  Firth is self-hosting, and
includes its own assembler, disassembler, and runtime.  Firth is self-documenting,
including all of its own source code in every program.  Firth is self-assembling
and can rebuild itself from source at any point in time.  Firth is inspectable,
and you can trap, inspect, and debug a program comparing the source with the 
compiled code at any point in time.  Firth is self-contained, and once bootstrapped
doesn't depend upon any other systems.  The core system is about 4k lines of code,
and the full development environment is under 6k lines of code.  A programmer should
be able to read and understand the entire system in 1-2 weeks.


Contributing
------------

This project is release under the MIT License by Dave Goehrig <dave@dloh.org>

If you think you have something valueable to contribute, send me an email.
