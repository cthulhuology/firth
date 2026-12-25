: x x .1 - ; : y y .1 - ;
: r dup * swap dup * + sqrt ;
: s x - swap y - 2dup r
  push atan2 0.2 * pop +
  40 * sin ;
     t sin 1 + 6 / t cos 1 + 7 / s
dup  t sin 1 + 2 / t cos 1 + 3 / s +
over t cos 1 + 4 / t sin 1 + 5 / s +
