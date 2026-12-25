: r x 0.5 - 2 ** y 0.5 - 2 ** + ;
: sine r - 0.5 ** 1 swap - swap ;

: b x r - y r - swap ;

: a x 0.5 - 2 ** y 0.5 - 2 ** + 0.5 t * cos / ;

r a - r atan2
r a - tan sine / 
r a - b sine cos /
