\ Package the haiku compiler and raylib player onto firth-raylib.
s" haiku/glsl.f" extend

\ Salon to GLSL compiler. Haiku names stay out of the Forth dictionary.
s" haiku/compile.f" extend

\ File, directory, sample, and URL entry points.
s" haiku/run.f" extend

\ Compile the package and write the haiku image.
s" firth-haiku" rebuild
