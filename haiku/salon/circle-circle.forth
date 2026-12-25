: bar + sin + ;
: barx x bar ;
: bary y bar ;
: foo
t sin 35 barx 20 bary 20 barx
t sin 35 bary 20 barx 20 bary * atan2 60 * cos ;
1 foo 1 foo 6 foo 
