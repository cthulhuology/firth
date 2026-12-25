
\ (左右移動 週期 2 秒
: x x t 2 / sin 2 + 8 / - ; \ )

\ (改 x y 值域 0 到 2
: x x 2 * ; : y y 2 * ; \ )
\ (上下升降 週期 4 秒
: y y t 4 / sin 1 + 2 / - ; \ )
\ (國旗飄動
: y x 3 / t 6 / pi 8 /
mod - pi * 10 *
cos 40 / \ 水平波動 dy
y + 1.1 * ; \ )
\ ( I5 改值域 x 0 到 4, y -3 到 1
: x x 1 * ; : y y 2 * 1 - ; \ )
y 0.025 > y 0.33 < y 0.66 > y 0.975 < and or and x > 0.01 x < 0.99 and and
y 0.66 > y 0.975 < and x > 0.01 x < 0.99 and and
y 0.33 > y 0.975 < and x > 0.01 x < 0.99 and and
