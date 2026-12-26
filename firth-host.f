\ Shared native compatibility words, independent of graphics and GPU libraries.
s" compat/core.f" extend

\ Exceptions, locals, deferred words, heap bindings, and C callbacks.
s" compat/host.f" extend

\ File output, mmap, unsigned fields, and process-local callback storage.
s" compat/io.f" extend

\ Build the common parent for the four library packages.
s" firth-host" rebuild

