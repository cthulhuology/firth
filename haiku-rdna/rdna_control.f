\ Reusable branch/model reconciliation. Requires asm, stack and math modules.
\ Both expression arms emit VALU code. Conditional side effects must consult
\ active-predicate; -1 means every lane, otherwise a float32 0/1 VGPR mask.
package rdna-control
16 constant branch-limit
\ Frame layout: entry depths, then depths, root mark, condition, parent, else;
\ then four 256-cell model snapshots: entry data/return, then data/return.
1032 constant frame-cells
create frames branch-limit frame-cells * cells allot
variable branch-depth
: frame ( -- a ) branch-depth @ 1- frame-cells * cells frames + ;
: field ( index -- a ) cells frame + ;
: snapshot ( index -- a ) 256 * 8 + field ;
: hold ( a n -- ) 0 ?do dup i cells + @ root-push loop drop ;
: entry!
   sp @ 0 field ! return-depth @ 1 field !
   model 0 snapshot sp @ cells move return-model 1 snapshot return-depth @ cells move
   model sp @ hold return-model return-depth @ hold ;
: restore-entry
   0 field @ sp ! 1 field @ return-depth !
   0 snapshot model sp @ cells move 1 snapshot return-model return-depth @ cells move ;
: then!
   sp @ 2 field ! return-depth @ 3 field !
   model 2 snapshot sp @ cells move return-model 3 snapshot return-depth @ cells move
   model sp @ hold return-model return-depth @ hold ;
public
variable active-predicate
-1 active-predicate !
: reset-control ( -- ) 0 branch-depth ! -1 active-predicate ! ;
: branch-if ( -- )
   branch-depth @ branch-limit >= s" if nesting limit" ?err
   1 branch-depth +! root-count @ 4 field !
   pop dup root-push reg-new {: input condition :}
   condition input rdna-truth, condition root-push condition 5 field !
   active-predicate @ 6 field ! 0 7 field ! entry!
   active-predicate @ -1 = if condition active-predicate ! else
      reg-new dup root-push dup >r condition active-predicate @ rdna-fmul,
      r> active-predicate !
   then ;
: branch-else ( -- )
   branch-depth @ 0= s" else without if" ?err
   7 field @ s" duplicate else" ?err
   then! restore-entry 1 7 field !
   reg-new dup root-push dup >r 5 field @ rdna-not, r> active-predicate !
   6 field @ -1 <> if
      reg-new dup root-push dup >r active-predicate @ 6 field @ rdna-fmul,
      r> active-predicate !
   then ;
: merge-stack ( false-model true-model count -- )
   0 0 0 {: no yes count false-reg true-reg target :}
   count 0 ?do
      no i cells + @ yes i cells + @ 2dup <> if
         to true-reg to false-reg reg-new to target
         target 5 field @ false-reg true-reg rdna-select,
         target no i cells + !
      else 2drop then
   loop ;
: branch-then ( -- )
   branch-depth @ 0= s" then without if" ?err
   7 field @ 0= if then! restore-entry then
   sp @ 2 field @ <> return-depth @ 3 field @ <> or
   s" branch stack depth mismatch" ?err
   model sp @ hold return-model return-depth @ hold
   model 2 snapshot sp @ merge-stack
   return-model 3 snapshot return-depth @ merge-stack
   6 field @ active-predicate ! 4 field @ root-count ! -1 branch-depth +! ;
: finish-control ( -- ) branch-depth @ s" unclosed if" ?err ;
end-package
