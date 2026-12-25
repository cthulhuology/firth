: n 29 ;
: ox x n * floor n / ;
: oy y n * floor n / ;
: dd ox dup * oy dup * + sqrt ;
: ddd dd dup n * floor n / / / ;
x ox ddd - n * .231 - abs .9 <
y oy ddd - n * .123 - abs .9 < *


