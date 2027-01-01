\ Exercise editor/chat.f without depending on the optional LLM checkout or GPU.
s" tests/editor-chat-mocks.f" extend

s" editor/chat.f" extend

\ The image oracle substitutes its private output destination.
s" editor-chat-oracle" rebuild

