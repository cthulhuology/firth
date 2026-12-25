: dist x 0.5 - dup * y 0.5 - dup * + sqrt t 0.5 * sin 16 * * ;
: x' t dist + cos x 0.5 - * t dist + sin y 0.5 - * + ;
: y' t dist + cos y 0.5 - * t dist + sin x 0.5 - * - ;

x' 12 * 3 mod floor 1 <>
y' 12 * 3 mod floor 1 <> and 0 over
