: ova dup * 4 * sin swap dup * 4 * sin * ;
: flash x 15 * sin dup * 0.3 * y 14 * sin + 0.15 * ;
x y ova x 0.1 + y 0.1 - ova + flash +
x y ova flash +
x y ova 0.8 * flash 1.1 * +
