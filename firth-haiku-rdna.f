\ Package the native haiku compiler onto firth-rdna.
s" haiku-rdna/shader_source.f" extend

\ Colon-definition language shared by native frontends.
s" haiku-rdna/shader_language.f" extend

\ Per-pixel scratch ABI.
s" haiku-rdna/haiku_state.f" extend

\ Haiku words lowered to RDNA.
s" haiku-rdna/haiku-rdna.f" extend

\ Canvas, source, and frame helpers.
s" haiku-rdna/viewer.f" extend

\ Directory playlist.
s" haiku-rdna/haiku_slideshow.f" extend

\ haiku, salon, and export-haiku.
s" haiku-rdna/play.f" extend

\ Compile the package and write the native haiku image.
s" firth-haiku-rdna" rebuild
