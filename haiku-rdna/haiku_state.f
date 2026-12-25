\ Optional native Haiku scratch ABI: output RGBA at 0..15, 16 memory slots
\ at 16..79, random seed at 80; each invocation owns a 96-byte record.
\ s[2:3] is the output base and v2 is the invocation's byte offset.
package haiku-state
public
variable state-used
: state-reset 0 state-used ! ;
\ Mask only the side effect, restoring the full incoming EXEC immediately.
: state-store, ( data address byte-offset -- )
   {: data address offset :}
   active-predicate @ -1 <> if
      128 active-predicate @ 29 vopc, save-write-exec,
   then
   address data 2 offset global-store-b32, wait-stores,
   active-predicate @ -1 <> if restore-write-exec, then ;
\ Floor/modulo-16 indexing, then convert the bounded value to a byte address.
\ The final integer AND keeps NaN/Inf conversion from escaping the scratch area.
: state-address, ( dst index work -- )
   {: target index work :}
   target index rdna-floor, work $3d800000 v-literal,
   target target work rdna-fmul, target target rdna-fract,
   work $41800000 v-literal, target target work rdna-fmul,
   target target 256 + 7 vop1, target 143 target 27 vop2,
   target 130 target 24 vop2, target 258 target 37 vop2, ;
: state-load, ( dst address byte-offset -- )
   2 swap global-load-b32, wait-loads, ;
: initialize-state,
   \ Memory initial values are read-only kernargs at byte 32, seed starts at 0.
   16 0 do
      5 0 i 4 * 32 + s-load-b32, wait-scalar,
      6 5 v-mov, 2 6 2 i 4 * 16 + global-store-b32,
   loop
   6 0 v-literal, 2 6 2 80 global-store-b32, wait-stores, ;
end-package
