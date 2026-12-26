\ Shared host words used by the raylib sources.
s" compat/core.f" extend

\ Package the raylib runtime onto the extended compiler.
s" raylib/compat.f" extend

\ Struct layout used by the raylib aggregate bindings.
s" raylib/cstruct.f" extend

\ Packed raylib struct sizes and field words.
s" raylib/raylib_structs.f" extend

\ libraylib.so wrappers. Bool results are masked in the next file.
s" raylib/raylib.f" extend

\ Keep only the low byte of each C bool return.
s" raylib/bools.f" extend

\ Raylib enums, colors, keys, and the example helpers.
s" raylib/raylib_enums.f" extend

s" raylib/helpers.f" extend

\ Vector math used by the examples.
s" raylib/raymath.f" extend

\ Shared example words, including example-end.
s" raylib/common.f" extend

\ Compile the package and write the raylib image.
s" firth-raylib" rebuild

