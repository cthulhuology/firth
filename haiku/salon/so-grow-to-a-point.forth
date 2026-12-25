: 2dup over over ;
: dist dup * swap dup * + sqrt ;
: spiral-dist y 0.7 - x 0.3 - 2dup atan2 swap dist + cos ;
spiral-dist
spiral-dist x *
spiral-dist x * 0.2 * 1 x - y * 0.4 * +
