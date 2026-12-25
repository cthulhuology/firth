: v t 20 * sin .005 * + ;
: d .4 v ; : r d 2 / ; : bound r max 1 r - min ;
: x x mx bound - ; : y y my bound - ;
x 2 ** y 2 ** + sqrt r <
1 x abs y abs * - 999 **
