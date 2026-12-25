: foo pi swap  x y + 1 - * 3 * pow t 0.2 * + 5 mod 0.2 * ;
: glass push push push
x pop * sin foo
y pop * sin foo *
x y * pop * sin foo * ;
7 33 19 glass dup
17 33 7 glass + dup
33 7 21 glass + swap
