: n t sin 6 + ; \ 每秒 1到3 變化
: x x .5 - ; : y y .99 - ; \ 中心
: s n * pi * sin ; \ n pi 正旋
: r ( x y -- r ) \ 中心到x,y距離
  2 ** swap 24 ** + sqrt ;
x s y s r \ 模糊菱格
223443 ** \ 強化對比
