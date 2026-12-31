\ Shared file and formatting helpers.
s" compat/io.f" extend

\ Subprocess bindings precede the volatile editor session range.
s" editor/shell-bindings.f" extend

\ Live-process bindings also precede the volatile editor session range.
s" editor/fork-bindings.f" extend

\ Editable document, undo/redo journals, and complete command history.
s" editor/model.f" extend

\ Native contexts, data watches, memory classification, and actual call edges.
s" editor/inspect.f" extend

\ Source definition, line, and reference navigation.
s" editor/navigate.f" extend

\ Secondary data dictionary, allocation ranges, and volatile metadata.
s" editor/data.f" extend

\ Clickable breakpoint state and call/data graph model.
s" editor/debugger.f" extend

\ Periodic native pauses keep the window and REPL available during computation.
s" editor/schedule.f" extend

\ Stopped instruction cache and validated source execution highlights.
s" editor/execution.f" extend

\ Responsive panel geometry and transcript word wrapping.
s" editor/layout.f" extend

\ Source-reference mirrors for words and named data.
s" editor/graph.f" extend

\ Snapshot compilation on context changes.
s" editor/compile.f" extend

\ Live-image background commands and their output/status service.
s" editor/fork.f" extend

\ Text atlas, multi-panel window, and vi/REPL input.
s" editor/window.f" extend

\ Native shell output routed through the transcript sink.
s" editor/shell.f" extend

\ Native reader entry and editor lifecycle.
s" editor/main.f" extend

\ Compile the package and write the graphical developer image.
s" firth-editor.next" rebuild

