: smoothstep ( e0 e1 x )
  -rot over - -rot - swap
  / 0 max 1 min
  dup dup * swap
  -2 * 3 + * ;

0.2 0.8 x 4 * t + 1 mod smoothstep

0.1 1 y 8 * t + 1 mod smoothstep

0.5 1 x y * t - 1 mod smoothstep
