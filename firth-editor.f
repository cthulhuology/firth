\ Shared file and formatting helpers.
s" compat/io.f" extend

\ Editable document, undo/redo journals, and complete command history.
s" editor/model.f" extend

\ Native contexts, data watches, memory classification, and actual call edges.
s" editor/inspect.f" extend

\ Source definition, line, and reference navigation.
s" editor/navigate.f" extend

\ Periodic native pauses keep the window and REPL available during computation.
s" editor/schedule.f" extend

\ Responsive panel geometry and transcript word wrapping.
s" editor/layout.f" extend

\ Snapshot compilation on context changes.
s" editor/compile.f" extend

\ Text atlas, multi-panel window, and vi/REPL input.
s" editor/window.f" extend

\ Native reader entry and editor lifecycle.
s" editor/main.f" extend

\ Compile the package and write the graphical developer image.
s" firth-editor.next" rebuild

