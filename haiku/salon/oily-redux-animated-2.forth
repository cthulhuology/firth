: bar * sin + ;
: barx x bar ;
: bary y bar ;
: foo
0 11 barx 17 bary 19 barx
0 3 bary 5 barx 7 bary * +
7 * sin ;
t 0.33 * foo t 0.67 * foo t foo
