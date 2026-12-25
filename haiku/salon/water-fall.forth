\ water fall
: flip 1 swap - ;
: fall
  t .3 * + x .3 + mod flip ;
y      .3 * \ red
y flip .6 * \ green
y fall .9 * \ blue
