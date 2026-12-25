: t t 0.1 / ;
: x x .5 - ; : y y .5 - ;
: r x 2 ** y 2 ** + sqrt ;
: a y x atan2 ;
: 反 1 swap - ;
: 暈 sqrt 反 ;
: 板 .2 < 反 ;
: 線 abs .1 < ;
: 圈 push b * t + sin r .35 - pop 100 / / - ;
1 6 圈 線 
3 3 圈 暈 
4 7 圈 板 4 9 圈 暈 + 
r .25 - .1 ** r .5 < * 
