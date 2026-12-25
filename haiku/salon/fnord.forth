: env ( bps -- out ) t 1 swap dup push / mod pop * 1 swap - 2 ** ;
: note ( pitch length repeat -- out ) t 1 swap dup push / mod pop * > * ;

: v1 1.1 env ;
: v2 3.8 env ;
: v3 7.9 env ;
: p0 0.5 0.2 11 note ;
: p1 0.4 0.2 7 note ;
: p3 0.3 0.25 0.35 note ;
: p4 0.2 0.5 0.57 note ;
: p5 0.1 0.75 0.192 note ;

: vol v1 0.5 * v2 0.3 * + v3 0.2 * + ;
: pch p0 p1 + p3 + p4 + p5 + ;

x 0.5 < if pch else vol then
pch
vol 
