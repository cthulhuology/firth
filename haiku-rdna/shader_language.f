\ Reusable bounded token-language compiler. Requires shader_source.f only.
\ Resolver callback: ( token-a token-u -- parameter action-xt ). Actions consume
\ their parameter and emit backend code; no source text is host EVALUATE'd.
\ Colon bodies retain resolved actions and immutable references to earlier
\ definitions, preserving Forth binding across later redefinitions.
package shader-language
public
variable language-permissive
variable language-warning-count
\ Optional observer callbacks: ( token-a token-u expansion-depth -- ).
\ Zero disables observation. Observers must not mutate compiler/source state.
variable language-before variable language-after
private
512 constant definition-limit
16384 constant action-limit
64 constant expansion-limit
100000 constant emission-limit
create definitions definition-limit 4 * cells allot
create actions action-limit 4 * cells allot
variable definition-count variable action-count variable resolver
variable expansion-depth variable emitted-actions
variable defining-name variable defining-length variable body-start

: definition ( index -- addr ) 4 * cells definitions + ;
: action ( index -- addr ) 4 * cells actions + ;
: folded ( c -- c ) dup [char] A [char] Z 1+ within if 32 or then ;
: same-name? ( a u b v -- flag )
   {: a u b v :}
   u v <> if false exit then
   u 0 ?do a i + c@ folded b i + c@ folded <> if false unloop exit then loop true ;
: find-definition ( a u -- index true | false )
   {: a u :}
   definition-count @ 0 ?do
      definition-count @ 1- i - dup definition >r
      a u r@ @ r@ cell+ @ same-name? r> drop if true unloop exit then drop
   loop false ;
: append-action ( parameter xt token-a token-u -- )
   action-count @ action-limit >= s" shader definition action limit" ?err
   action-count @ action >r
   r@ 3 cells + ! r@ 2 cells + ! r@ cell+ ! r> ! 1 action-count +! ;
: perform-action ( parameter xt a u depth -- )
   {: parameter xt a u depth :}
   language-before @ ?dup if >r a u depth r> execute then
   parameter xt execute
   language-after @ ?dup if >r a u depth r> execute then ;
: expand-definition ( index -- )
   expansion-depth @ expansion-limit >= s" shader definition nesting limit" ?err
   1 expansion-depth +!
   definition dup 2 cells + @ swap 3 cells + @ over + swap ?do
      emitted-actions @ emission-limit >= s" shader expansion action limit" ?err
      1 emitted-actions +!
      i action >r r@ @ r@ cell+ @ r@ 2 cells + @ r> 3 cells + @
      expansion-depth @ perform-action
   loop -1 expansion-depth +! ;
: resolve-action ( a u -- parameter xt )
   \ SwiftForth's number recognizer wins over numeric-named definitions.
   \ Ask the frontend to emit that literal instead of expanding the name.
   2dup >float if fdrop resolver @ execute exit then
   2dup find-definition if >r 2drop r> ['] expand-definition else resolver @ execute then ;
: capture-definition
   definition-count @ definition-limit >= s" shader definition limit" ?err
   next-token dup 0= s" missing shader definition name" ?err
   2dup s" :" same-name? >r 2dup s" ;" same-name? r> or
   s" invalid shader definition name" ?err
   defining-length ! defining-name ! action-count @ body-start !
   begin
      next-token dup 0= if
         language-permissive @ if
            1 language-warning-count +! 2drop body-start @ action-count ! exit then
         true s" unclosed shader definition" ?err
      then
      2dup s" ;" same-name? if 2drop
         definition-count @ definition >r
         defining-name @ r@ ! defining-length @ r@ cell+ !
         body-start @ r@ 2 cells + !
         action-count @ body-start @ - r> 3 cells + !
         1 definition-count +! exit
      then
      2dup s" :" same-name? if
         language-permissive @ 0= s" nested shader definition" ?err
         1 language-warning-count +!
      then
      2dup >r >r resolve-action r> r> append-action
   again ;
: resolve-and-perform ( a u -- )
   {: a u :} a u resolve-action a u expansion-depth @ perform-action ;
public
\ Reset on every compilation/reload: definitions never escape the source lifetime.
\ Names point into the caller's stable source buffer, required until this returns.
: compile-shader-language ( a u resolver-xt -- )
   resolver ! source-length ! source-address ! 0 position ! 0 language-warning-count !
   0 definition-count ! 0 action-count ! 0 expansion-depth ! 0 emitted-actions !
   begin next-token dup while
      2dup s" :" same-name? if 2drop capture-definition else
         2dup s" ;" same-name? if
            language-permissive @ 0= s" stray shader semicolon" ?err
            1 language-warning-count +! 2drop
         else resolve-and-perform then
      then
   repeat 2drop ;
end-package
