: mask ( -- n ) x 0.5 - cos 12 pow y >
                x 0.5 - cos 2 pow 1 y - > and ;
mask
mask mask y 0.3 > y 0.8 < and * -0.6 * +
mask y 0.8 > and
