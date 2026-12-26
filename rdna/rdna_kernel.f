\ Optional output-buffer kernel ABI used by the initial experiments.
\ This preset is separate from the reusable instruction and math libraries.
\ Entry: s[0:1]=kernarg pointer, s2=group ID, v0=local ID; workgroups are 32x1x1.
package rdna-kernel
public
: s-load-output, 2 0 0 s-load-b64, ;
: store-output, ( data-vgpr -- ) 2 swap 2 0 global-store-b32, ;
: prologue,
   $84048502 d,                         \ preserve group ID in s4 before loading output
   s-load-output, wait-scalar,
   1 4 0 37 vop2,                      \ v1 = global ID
   2 130 1 24 vop2, ;                  \ v2 = global ID * 4
end-package
