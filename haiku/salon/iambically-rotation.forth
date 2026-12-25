: x x .5 - ;
: y y .5 - ;
: x1 t sin x * t cos y * + ;
: y1 t cos x negate * t sin y * + ;
: x x1 ; : y y1 ;
: ang x y atan2 ;
: dist x dup * y dup * + ;
: bump ang 5 * sin .2 * dist ;
: bump2 ang 5 * pi + sin .2 * dist ;
bump - 7 * bump > *
bump2 - 7 * bump2 > * +
bump > over + swap
bump2 > over .5 * +

bump - 50 * bump > *
bump2 - 50 * bump2 > * +
