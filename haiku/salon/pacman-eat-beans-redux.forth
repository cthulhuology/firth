\ pacman eating beans
: n 5 ; : d dup ; : m 1.02 min ; 
: f d floor - ; : c cos abs ;
: jump ( y -- y' ) 
  t x n * floor pi / + 2 * c 2 /
  t 4 + 2 / c 4 ** * - ;
: flip ( x -- x' ) 1 swap - ;
: n-fold ( x -- x' )
  d n * floor .5 + n / - ;
: a ( -- x' y )
  x n-fold d * y ;
: b ( x' y h -- r' )
  - d * + sqrt 25 * 9 ** ;
: p ( -- x' )
  x t 4 + pi / f 1.6 * - 0.2 + ;
: v ( -- t' ) t 4 + pi 2 * / f ;

p d * y .5 - d * + 36 * 20 ** m flip y .5 - p atan2 abs t 10 * c .8 * - 16 * m * 0 max
\ pacman eating -- R

a .5 b flip 0 max d p 16 * < * p y .5 b m * v .5 >= *
\ beans taken and eaten -- G

a jump .7 b flip v d .5 < * 3 * m *
\ beans prepared -- B

dup rot + swap
\ color B adjusted
