\ --- x,y for hole ---
: xh ( -- x )
  x .5 - ;
: yh ( -- y )
  y .5 - ;
\ --- x,y for wings ---
: xw ( -- xw )
  xh 12 * ;
: yw ( -- yw )
  yh .13 +
  t 2 * sin 30 / - 12 * ;
\ --- t in second frame ---
: ts ( -- t )
  t dup floor - ;
\ --- t in phase ---
: tp ( -- t ) 
  ts pi * 2 * ;
\ --- radius at x,y ---
: r ( x y -- r )
  dup * swap dup * + sqrt ;
\ ---------------------
: wings ( -- w )
  0 1 xw cos t 2.5 * sin *
  xh abs .5 + * yw - abs -
  1 xh 2.3 * abs - sqrt * 0 max
  9 ** 12 * 1 min swap drop ;
: hole ( -- h )
  xh yh r 5 over / tp + 
  sin abs over 9 * 4 ** **
  wings 9 * - ;
\ ---------------------
hole wings 
