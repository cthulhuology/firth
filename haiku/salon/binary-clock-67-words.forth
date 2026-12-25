: h t 3600 / 24 mod floor ;
: m t 60 / 60 mod floor ;
: s t floor 60 mod ;
: w 8 * floor 6 - negate ;
: d 2 swap ** / floor 2 mod ;
: z x w d y w ;
s z 5 = and
m z 3 = and
h z 1 = and

