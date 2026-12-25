: x x .5 - ; : y y .4 - ;
: r dup * swap dup * + sqrt ;
: s x - swap y - 2dup r
  push atan2 0.2 * pop +
  40 * sin ;
     t sin 6 / t cos 7 / s
dup  t sin 2 / t cos 3 / s +
over t cos 4 / t sin 5 / s +
