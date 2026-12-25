\ Load the raylib bindings and run the headless FFI checks.
\ Feed this file on stdin from the repository root:
\   ./firth < raylib/session-smoke.f

s" raylib/compat.f" run

s" compat loaded" type cr

s" raylib/cstruct.f" run

s" raylib/raylib_structs.f" run

s" structs loaded" type cr

s" raylib/raylib.f" run

s" raylib/bools.f" run

s" raylib loaded" type cr

s" raylib/raylib_enums.f" run

s" raylib/helpers.f" run

s" raylib/raymath.f" run

s" raylib/common.f" run

s" common loaded" type cr

s" raylib/smoke.f" run

smoke

bye
