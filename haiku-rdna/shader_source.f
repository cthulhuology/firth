\ Whitespace token scanner, comments and signed decimal/hex integer parsing.
\ No backend, shader-stage, haiku vocabulary, runtime or host EVALUATE dependency.
package shader-source
public
variable source-address
variable source-length
variable position
: more? position @ source-length @ < ;
: ch source-address @ position @ + c@ ;
: advance 1 position +! ;
: whitespace? ch 32 <= ;
: skip-line
   begin more? while ch 10 = if exit then advance repeat ;
: skip-comment
   advance begin more? while ch [char] ) = if advance exit then advance repeat
   true s" unclosed comment" ?err ;
: skip-space
   begin more? while
      whitespace? if advance else
      ch [char] \ = if skip-line else
      ch [char] ( = if skip-comment else exit then then then
   repeat ;
: next-token ( -- a u )
   skip-space position @ >r
   begin more? while whitespace? if source-address @ r@ + position @ r> - exit then advance repeat
   source-address @ r@ + position @ r> - ;
variable radix variable number-sign variable number-value
: digit-value ( c -- n )
   dup [char] 0 [char] 9 1+ within if [char] 0 - exit then
   32 or dup [char] a [char] f 1+ within if [char] a - 10 + exit then
   drop -1 ;
: integer? ( a u -- n flag )
   10 radix ! 1 number-sign ! 0 number-value !
   dup 0= if 2drop 0 false exit then
   over c@ [char] - = if -1 number-sign ! 1 /string then
   dup if over c@ [char] $ = if 16 radix ! 1 /string then then
   dup 0= if 2drop 0 false exit then
   bounds ?do
      i c@ digit-value dup 0< over radix @ >= or if drop 0 false unloop exit then
      number-value @ radix @ * + dup $ffffffff > if drop 0 false unloop exit then number-value !
   loop number-value @ number-sign @ * true ;
end-package
