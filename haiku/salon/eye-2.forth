: ebr 0.3 ;
: ebbr 0.15 ;
: ct 0.5 ;
: es 0.08 ;
: mr es ebr + ;


: xs ct mx - ;
: ys ct my - ;
: xys xs 2 ** ys 2 ** + sqrt ;
: lxs xys mr > if mr xs * xys /  else xs then ;
: lys xys mr > if mr ys * xys /  else ys then ;
: lxys lxs 2 ** lys 2 ** + sqrt ;
: lx xys mr > if ct lxs - else mx  then ;
: ly xys mr > if ct lys - else my  then ;

: el ebbr es + ;
: p mr 2 ** lxys 2 ** - sqrt ;
: cpi p el * mr / ;
: cp  cpi 0 < if 0 else cpi then ;
: px ct lxs el * mr / - ; 
: py ct lys el * mr / - ;
: bv  x ct - 2 ** y ct - 2 ** + sqrt ; 
: xyv ct x - 2 ** ct y - 2 ** + sqrt ;
: ibp  ebr 2 ** bv 2 ** - sqrt ;
: bp xyv ebr > if 0 else  ibp  then ;



: bb ebbr y py - 2 ** x px - 2 **  + sqrt - ;


: lbb bb 0 < if 0 else bb then ; 

: bbh lbb cp + 0 + ;

: lbbh lbb 0 > if bbh else 0 then  ;

: lbba bbh bp >= if lbbh else 0 then ;

: ir lbba bp + ;
: pr ir 0 >= if 0.5 else 0 then ;
: rd pr ir + ;
lbba 0.5 * bp 2 * +
