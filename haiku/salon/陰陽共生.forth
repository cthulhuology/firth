: sq dup * ;
: x x .5 - ; : y y .5 - ;
: r x sq y sq + sqrt .11 - ;
: t 1.2 t * * sin ;
: lx .7 t ; : ly .5 t ;
: lr lx sq ly sq + .14 + sqrt ;
: z r / r 30 * sin .7 * * ;
: m lr / * 0 max ;
x z lx m y z ly m dup
