: n 7 ; : r .4 ;
: x x .5 - ; : y y .5 - ; \ 改以 中心 為 座標原點
: a x y atan2 ;              \ 中心到 x,y 的角度
: d x dup * y dup * + sqrt ; \ 中心到 x,y 的距離
: b t * a n * - sin r * d ;
: q 2 b ; : p 23 b ;
  q - 10 * q > * 
  p - 10 * p > * +  
           q > over + swap
           p > over .5 * +
  q - 99 * q > *
  p - 99 * p > * +
