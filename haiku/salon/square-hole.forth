: p pop dup push ;
: t' t 1 p / + 2 / sin 4 * ;
: a p cos .2 * + ; : b p sin .2 * + ;
: x' p cos x a 0.5 - * pop sin y a 0.5 - * + ;
: y' p cos y a 0.5 - * pop sin x b 0.5 - * - ;
: l t' push x' p * .5 + floor 0 =
t' push y' p * .5 + floor 0 = and
dup rot and + 2 mod pop .85 * push ;
0 4 t 3 * 1.15 mod - push l l l l l l l l l l l l
pop drop dup 1
