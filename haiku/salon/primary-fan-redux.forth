: square dup * ;
: spot y - square swap x - square + >
          x y atan2 20 * sin abs * ;
0.2 0.1 t sin spot
0.1 0.6 t cos spot
0.15 0.4 0.7 spot
