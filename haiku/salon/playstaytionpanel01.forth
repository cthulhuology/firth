( x = rcosat, y = rsinbt )
: n 1 + 2 / ;
: r x .5 - 2 ** y .5 - 2 ** + sqrt ;
: x' x .5 - pi * 4 * sin n r * ;
: y' y .5 - pi * 3 * cos n r * ;
x' .5 - 2 ** y' .5 - 2 ** + 2 t pi * 2 * sin 12 / + ** 30 * 3 mod
