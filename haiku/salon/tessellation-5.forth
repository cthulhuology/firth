: xy x y + t cos abs + ;
: yx y x - t cos abs + ;
: x' x t sin abs + ;
: y' y t sin abs + ;

x' 0.1 > x' 0.2 < and 
x' 0.3 > x' 0.4 < and or
x' 0.5 > x' 0.6 < and or
x' 0.7 > x' 0.8 < and or
x' 0.9 > x' 1.0 < and or 
x' 1.1 > x' 1.2 < and or 
x' 1.3 > x' 1.4 < and or
x' 1.5 > x' 1.6 < and or 
x' 1.7 > x' 1.8 < and or t cos abs * 

y' 0.1 > y' 0.2 < and 
y' 0.3 > y' 0.4 < and or
y' 0.5 > y' 0.6 < and or
y' 0.7 > y' 0.8 < and or
y' 0.9 > y' 1.0 < and or
y' 1.1 > y' 1.2 < and or 
y' 1.3 > y' 1.4 < and or 
y' 1.5 > y' 1.6 < and or
y' 1.7 > y' 1.8 < and or t cos abs * 

xy 0.2 > xy 0.4 < and 
xy 0.6 > xy 0.8 < and or
xy 1.0 > xy 1.2 < and or
xy 1.4 > xy 1.6 < and or
xy 1.8 > xy 2.0 < and or 
xy 2.2 > xy 2.4 < and or
xy 2.6 > xy 2.8 < and or 
t sin abs *

yx -1.2 > yx -1.0 < and
yx -0.8 > yx -0.6 < and or 
yx -0.4 > yx -0.2 < and or
yx  0.0 > yx  0.2 < and or
yx  0.4 > yx  0.6 < and or
yx  0.8 > yx  1.0 < and or
yx  1.2 > yx  1.4 < and or
yx  1.6 > yx  1.8 < and or
-
t sin abs *
1
z*
