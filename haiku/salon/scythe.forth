: parts ( -- blade handle )
  x 2 * cos 0.3 * 0.7 + y >
  x cos 3 pow 0.3 * 0.5 + y < and
  x 0.05 > and
  y 10 * sin x + *
  x 0.05 < x 30 * cos *
;
parts + 0.8 *
parts 0.5 * + 0.8 *
parts drop 0.8 *
