: show t 9 mod floor < * ;

: p1  x y + 1  >  x y - 0   <                         *      0 show   ; \ p1 \ 未塗綠
: p2  x y + 1  <  x y - 0   <                         *      1 show   ; \ p2 \ 未塗黃
: p3  x y - 0  >  x y + 1.5 >                         *      2 show   ; \ p3 \ 未塗藍
: p4  x y - 0  >  x y + 1.5 <  x y - .5 <  x y + 1 >  * * *  3 show   ; \ p4 \ 未塗紅
: p5  y .25    >  x y - 0   >  x y + 1  <             * *    4 show   ; \ p5 \ 未塗青
: p6  y .25    <  x y - 0   >  x y - .5 <             * *    5 show   ; \ p6 \ 未塗紫
: p7  x y - .5 >                                             6 show   ; \ p7 \ 未塗橘

\  R      G      B
\  0      p1     0  \ p1 塗綠
\  p2     p2     0  \ p2 塗黃
\  0      0      p3 \ p3 塗藍
\  p4     0      0  \ p4 塗紅
\  0      p5     p5 \ p5 塗青
\  p6     0      p6 \ p6 塗紫
\  p7     p7 2 / 0  \ p7 塗橘

: 七巧板
\ 綠 黃 藍 紅 青 紫 橘
     p2    p4    p6 p7     + + + \ R
  p1 p2       p5    p7 2 / + + + \ G
        p3    p5 p6        + +   \ B
;
  七巧板
