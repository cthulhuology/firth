
: sq dup * ;
: norm * sin 1 + 2 / ;
: tt t 10 mod ;
: xc tt 10 / ;
: в 0 drop ;
: вечерним x xc 0.25 + 0.75 > 1 * xc - abs 0.25 + ;
: вьюнком - sq ;
: я y 0.5 - sq ;
: плен + ;
: захвачен… sqrt t 60 mod sin * ;
: недвижно dup tt 10 * norm ;
: стою over 70 t 50 mod + norm ;
: забытьи. rot 80 norm ;

вечерним вьюнком
я в плен захвачен… недвижно 
стою в забытьи.
