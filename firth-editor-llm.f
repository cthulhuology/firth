\ Package the graphical editor onto the complete native LLM image.
\ Run from the Firth root using firth-llm; no model is opened during compilation.

\ Native graphics language and presentation helpers.
s" haiku-rdna/shader_source.f" extend

s" haiku-rdna/shader_language.f" extend

s" haiku-rdna/haiku_state.f" extend

s" haiku-rdna/haiku-rdna.f" extend

s" haiku-rdna/viewer.f" extend

s" haiku-rdna/haiku_slideshow.f" extend

s" haiku-rdna/play.f" extend

\ Font coverage, atlas and character-grid renderer.
s" shady/ttf.f" extend

s" shady/slug.f" extend

s" shady/slug-kernel.f" extend

s" shady/host.f" extend

s" shady/check.f" extend

s" shady/gpu.f" extend

s" shady/view.f" extend

s" shady/grid.f" extend

s" shady/crawl.f" extend

s" shady/show.f" extend

\ Editor, navigation, debugger, transcript and process support.
s" editor/shell-bindings.f" extend

s" editor/fork-bindings.f" extend

s" editor/model.f" extend

s" editor/inspect.f" extend

s" editor/navigate.f" extend

s" editor/data.f" extend

s" editor/debugger.f" extend

s" editor/schedule.f" extend

s" editor/execution.f" extend

s" editor/layout.f" extend

s" editor/graph.f" extend

s" editor/compile.f" extend

s" editor/fork.f" extend

s" editor/window.f" extend

s" editor/shell.f" extend

s" editor/main.f" extend

\ Preserve editor shutdown while terminating foreign model worker threads.
s" editor/llm.f" extend

\ Safe-boundary refresh and cancellation for synchronous string chat.
s" editor/chat.f" extend

\ Build a separate image so the regular editor remains available.
s" firth-editor-llm.next" rebuild

