: n 8 ; \ n 為 立方柱 的 數目
: q 1 n / 2 * mod 1 n / > ;
: y' y 1.75 * ;  : x' x 2 * ;
: 反 x y' + q ; : 斜 x y' - q ;
: 菱 反 斜 and ; : 豎 x' q ;
菱 斜 not 豎 and 反 not 豎 not and
