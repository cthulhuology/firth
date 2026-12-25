: n t sin 2 + ; \ 每秒 1到3 變化
: x x .5 - ; : y y .5 - ; \ 中心
: s n * pi * sin ; \ n pi 正旋
: r ( x y -- r ) \ 中心到x,y距離
  2 ** swap 2 ** + sqrt ;
x s y s r \ 模糊菱格
9999 ** \ 強化對比
