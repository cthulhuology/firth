: cs 0.5 - dup * ;
: r t sin abs 50 / 0.14 + ;
x r - cs y cs + 0.02 <
x r + cs y cs + 0.02 < or not
1 swap 0.9 min dup 0.7 min
