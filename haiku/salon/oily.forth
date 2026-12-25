: bar * sin + ;
: barx x bar ;
: bary y bar ;
: foo
0 11 barx 17 bary 19 barx
0 3 bary 5 barx 7 bary * +
7 * sin ;
0 foo 1 foo 2 foo
