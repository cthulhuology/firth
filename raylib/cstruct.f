\ Packed C struct fields for the raylib bindings.
\ A size word pushes its byte count. A field word adds its offset.
\ No padding is inserted; Shader uses c_long so the following pointer
\ stays at offset 8, matching the C layout the bindings copy.

\ Byte length accumulated for the struct being defined.

0 value (sizeof)

\ Element count for the next field. One means a scalar field.

1 value (array)

\ Absolute address of the size word's immediate, patched by ;struct.

0 value patch-xt

\ Emit a field that returns addr+offset. Offset zero is a bare return.

: emit-field ( offset -- )
    dup 0= if drop $c3 ,c exit then
    $48 ,c $05 ,c
    dup 255 and ,c
    8 rshift dup 255 and ,c
    8 rshift dup 255 and ,c
    8 rshift 255 and ,c
    $c3 ,c ;

\ Create a field at the current size and advance the size by n bytes.

: (c_struct) ( n "name" -- )
    scratch>
    (array) 1 to (array) *
    (sizeof) tuck + to (sizeof)
    entry,
    emit-field
    >scratch ;

\ Define a field whose size is already on the stack.

: c_struct ( n "name" -- )
    scratch>
    (c_struct) ; immediate

\ One-byte field.

: c_char ( "name" -- )
    1 (c_struct) ; immediate

\ Two-byte field.

: c_short ( "name" -- )
    2 (c_struct) ; immediate

\ Four-byte field.

: c_int ( "name" -- )
    4 (c_struct) ; immediate

\ Eight-byte field.

: c_long ( "name" -- )
    8 (c_struct) ; immediate

\ Four-byte float field.

: c_float ( "name" -- )
    4 (c_struct) ; immediate

\ Eight-byte float field.

: c_double ( "name" -- )
    8 (c_struct) ; immediate

\ Pointer field.

: c_void* ( "name" -- )
    8 (c_struct) ; immediate

\ Pointer-to-pointer field.

: c_void** ( "name" -- )
    8 (c_struct) ; immediate

\ Pointer field. The pointed-to width does not change the slot size.

: c_char* ( "name" -- )
    8 (c_struct) ; immediate

\ Pointer field.

: c_short* ( "name" -- )
    8 (c_struct) ; immediate

\ Pointer field.

: c_int* ( "name" -- )
    8 (c_struct) ; immediate

\ Pointer field.

: c_long* ( "name" -- )
    8 (c_struct) ; immediate

\ Pointer field.

: c_float* ( "name" -- )
    8 (c_struct) ; immediate

\ Pointer field.

: c_double* ( "name" -- )
    8 (c_struct) ; immediate

\ Begin a struct. The name will push the finished byte size.

: struct ( "name" -- )
    scratch>
    entry,
    'c 'code + to patch-xt
    0 const,
    0 to (sizeof)
    1 to (array)
    >scratch ; immediate

\ Begin a struct whose initial size is an existing struct's size.
\ The name is extends so the compiler's extend remains available.

: extends ( n "name" -- )
    scratch>
    to (sizeof)
    1 to (array)
    entry,
    'c 'code + to patch-xt
    (sizeof) const,
    >scratch ; immediate

\ Repeat the next field n times.

: [] ( n -- )
    scratch>
    to (array)
    >scratch ; immediate

\ Store the finished size into the struct word and clear the accumulators.

: ;struct ( -- )
    (sizeof) patch-xt 10 + !
    0 to (sizeof)
    1 to (array)
    0 to patch-xt ;

