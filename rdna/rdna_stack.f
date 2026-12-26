\ Reusable VGPR model stack and liveness allocator. Load rdna_asm.f first.
\ Language frontends choose reserved input registers through FIRST-TEMP.
package rdna-stack
public
\ Model stack contains VGPR numbers. dup/over/swap emit no instructions.
256 constant stack-capacity
variable model-limit 64 model-limit !
create model stack-capacity cells allot
variable sp
variable max-register
8192 constant root-capacity
create live-roots root-capacity cells allot
variable root-count
create return-model stack-capacity cells allot
variable return-depth
: push ( reg -- ) sp @ model-limit @ >= s" kernel stack overflow" ?err
   model sp @ cells + ! 1 sp +! ;
: pop ( -- reg ) sp @ 0= s" kernel stack underflow" ?err
   -1 sp +! model sp @ cells + @ ;
: peek ( -- reg ) sp @ 0= s" kernel stack underflow" ?err
   model sp @ 1- cells + @ ;
: live? ( reg -- flag )
   sp @ 0 ?do dup model i cells + @ = if drop true unloop exit then loop
   return-depth @ 0 ?do dup return-model i cells + @ = if drop true unloop exit then loop
   root-count @ 0 ?do dup live-roots i cells + @ = if drop true unloop exit then loop
   drop false ;
\ Salon value return stack. It holds VGPR aliases, not GPU return addresses.
\ Liveness includes these entries so a temporary cannot overwrite a saved value.
: rpush ( reg -- )
   return-depth @ model-limit @ >= s" kernel return stack overflow" ?err
   return-model return-depth @ cells + ! 1 return-depth +! ;
: rpop ( -- reg )
   return-depth @ 0= s" kernel return stack underflow" ?err
   -1 return-depth +! return-model return-depth @ cells + @ ;
: rpeek ( -- reg )
   return-depth @ 0= s" kernel return stack underflow" ?err
   return-model return-depth @ 1- cells + @ ;
: reset-stacks ( -- ) 0 sp ! 0 return-depth ! 0 root-count ! 0 max-register ! ;
\ Additional live values held by branch snapshots, outside the current stacks.
: root-push ( reg -- )
   root-count @ root-capacity >= s" branch root limit" ?err
   live-roots root-count @ cells + ! 1 root-count +! ;
variable register-limit 32 register-limit !
variable first-temp
3 first-temp !
: reg-new ( -- reg )
   register-limit @ 1 257 within 0= s" invalid VGPR budget" ?err
   first-temp @ 0 register-limit @ within 0= s" invalid first temporary" ?err
   register-limit @ first-temp @ do i live? 0= if
      i 1+ max-register @ max max-register ! i unloop exit then loop
   true s" kernel VGPR budget exhausted" ?err ;
variable lhs variable rhs variable opcode variable dst
: alu-binary ( op -- )
   opcode ! pop rhs ! pop lhs ! reg-new dst !
   dst @ lhs @ 256 + rhs @ opcode @ vop2, dst @ push ;
: reverse-binary ( op -- )
   opcode ! pop lhs ! pop rhs ! reg-new dst !
   dst @ lhs @ 256 + rhs @ opcode @ vop2, dst @ push ;
: unary ( op -- )
   opcode ! pop lhs ! reg-new dst !
   dst @ lhs @ 256 + opcode @ vop1, dst @ push ;
: literal, ( n -- )
   dup -2147483648 < over $ffffffff > or s" literal outside 32 bits" ?err
   reg-new dup >r swap v-literal, r> push ;
\ Lower register-level operations while keeping input aliases live during
\ allocation. Scratch/result registers are distinct from all model values.
\ The called emitter owns no allocator state and must preserve its inputs.
variable lower-op variable lower-d variable lower-a variable lower-b
variable lower-w0 variable lower-w1
: lower-unary ( emitter-xt -- )
   lower-op ! reg-new lower-d ! pop lower-a !
   lower-d @ lower-a @ lower-op @ execute lower-d @ push ;
: lower-unary-work ( emitter-xt -- )
   lower-op ! reg-new dup lower-w0 ! push reg-new lower-d !
   pop drop pop lower-a !
   lower-d @ lower-a @ lower-w0 @ lower-op @ execute lower-d @ push ;
: lower-binary ( emitter-xt -- )
   lower-op ! reg-new lower-d ! pop lower-b ! pop lower-a !
   lower-d @ lower-a @ lower-b @ lower-op @ execute lower-d @ push ;
: lower-binary-work ( emitter-xt -- )
   lower-op ! reg-new dup lower-w0 ! push reg-new lower-d !
   pop drop pop lower-b ! pop lower-a !
   lower-d @ lower-a @ lower-b @ lower-w0 @ lower-op @ execute lower-d @ push ;
: lower-binary-work2 ( emitter-xt -- )
   lower-op ! reg-new dup lower-w0 ! push reg-new dup lower-w1 ! push
   reg-new lower-d ! pop drop pop drop pop lower-b ! pop lower-a !
   lower-d @ lower-a @ lower-b @ lower-w0 @ lower-w1 @ lower-op @ execute lower-d @ push ;

\ General scratch reservation for multi-step library functions (e.g. atan2).
\ Keep inputs and each reserved scratch live until the result is allocated.
create lower-work 6 cells allot
: reserve-work ( n -- )
   dup 0< over 6 > or s" scratch count outside 0..6" ?err
   0 ?do reg-new dup lower-work i cells + ! push loop ;
: release-work ( n -- ) 0 ?do pop drop loop ;
: pass-work ( n -- ) 0 ?do lower-work i cells + @ loop ;
: lower-unary-works ( n emitter-xt -- )
   {: n emitter :}
   sp @ 1 < s" kernel stack underflow" ?err
   n reserve-work reg-new lower-d ! n release-work pop lower-a !
   lower-d @ lower-a @ n pass-work emitter execute lower-d @ push ;
: lower-binary-works ( n emitter-xt -- )
   {: n emitter :}
   sp @ 2 < s" kernel stack underflow" ?err
   n reserve-work reg-new lower-d ! n release-work pop lower-b ! pop lower-a !
   lower-d @ lower-a @ lower-b @ n pass-work emitter execute lower-d @ push ;

\ Lower a binary operation on two (real,imaginary) pairs into a result pair.
\ Reserve every scratch and both outputs while all four inputs remain live.
\ This also protects aliases below the inputs and on the value return stack.
: lower-pair-binary ( scratch-count emitter-xt -- )
   0 0 0 0 0 0 {: n emitter real imag ar ai br bi :}
   sp @ 4 < s" kernel stack underflow" ?err
   n reserve-work reg-new dup push to real reg-new to imag
   pop drop n release-work pop to bi pop to br pop to ai pop to ar
   real imag ar ai br bi n pass-work emitter execute
   real push imag push ;

\ Side-effect emitter with two inputs and scratch, without an output model value.
: lower-binary-effect ( n emitter-xt -- )
   0 0 {: n emitter a b :}
   sp @ 2 < s" kernel stack underflow" ?err
   n reserve-work n release-work pop to b pop to a
   a b n pass-work emitter execute ;
end-package
