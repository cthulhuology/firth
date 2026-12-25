: z 1 y 2 * 1 - / ;
: d x z * z 2 / - ;
t cos y z * 0.5 - * t sin d 0.5 - * - t 2 * - 2 * floor t cos d 0.5 - * t sin y z * 0.5 - * +
2 * + 2 mod floor 0 =
z abs 0.3 * / y 0.5 < * 0.5
