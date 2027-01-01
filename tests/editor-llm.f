\ Headless regression for the combined editor and model-library image.

\ Browse a retained model definition using the editor's ordinary system buffer.
: el-source ( address bytes -- )
    dev-find dup 0<> require dup ed-browse ed-entry @ = require
    ed-system-buffer @ require ed-length @ >SOURCE @d = require ;

\ Keep model source, graph links, named data, and editor state available together.
: editor-llm-regressions ( -- )
    depth >r fdepth >r
    s" model-step" el-source s" qwen-step" el-source s" session-reply" el-source
    s" model-step" dev-find ed-graph-build ed-graph-count @ 1 > require
    s" llama-model/workspace" ed-data-find 0<> require
    s" qwen-model/capacity" ed-data-find 0<> require
    s" editor" name>xt 0<> require s" model-open" name>xt 0<> require
    s" chat" el-source s" llama3.2" el-source s" qwen38" el-source s" mistral7b" el-source
    s" tokenize" name>xt 0<> require s" serve" name>xt 0<> require
    llama-generation/line-break c@ 10 = require initialized @ 0= require
    ed-shutdown fdepth r> = require depth r> = require
    s" combined editor/LLM regressions passed" type cr ;

editor-llm-regressions bye

