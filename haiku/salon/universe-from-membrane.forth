( How to add rotation to any haiku: )
: ^2 dup * ;
: r ( x y - r ) ^2 swap ^2 + sqrt ;
: fade x t 1.1 * cos - y t 1.3 * sin - r 1.1 + t 5 / sin 1 + 2 / 100 * pow ;
: x' t cos x .5 - * t sin y .5 - * - ;
: y' t sin x .5 - * t cos y .5 - * + ;
: x x' .5 + fade * ; : y y' .5 + fade * ;

: square dup * ;
: 2dup over over ;
: len square swap square + sqrt ;
: r ( x y - x' y' ) t sin t cos negate z* ;
: spiral x - swap y - 
          r 2dup len push atan2 pop + 10 * tan ;
0.2 0.2 spiral
0.7 0.3 spiral
0.4 0.6 spiral * *
dup x *
0.5 x - 0.3 y - + 0.95 * 
