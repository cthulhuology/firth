: 直線 x mx .01 - > x mx .01 + < and  ;
: 橫線 y my .01 - > y my .01 + < and ;
: 頭x t sin 3 / .5 + ;
: 頭y t cos 3 / .5 + ;
: 頭 x 頭x - 2 ** y 頭y - 2 ** + sqrt ;
: 眼x 頭x .04 - ;
: 眼x2 頭x .04 + ;
: 眼y 頭y .02 + ;
: 眼 x 眼x - 2 ** y 眼y - 2 ** + sqrt ;
: 眼2 x 眼x2 - 2 ** y 眼y - 2 ** + sqrt ;
: 鏡 x mx - 2 ** y my - 2 ** + sqrt ;
直線 橫線 + 頭 .1 < or 鏡 .6 < 鏡 .55 > and or
直線 橫線 + 眼 .02 < or 眼2 .02 < or 鏡 .6 < 鏡 .55 > and or
直線 橫線 + 眼 .02 < or 眼2 .02 < or 鏡 .6 < 鏡 .55 > and or
