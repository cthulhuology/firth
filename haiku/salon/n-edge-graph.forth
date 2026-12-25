\ n-edge-graph
: edge-graph ( X Y R N -- red_circle n_green_edge )
  rot y swap - >r      ( X R N                                  | y-Y       )
  rot x swap - >r swap ( N R                                    | y-Y x-X   ) 
  pi 2 / dup  >r      ( N R α                                  | y-Y x-X α )
  sin *                ( N R*sin[α]                             | y-Y x-X α )
  r> rot               ( R*sin[α]  α N                          | y-Y x-X   )
  pi swap /            ( R*sin[α]  α h                          | y-Y x-X   )
  dup dup +            ( R*sin[α]  α h a                        | y-Y x-X   )
  r> r@                ( R*sin[α]  α h a x-X y-Y                | y-Y       )
  over >r              ( R*sin[α]  α h a x-X y-Y                | y-Y x-X   )
  atan2                ( R*sin[α]  α h a θ                      | y-Y x-X   )
  swap mod             ( R*sin[α]  α h mod(θ,a)                 | y-Y x-X   )
  swap -               ( R*sin[α]  α mod(θ,a)-h                 | y-Y x-X   )
  abs                  ( R*sin[α]  α β                          | y-Y x-X   )
  over cos over sin *  ( R*sin[α]  α β cos[α]*sin[β]            | y-Y x-X   )
  -rot                 ( R*sin[α]  cos[α]*sin[β] α β            | y-Y x-X   )
  cos swap sin * +     ( R*sin[α]  cos[α]*sin[β]+cos[β]*sin[α]  | y-Y x-X   )
  /                    ( R*sin[α]/{cos[α]*sin[β]+cos[β]*sin[α]} | y-Y x-X   )
  r> 2 ** r> 2 ** + sqrt dup .23 < -rot - abs 1 swap - 199 ** ;
: n t 10 mod floor 4 + ;
.3 .35 .25 n edge-graph
.5 .65 .25 n edge-graph
.7 .35 .25 n edge-graph
z+ z+
