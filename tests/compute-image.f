\ Native host regressions; compile into the private oracle image.

\ Keep byte literals intact across native source rebuilds.
create ci-bytes 10 c, 20 c, align

\ Keep rounded floating literals intact across native source rebuilds.
create ci-floats 1.25e sf, -2.5e sf,

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-0

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-1

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-2

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-3

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-4

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-5

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-6

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-7

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-8

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-9

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-10

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-11

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-12

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-13

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-14

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-15

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-16

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-17

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-18

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-19

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-20

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-21

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-22

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-23

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-24

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-25

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-26

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-27

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-28

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-29

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-30

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-31

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-32

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-33

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-34

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-35

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-36

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-37

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-38

\ Exercise deferred policy slots beyond the former 32-entry ceiling.
defer ci-policy-39

\ Increment the integer supplied through a selected policy.
: ci-increment 1+ ;

\ Leave an integer unchanged through an ordinary callable word.
: ci-identity ;

\ Bind deferred words inside counted loops without leaking compiler references.
: ci-bind-loop
    2 0 do i if ['] ci-increment else ['] ci-identity then is ci-policy-39
        20 ci-policy-39 20 i + = require loop ;

\ Change the floating stack before unwinding to the saved exception frame.
: ci-float-throw fdrop 99e -99 throw ;

\ Check that one process-local allocation is covered by a snapshot reset range.
: ci-volatile? ( address bytes -- flag )
    {: a n | node first last :} VOLATILE-DATA @d to node
    begin node while node >dfa dup cell+ @ 'DATA @d + to first
        dup 2 cells + @ first + to last @ to node
        a first >= a n + last <= and if true exit then
    repeat false ;

\ Exercise lookup, literals, float exceptions, deferred bindings and kernel emission.
: compute-regressions
    depth >r fdepth >r
    ci-bytes c@ 10 = require ci-bytes 1+ c@ 20 = require
    ci-floats sf@ 1.25e f= require ci-floats 4 + sf@ -2.5e f= require
    depth >r s" tensor-code" name>xt 0<> require depth r> = require
    depth >r s" ci-no-such-word" name>xt 0= require depth r> = require
    initialized cell ci-volatile? require buffers buffer-limit /buffer * ci-volatile? require
    ci-bind-loop 1.25e ['] ci-float-throw catch -99 = require 1.25e f= require
    0 quant-iq-value -127 = require 15 quant-iq-value 113 = require
    26 0 do i tensor-code dup 0> require drop u32-field@ $464c457f = require loop
    kernel-prepare-close
    ci-bytes count nip 10 = require
    fdepth r> = require depth r> = require
    s" compute host regressions passed" type cr ;

