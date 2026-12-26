\ Reusable float32 complex arithmetic. Load rdna_asm.f and rdna_math.f first.
\ Each complex value is a (real, imaginary) VGPR pair; all arguments are plain
\ VGPR indices, not source encodings. No model stack, language or ABI is assumed.
\ Output/scratch registers must be distinct from each other and every input.
\ Inputs may alias each other, supporting squaring and shared components.
package rdna-complex
public

\ (ar+i*ai)+(br+i*bi). Preserve all inputs and emit real before imaginary.
: rdna-cadd, ( dst-real dst-imag ar ai br bi -- )
   {: real imag ar ai br bi :}
   real ar br rdna-fadd, imag ai bi rdna-fadd, ;

\ (ar+i*ai)*(br+i*bi) = (ar*br-ai*bi)+i*(ar*bi+ai*br).
\ One scratch VGPR is reused after each component's second product is consumed.
\ Separate MUL/ADD/SUB instructions give explicit float32 intermediate rounding;
\ this helper does not silently contract the products into FMAs.
\ No scaled overflow/underflow correction or special complex infinity repair is
\ attempted: individual components follow the underlying float32 instructions.
: rdna-cmul, ( dst-real dst-imag ar ai br bi work -- )
   {: real imag ar ai br bi work :}
   real ar br rdna-fmul, work ai bi rdna-fmul,
   real real work rdna-fsub,
   imag ar bi rdna-fmul, work ai br rdna-fmul,
   imag imag work rdna-fadd, ;
end-package
