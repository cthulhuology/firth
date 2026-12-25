x 0.5 - dup * 
y 0.5 - t 0.5 * sin 0.2 * + dup *
+ sqrt
dup


x 0.5 - 
y 0.5 - t 0.5 * sin 0.2 * +
atan2 pi /
t 0.05 * +

swap
1 swap /
t +
1 * 2 mod floor

swap
8 * 2 mod floor

and
1 swap -  * 0.8 swap - 
