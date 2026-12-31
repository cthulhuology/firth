\ Carry a volatile allocation and its data-entry flag through native source rebuilding.
create data-image-volatile 1024 allot data-volatile

\ Keep ordinary data distinct from the volatile allocation in saved and rebuilt images.
77 value data-image-ordinary

