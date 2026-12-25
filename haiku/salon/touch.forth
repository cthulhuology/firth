

: x' x cos 0.35 - t tan 0.35 * * ;
: y' y sin 0.45 - t tan 0.25 * + ;
: dist x' x' * y' y' * + sqrt ;
: ata x' y' atan2 ;
: a dup rot swap / -rot * + 6 mod ; \ * 圓的距離變化
: b dup ata 30 dist / rot a + ; \ * 圓的收回：5/5 +(ata+(150/dist)/5)%5 

1 0.05 5 b 10 b 20 b + + 0.35 * dist * * -
1 0.5 6 b 8 b 15 b + + 5 / dist * *  -
1 0.035 4 b 9 b 15 b + + 3 / dist * * - 
