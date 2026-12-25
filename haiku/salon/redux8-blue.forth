\ tangram_08 七巧板 20161118 陳爽
\ 任意點 x,y 之座標 原點置中 值域放大
: x x 2 * .5 - ; \ -1 < x < 1
: y y 2 * .5 - ; \ -1 < y < 1
\ 指定點 X,Y 至任意點 x,y 之距離 r
: r ( X Y -- r )
  y .5 - swap - dup *
  x .5 - rot  - dup *  +  sqrt ;
\ 兩倍圓周率
: 2pi pi pi + ;
\ 負片影像: 0 變 1, 1 變 0
: 反 1 swap - ;
\ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \
\ 原點 X,Y 轉軸 A 角度 ( 0 右 .25 上 .5 左 .75 下 )
: 座標轉換 ( X Y A -- x" y" )
  >r 2dup r .02 > -rot        ( 洞 X Y )
  x  .5 - rot -               ( 洞 Y x' )
  y -.5 + rot -               ( 洞 x' y' )
  over 2 ** over 2 ** + sqrt
  1.04 * -rot                 ( 洞 r x' y' )
  swap atan2 2pi / r> - 1 mod ( 洞 r a )
  2pi *                       ( 洞 r a' )
  2dup cos * -rot             ( 洞 x" r a' )
  sin *                       ( 洞 x" y" )
;
: 綠 ( R G B X Y A -- R G' B )
  座標轉換                        ( R G B 洞 x" y" )
  2dup + -.25 > -rot             ( R G B 洞 x"+y">-.25 x" y" )
  dup >r - .25 <                 ( R G B 洞 x"+y">-.25 x"-y"<.25 )
  r> .25 <                       ( R G B 洞 x"+y"<-.25 x"-y"<.25 y"<.25 )
  * * * rot + swap               ( R G' B )       
;
: 黃 ( R G B X Y A -- R' G' B )
  座標轉換                        ( R G B 洞 x" y" )
  2dup - .25 < -rot              ( R G B 洞 x"-y"<.25 x" y" )
  over >r + .25 < r>             ( R G B 洞 x"-y"<.25 x"+y"<.25 x" )
  -.25 >                         ( R G B 洞 x"-y"<.25 x"+y"<.25 x">-.25 )
  * * * >r rot r@ + rot r> + rot ( R' G' B )
;
: 藍 ( R G B X Y A -- R G B' )
  座標轉換                        ( R G B 洞 x" y" )
  2dup - -.125 > -rot            ( R G B 洞 x"-y">-.125 x" y" )
  over >r + -.125 > r>           ( R G B 洞 x"-y">0 y"<.25 x" )
  .125 <                         ( R G B 洞 x"-y">0 y"<.25 x">-.25 )
  * * * +                        ( R G B' )
;
: 紅 ( R G B X Y A -- R' G B )
  座標轉換                        ( R G B 洞 x" y" )
  2dup - -rot +                  ( R G B 洞 x"-y" x"+y" )
  dup -.25 > swap                ( R G B 洞 x"-y" x"+y">-.25 x"+y" )
  .25 < rot                      ( R G B 洞 x"+y">-.25 x"+y"<.25 x"-y" )
  dup .25 < swap                 ( R G B 洞 x"+y">-.25 x"+y"<.25 x"-y"<.25 x"-y" )
  -.25 >                         ( R G B 洞 x"+y">-.25 x"+y"<.25 x"-y"<.25 x"-y">-.25 )
  * * * * >r rot r> + -rot       ( R' G B )
;
: 青 ( R G B X Y A -- R G' B' )
  座標轉換                        ( R G B 洞 x" y" )
  2dup + .125 < -rot             ( R G B 洞 x"+y"<.125 x" y" )
  dup >r - -.125 >               ( R G B 洞 x"+y">-.25 x"-y">-.125 )
  r> -.125 >                     ( R G B 洞 x"+y"<-.25 x"-y"<-.125 y">-.125 )
  * * * >r swap r@ + swap r> +   ( R G' B' )
;
: 紫 ( R G B X Y A -- R' G B' )
  座標轉換                        ( R G B 洞 x" y" )
  swap over -                    ( R G B 洞 y" x"-y" )
  dup -.25 > swap                ( R G B 洞 x"-y">-.25 x"-y" )
  .25 < rot                      ( R G B 洞 x"-y">-.25 x"-y"<.25 y" )
  dup .125 < swap                ( R G B 洞 x"-y">-.25 x"-y"<.25 y" y"<.125 y" )
  -.125 >                        ( R G B 洞 x"-y">-.25 x"-y"<.25 y" y"<.125 y">-.125 )
  * * * *  >r rot r@ + -rot r> + ( R' G B' )
;
: 桔 ( R G B X Y A -- R' G' B )
  座標轉換                        ( R G B 洞 x" y" )
  2dup - 0 > rot                 ( R G B 洞 x"-y">0 x" y" )
  .25 < rot                      ( R G B 洞 x"-y">0 y"<.25 x" )
  -.25 >                         ( R G B 洞 x"-y">0 y"<.25 x">-.25 )
  * * * >r rot r@ + rot r> 2 / + rot ( R' G' B )
;
\ ( A 七彩板組圖範例
0 0 0 \ 全黑
  ( A1. 拼成方形
   .0000  .2500 0 綠
  -.2500  .0000 0 黃 
   .3750  .2500 0 藍
   .2500  .0000 0 紅
   .0000 -.1250 0 青
  -.1250 -.3750 0 紫
   .2500 -.2500 0 桔 
\ )
  ( A2. 方形散開
  -.2500  .5000 0 綠
  -.5000 -.0000 0 黃
   .6250  .5000 0 藍
   .3125  .1875 0 紅
   .0000 -.1250 0 青
  -.1250 -.6250 0 紫
   .5000 -.2500 0 桔
\ )
\ ( A3. 貓
   .1200 -.7100  .1250 綠 \ 腿
   .0420 -.2000  .0000 黃 \ 身
  -.2000 -.0759  .6250 桔 \ 胸
  -.3250  .3855  .0000 紅 \ 頭
  -.2000  .6310  .0000 藍 \ 右耳
  -.4500  .6310  .7500 青 \ 左耳
   .6050 -.6720  .5420 紫 \ 尾
 \ ) 
\ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ \ )
.7  +
