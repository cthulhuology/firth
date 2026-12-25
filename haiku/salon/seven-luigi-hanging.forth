: l y .1 - 2 * t 5 * sin x t sin * * abs 2 / -
  48 * floor = * 2 x 2.3 * t sin + .605 mod
  .37 - 48 * floor ** floor / 2 mod + ;
: lp
0 28672 15 l 28672 14 l 24576 13 l 1408 12 l
3536 11 l 15248 10 l 480 9 l 4064 8 l
3 5 l 2311 4 l 2 3 l 1 >= ;
: lw
0 992 14 l 8176 13 l 1088 7 l 2176 6 l 3968 5 l
5872 4 l 8176 3 l 8160 2 l 1008 1 l 112 0 l 1 >= ;
: lg
0 29296 12 l 29224 11 l 17512 10 l 15896 9 l
4096 8 l 3004 7 l 18302 6 l 16508 5 l
24576 4 l 24584 3 l 24604 2 l 14 1 l 2 0 l 1 >= ;

( www.thesands.ru/forth-demotool )

lp lw dup >r over + swap 1.5 / lg 1.5 / + r@ -
2dup + 0 = 7 / r> -
