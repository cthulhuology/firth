\ TrueType reader. Composite glyphs are skipped.
s" shady/ttf.f" extend

\ Slug preprocessor and CPU coverage.
s" shady/slug.f" extend

\ gfx1151 Slug kernels.
s" shady/slug-kernel.f" extend

\ Shared atlas, readback, and guards.
s" shady/host.f" extend

\ CPU outline and coverage checks.
s" shady/check.f" extend

\ Headless GPU coverage checks.
s" shady/gpu.f" extend

\ Glyph dump and window.
s" shady/view.f" extend

\ Character grid.
s" shady/grid.f" extend

\ Perspective crawl frame.
s" shady/crawl.f" extend

\ Haiku-masked crawl.
s" shady/show.f" extend

\ Compile the package and write the Slug image.
s" firth-shady" rebuild
