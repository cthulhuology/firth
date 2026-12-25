: oneor 2dup over < * -rot swap over < * ;
: other 1000 * dup floor - ;
: force 10 / ;
: tube + 12 * t + sin 1 + 2 / ;
random force dup x tube
swap other force y tube
oneor 2dup + 1 swap -
