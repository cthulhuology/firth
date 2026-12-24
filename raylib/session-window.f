\ Draw one hidden frame and close the window.
\ Feed this on stdin from the repository root:
\   ./firth < raylib/session-window.f

s" raylib/compat.f" run

s" raylib/cstruct.f" run

s" raylib/raylib_structs.f" run

s" raylib/raylib.f" run

s" raylib/bools.f" run

s" raylib/raylib_enums.f" run

s" raylib/helpers.f" run

s" raylib/raymath.f" run

s" raylib/common.f" run

FLAG_WINDOW_HIDDEN SetConfigFlags

800 450 z" firth raylib" InitWindow

BeginDrawing

RAYWHITE ClearBackground

z" firth" 120 200 40 DARKGRAY DrawText

EndDrawing

CloseWindow

s" window ok" type cr

bye
