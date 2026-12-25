: bar * 0.5 * sin + ;
: barx x bar * 2 ;
: bary y bar * 2 ;
: foo
5 * t sin 50 barx 0 bary 
5 * t sin 7 bary 11 barx 13 bary * atan2 1 * cos ;
1 foo 2 foo 10 foo
