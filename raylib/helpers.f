\ Vector, color, camera, and key helpers used by the examples.
\ Float arguments are on the float stack. y or z is the top value.

\ Store x then y.

: Vector2, ( F: x y -- )
    fswap sf, sf, ;

\ Name a Vector2 in the data space.

: Vector2: ( F: x y "name" -- )
    scratch>
    ['] create call-xt
    Vector2,
    >scratch ; immediate

\ Store x at a and y at a+4.

: Vector2! ( a -- ) ( F: x y -- )
    dup 4 + sf! sf! ;

\ Store x, y, then z.

: Vector3, ( F: x y z -- )
    frot sf, fswap sf, sf, ;

\ Name a Vector3 in the data space.

: Vector3: ( F: x y z "name" -- )
    scratch>
    ['] create call-xt
    Vector3,
    >scratch ; immediate

\ Store x at a, y at a+4, and z at a+8.

: Vector3! ( a -- ) ( F: x y z -- )
    dup 8 + sf! dup 4 + sf! sf! ;

\ Load x, y, and z.

: Vector3@ ( a -- ) ( F: -- x y z )
    dup sf@ dup 4 + sf@ 8 + sf@ ;

\ Add x, y, and z into the vector at a.

: Vector3+ ( a -- ) ( F: x y z -- )
    dup 8 + sf@ f+ dup 8 + sf!
    dup 4 + sf@ f+ dup 4 + sf!
    dup sf@ f+ sf! ;

\ Load the first float.

: .x ( a -- ) ( F: -- x )
    sf@ ;

\ Store the first float.

: .x! ( a -- ) ( F: x -- )
    sf! ;

\ Load the float at a+4.

: .y ( a -- ) ( F: -- y )
    4 + sf@ ;

\ Store the float at a+4.

: .y! ( a -- ) ( F: y -- )
    4 + sf! ;

\ Load the float at a+8.

: .z ( a -- ) ( F: -- z )
    8 + sf@ ;

\ Store the float at a+8.

: .z! ( a -- ) ( F: z -- )
    8 + sf! ;

\ Store two Vector3 values, minimum then maximum.

: BoundingBox, ( F: x0 y0 z0 x1 y1 z1 -- )
    Vector3, Vector3, ;

\ Name a bounding box in the data space.

: BoundingBox: ( F: x0 y0 z0 x1 y1 z1 "name" -- )
    scratch>
    ['] create call-xt
    BoundingBox,
    >scratch ; immediate

\ Store six floats. zmax is the top float.

: BoundingBox! ( a -- ) ( F: xmin ymin zmin xmax ymax zmax -- )
    dup 20 + sf! dup 16 + sf! dup 12 + sf!
    dup 8 + sf! dup 4 + sf! sf! ;

\ Name a Camera3D. The fields are appended by :Camera.position and the rest.

: Camera: ( "name" -- )
    ['] create call-xt ; immediate

\ Append a position Vector3.

: :Camera.position ( F: x y z -- )
    Vector3, ;

\ The position is the first field.

: Camera.position ( a -- a ) ;

\ Append a target Vector3.

: :Camera.target ( F: x y z -- )
    Vector3, ;

\ The target begins twelve bytes in.

: Camera.target ( a -- a' )
    12 + ;

\ Append an up Vector3.

: :Camera.up ( F: x y z -- )
    Vector3, ;

\ The up vector begins twenty-four bytes in.

: Camera.up ( a -- a' )
    24 + ;

\ Append the field of view.

: :Camera.fovy ( F: r -- )
    sf, ;

\ The field of view is a float at offset 36.

: Camera.fovy ( a -- a' )
    36 + ;

\ Append the projection as a 32-bit integer, keeping the camera 44 bytes.

: :Camera.proj ( n -- )
    here l! 4 allot ;

\ The projection integer is at offset 40.

: Camera.proj ( a -- a' )
    40 + ;

\ Pack r, g, b, and a into a raylib Color cell. a is the top cell.

: RGBA ( r g b a -- color )
    24 lshift swap 16 lshift or swap 8 lshift or or ;

\ Define a word that pushes a color cell.

: Color: ( n "name" -- )
    ['] constant call-xt ; immediate

\ Low byte of a packed color.

: .red ( color -- r )
    $ff and ;

\ Replace the low byte.

: .red! ( color r -- color' )
    $ff and or ;

\ Second byte of a packed color.

: .green ( color -- g )
    $ff00 and 8 rshift ;

\ Replace the second byte.

: .green! ( color g -- color' )
    8 lshift $ff00 and or ;

\ Third byte of a packed color.

: .blue ( color -- b )
    $ff0000 and 16 rshift ;

\ Replace the third byte.

: .blue! ( color b -- color' )
    16 lshift $ff0000 and or ;

\ High byte of a packed color.

: .alpha ( color -- a )
    $ff000000 and 24 rshift ;

\ Replace the high byte.

: .alpha! ( color a -- color' )
    24 lshift $ff000000 and or ;

\ Define a word that pushes a float.

: float: ( F: r "name" -- )
    ['] fconstant call-xt ; immediate

\ True when the key is down. Raylib's boolean is the low bit.

: down ( key -- flag )
    IsKeyDown 1 and ;

\ True when the key is up.

: up ( key -- flag )
    IsKeyUp 1 and ;

\ Light gray.

200 200 200 255 RGBA constant LIGHTGRAY

\ Gray.

130 130 130 255 RGBA constant GRAY

\ Dark gray.

80 80 80 255 RGBA constant DARKGRAY

\ Yellow.

253 249 0 255 RGBA constant YELLOW

\ Gold.

255 203 0 255 RGBA constant GOLD

\ Orange.

255 161 0 255 RGBA constant ORANGE

\ Pink.

255 109 194 255 RGBA constant PINK

\ Red.

230 41 55 255 RGBA constant RED

\ Maroon.

190 33 55 255 RGBA constant MAROON

\ Green.

0 228 48 255 RGBA constant GREEN

\ Lime.

0 158 47 255 RGBA constant LIME

\ Dark green.

0 117 44 255 RGBA constant DARKGREEN

\ Sky blue.

102 191 255 255 RGBA constant SKYBLUE

\ Blue.

0 121 241 255 RGBA constant BLUE

\ Dark blue.

0 82 172 255 RGBA constant DARKBLUE

\ Purple.

200 122 255 255 RGBA constant PURPLE

\ Violet.

135 60 190 255 RGBA constant VIOLET

\ Dark purple.

112 31 126 255 RGBA constant DARKPURPLE

\ Beige.

211 176 131 255 RGBA constant BEIGE

\ Brown.

127 106 79 255 RGBA constant BROWN

\ Dark brown.

76 63 47 255 RGBA constant DARKBROWN

\ White.

255 255 255 255 RGBA constant WHITE

\ Black.

0 0 0 255 RGBA constant BLACK

\ Fully transparent. Raylib calls this BLANK; that name stays available.

0 0 0 0 RGBA constant TRANSPARENT

\ Magenta.

255 0 255 255 RGBA constant MAGENTA

\ Ray white.

245 245 245 255 RGBA constant RAYWHITE

\ Key: NULL, used for no key pressed.

0 constant KEY_NULL

\ Key: '

39 constant KEY_APOSTROPHE

\ Key: ,

44 constant KEY_COMMA

\ Key: -

45 constant KEY_MINUS

\ Key: .

46 constant KEY_PERIOD

\ Key: /

47 constant KEY_SLASH

\ Key: 0

48 constant KEY_ZERO

\ Key: 1

49 constant KEY_ONE

\ Key: 2

50 constant KEY_TWO

\ Key: 3

51 constant KEY_THREE

\ Key: 4

52 constant KEY_FOUR

\ Key: 5

53 constant KEY_FIVE

\ Key: 6

54 constant KEY_SIX

\ Key: 7

55 constant KEY_SEVEN

\ Key: 8

56 constant KEY_EIGHT

\ Key: 9

57 constant KEY_NINE

\ Key: ;

59 constant KEY_SEMICOLON

\ Key: =

61 constant KEY_EQUAL

\ Key: A | a

65 constant KEY_A

\ Key: B | b

66 constant KEY_B

\ Key: C | c

67 constant KEY_C

\ Key: D | d

68 constant KEY_D

\ Key: E | e

69 constant KEY_E

\ Key: F | f

70 constant KEY_F

\ Key: G | g

71 constant KEY_G

\ Key: H | h

72 constant KEY_H

\ Key: I | i

73 constant KEY_I

\ Key: J | j

74 constant KEY_J

\ Key: K | k

75 constant KEY_K

\ Key: L | l

76 constant KEY_L

\ Key: M | m

77 constant KEY_M

\ Key: N | n

78 constant KEY_N

\ Key: O | o

79 constant KEY_O

\ Key: P | p

80 constant KEY_P

\ Key: Q | q

81 constant KEY_Q

\ Key: R | r

82 constant KEY_R

\ Key: S | s

83 constant KEY_S

\ Key: T | t

84 constant KEY_T

\ Key: U | u

85 constant KEY_U

\ Key: V | v

86 constant KEY_V

\ Key: W | w

87 constant KEY_W

\ Key: X | x

88 constant KEY_X

\ Key: Y | y

89 constant KEY_Y

\ Key: Z | z

90 constant KEY_Z

\ Key: [

91 constant KEY_LEFT_BRACKET

\ Key: backslash

92 constant KEY_BACKSLASH

\ Key: ]

93 constant KEY_RIGHT_BRACKET

\ Key: `

96 constant KEY_GRAVE

\ Key: Space

32 constant KEY_SPACE

\ Key: Esc

256 constant KEY_ESCAPE

\ Key: Enter

257 constant KEY_ENTER

\ Key: Tab

258 constant KEY_TAB

\ Key: Backspace

259 constant KEY_BACKSPACE

\ Key: Ins

260 constant KEY_INSERT

\ Key: Del

261 constant KEY_DELETE

\ Key: Cursor right

262 constant KEY_RIGHT

\ Key: Cursor left

263 constant KEY_LEFT

\ Key: Cursor down

264 constant KEY_DOWN

\ Key: Cursor up

265 constant KEY_UP

\ Key: Page up

266 constant KEY_PAGE_UP

\ Key: Page down

267 constant KEY_PAGE_DOWN

\ Key: Home

268 constant KEY_HOME

\ Key: End

269 constant KEY_END

\ Key: Caps lock

280 constant KEY_CAPS_LOCK

\ Key: Scroll lock

281 constant KEY_SCROLL_LOCK

\ Key: Num lock

282 constant KEY_NUM_LOCK

\ Key: Print screen

283 constant KEY_PRINT_SCREEN

\ Key: Pause

284 constant KEY_PAUSE

\ Key: F1

290 constant KEY_F1

\ Key: F2

291 constant KEY_F2

\ Key: F3

292 constant KEY_F3

\ Key: F4

293 constant KEY_F4

\ Key: F5

294 constant KEY_F5

\ Key: F6

295 constant KEY_F6

\ Key: F7

296 constant KEY_F7

\ Key: F8

297 constant KEY_F8

\ Key: F9

298 constant KEY_F9

\ Key: F10

299 constant KEY_F10

\ Key: F11

300 constant KEY_F11

\ Key: F12

301 constant KEY_F12

\ Key: Shift left

340 constant KEY_LEFT_SHIFT

\ Key: Control left

341 constant KEY_LEFT_CONTROL

\ Key: Alt left

342 constant KEY_LEFT_ALT

\ Key: Super left

343 constant KEY_LEFT_SUPER

\ Key: Shift right

344 constant KEY_RIGHT_SHIFT

\ Key: Control right

345 constant KEY_RIGHT_CONTROL

\ Key: Alt right

346 constant KEY_RIGHT_ALT

\ Key: Super right

347 constant KEY_RIGHT_SUPER

\ Key: KB menu

348 constant KEY_KB_MENU

\ Key: Keypad 0

320 constant KEY_KP_0

\ Key: Keypad 1

321 constant KEY_KP_1

\ Key: Keypad 2

322 constant KEY_KP_2

\ Key: Keypad 3

323 constant KEY_KP_3

\ Key: Keypad 4

324 constant KEY_KP_4

\ Key: Keypad 5

325 constant KEY_KP_5

\ Key: Keypad 6

326 constant KEY_KP_6

\ Key: Keypad 7

327 constant KEY_KP_7

\ Key: Keypad 8

328 constant KEY_KP_8

\ Key: Keypad 9

329 constant KEY_KP_9

\ Key: Keypad .

330 constant KEY_KP_DECIMAL

\ Key: Keypad /

331 constant KEY_KP_DIVIDE

\ Key: Keypad *

332 constant KEY_KP_MULTIPLY

\ Key: Keypad -

333 constant KEY_KP_SUBTRACT

\ Key: Keypad +

334 constant KEY_KP_ADD

\ Key: Keypad Enter

335 constant KEY_KP_ENTER

\ Key: Keypad =

336 constant KEY_KP_EQUAL

\ Key: Android back button

4 constant KEY_BACK

\ Key: Android menu button

5 constant KEY_MENU

\ Key: Android volume up button

24 constant KEY_VOLUME_UP

\ Key: Android volume down button

25 constant KEY_VOLUME_DOWN

