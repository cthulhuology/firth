( Base fractal of Menger Sponge )

( stright definition: прямое определение )
: ifelse ( a b k - k==1?a:b ) 1 over - rot * rot rot * + ;

( use complex '*': используем комплексное умножение )
( [a+ib] * [k+i[1-k]] = ak + ai[1 - k] + ibk - b[1 - k] = ak - b[1 - k] + ai[1-k] + ibk )
( [a-ib] * [k+i[1-k]] = ak + ai[1 - k] - ibk + b[1 - k] = ak + b[1 - k] + ai[1-k] - ibk )
: ifelse ( a b k - k==1?a:b ) dup 1 - z* negate drop ;
x .49 < x .51 > t 1 mod .5 < ifelse

