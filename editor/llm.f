\ Process lifecycle for the optional editor image containing native model libraries.

\ Close the editor and terminate ROCr worker threads when leaving the combined image.
: bye ( -- )
    ed-fork-child @ if 0 ed-fork-exit then
    ed-shutdown 0 sys_exit_group, ;

