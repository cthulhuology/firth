\ Load Mesa's libdrm before ROCr. The handles stay process-local.

: preload-host-drm ( -- )
    s" libdrm.so.2" >path 258 dlopen
    dup 0= s" libdrm.so.2 missing" ?err drop
    s" libdrm_amdgpu.so.1" >path 258 dlopen
    dup 0= s" libdrm_amdgpu.so.1 missing" ?err drop ;

