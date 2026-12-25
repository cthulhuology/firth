( Simple transformations )
: rotate ( x y angle - x' y' ) dup push sin pop cos negate z* ;
: tran ( x y dx dy - x' y' ) z+ 
;
: scale ( x y k - x' y' ) dup negate z* ;

y x atan2 x dup * -.5 -.5 tran 5 scale t rotate
