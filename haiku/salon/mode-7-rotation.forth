: z 1 y 2 * 1 - / ;
: xd x z * z 2 / - ;
: yd  y z * ;
: x' t cos xd 0.5 - * t sin yd 0.5 - * + ;
: y' t cos yd 0.5 - * t sin xd 0.5 - * - ;
y' t 2 * - 2 * floor x'
2 * + 2 mod floor 0 =
z abs 0.3 * / y 0.5 < * 0.5
