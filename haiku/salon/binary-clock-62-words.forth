: h t 3600 / 24 mod floor ;
: m t 60 / 60 mod floor ;
: s t floor 60 mod ;
: z 0.87 x - 8 * floor 2 swap ** / floor 2 mod 0.92 y - 8 * floor ;
s z 5 = and
m z 3 = and
h z 1 = and

