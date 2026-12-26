\ Linux x86_64 FUSE 3 API 31 bindings and guarded dispatcher.
s" fuse/fuse3.f" extend

\ Optional policy callbacks and C entry points.
s" fuse/fuse_callbacks.f" extend

\ Configuration filesystem policy.
s" fuse/example.f" extend

\ Optional single-reader epoll loop.
s" fuse/epoll_example.f" extend

\ Foreground mounted example with partial-open cleanup.
s" fuse/serve.f" extend

\ Build the native FUSE library image.
s" firth-fuse" rebuild

