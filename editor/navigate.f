\ Definition, physical-line, and exact-token reference navigation.

\ Heap vector of matching byte offsets in the current document.
variable ed-reference-offsets

\ Allocated offset-vector capacity in cells.
variable ed-reference-capacity

\ Number of exact source-token matches.
variable ed-reference-count

\ Zero-based selected occurrence.
variable ed-reference-index

\ Document identity that owns the offset vector.
variable ed-reference-document

\ Undoable revision that owns the offset vector.
variable ed-reference-revision

\ True when n and N traverse indexed references instead of substring search.
variable ed-reference-active

\ Exact indexed token, stored independently of parser and source storage.
create ed-reference-name 256 allot

\ Append bounded text to the current status without depending on output hooks.
: ed-status+ ( a n -- )
    {: a n | used :} ed-status c@ to used n 255 used - min to n
    a ed-status 1+ used + n move used n + ed-status c! ;

\ Refuse source replacement while the document has unsaved edits.
: ed-nav-clean ( -- )
    ed-dirty? s" unsaved edits; :w first, or force with :e! / :q!" ?err ;

\ Jump to a one-based physical line, validating before changing the cursor.
: ed-goto-line ( line -- )
    {: line | p number :}
    line 1 < s" line number must be positive" ?err 0 to p 1 to number
    begin number line < while
        p ed-eol dup ed-length @ >= s" line is outside the document" ?err
        1+ to p number 1+ to number
    repeat
    p ed-cursor ! p ed-top ! 0 ed-mode ! 0 ed-focus !
    s" Line " ed-message line unsigned-text ed-status+ ;

\ Validate a dictionary name's retained-source extent before resolving its line.
: ed-entry-source ( entry -- )
    {: entry | offset length :}
    entry 16 + @ to offset entry 8 + @ to length
    offset 0< length 0> 0= or offset >SOURCE @d >= or
    length >SOURCE @d offset - > or s" definition has no retained source" ?err
    offset source-origin + source-location ;

\ Find the same definition line in the current document without replacing edits.
: ed-current-definition ( entry -- position|-1 )
    {: entry | a n p finish found :}
    entry ed-entry-source dev-line-start to a a dev-line-end a - to n
    0 to p -1 to found
    begin p ed-length @ < while
        p ed-eol to finish
        finish p - n = if ed-buffer p + n a n compare 0= if p to found then then
        finish 1+ to p
    repeat found ;

\ Include contiguous preceding documentation in the current editable buffer.
: ed-current-documentation ( position -- start )
    {: position | previous p finish :}
    begin position 0> while
        position 1- ed-bol to previous previous to p previous ed-eol to finish
        begin p finish < if ed-buffer p + c@ 32 <= else 0 then while p 1+ to p repeat
        p finish < if ed-buffer p + c@ 92 = else 0 then if previous to position else position exit then
    repeat position ;

\ Prefer the current editable definition, protecting dirty documents on replacement.
: ed-locate ( entry -- )
    {: entry | position :}
    entry ed-current-definition to position
    position 0< if
        ed-nav-clean entry ed-entry-source dev-line-start source-origin - to position
        entry ed-browse
    else position ed-current-documentation ed-top ! then
    entry ed-call-map position ed-cursor ! 0 ed-focus ! 0 ed-mode !
    0 ed-reference-active ! s" Definition: " ed-message
    entry 16 + @ source-origin + entry 8 + @ ed-status+ ;

\ Grow the reference vector without limiting the number of source occurrences.
: ed-reference-reserve ( -- )
    {: | capacity fresh :}
    ed-reference-count @ ed-reference-capacity @ < if exit then
    ed-reference-capacity @ 2* 128 max to capacity capacity cells allocate throw to fresh
    ed-reference-offsets @ if
        ed-reference-offsets @ fresh ed-reference-count @ cells move
        ed-reference-offsets @ free throw
    then fresh ed-reference-offsets ! capacity ed-reference-capacity ! ;

\ Skip a bounded source comment or string through its closing delimiter.
: ed-reference-skip ( p delimiter -- p' )
    {: p delimiter :}
    begin p ed-length @ < while
        ed-buffer p + c@ delimiter = if p 1+ exit then p 1+ to p
    repeat p ;

\ Recognize source string openers supported by the native packages.
: ed-reference-string? ( p n -- flag )
    {: p n | c :} n 2 <> if 0 exit then
    ed-buffer p + 1+ c@ 34 <> if 0 exit then
    ed-buffer p + c@ to c c 115 = c 122 = or c 46 = or c 99 = or ;

\ Test whether cached offsets still refer to the current document bytes.
: ed-reference-valid? ( -- flag )
    ed-reference-active @ ed-reference-document @ ed-document-id @ = and
    ed-reference-revision @ ed-revision @ = and ed-reference-count @ 0> and ;

\ Describe the selected occurrence without adding transcript noise.
: ed-reference-status ( -- )
    s" Reference " ed-message ed-reference-index @ 1+ unsigned-text ed-status+
    s" /" ed-status+ ed-reference-count @ unsigned-text ed-status+
    s" : " ed-status+ ed-reference-name ed-counted ed-status+ ;

\ Position the source cursor on the selected exact token.
: ed-reference-jump ( -- )
    ed-reference-valid? 0= s" source changed; run where again" ?err
    ed-reference-offsets @ ed-reference-index @ cells + @ dup ed-cursor ! ed-bol ed-top !
    0 ed-mode ! 0 ed-focus ! ed-reference-status ;

\ Index exact tokens while excluding comments and quoted string contents.
: ed-reference-scan ( a n -- )
    {: a n | p start length :}
    n 0= n 255 > or s" reference name must contain 1 to 255 bytes" ?err
    n ed-reference-name c! a ed-reference-name 1+ n move
    0 ed-reference-count ! 0 ed-reference-index ! 0 ed-reference-active ! 0 to p
    begin p ed-length @ < while
        ed-buffer p + c@ 32 <= if p 1+ to p else
            p to start
            begin p ed-length @ < if ed-buffer p + c@ 32 > else 0 then while p 1+ to p repeat
            p start - to length
            ed-buffer start + length s" \" compare 0= if p 10 ed-reference-skip to p else
                ed-buffer start + length s" (" compare 0= if p 41 ed-reference-skip to p else
                    start length ed-reference-string? if p 34 ed-reference-skip to p else
                        ed-buffer start + length ed-reference-name ed-counted compare 0= if
                            ed-reference-reserve
                            start ed-reference-offsets @ ed-reference-count @ cells + !
                            1 ed-reference-count +!
                        then
                    then
                then
            then
        then
    repeat
    ed-document-id @ ed-reference-document ! ed-revision @ ed-reference-revision !
    ed-reference-count @ if 1 ed-reference-active ! ed-reference-jump else s" no source references" ed-message then ;

\ Search the complete retained system source for one dictionary word.
: ed-where ( entry -- )
    {: entry :} ed-nav-clean ed-system-source entry ed-call-map
    entry 16 + @ source-origin + entry 8 + @ ed-reference-scan ;

\ Traverse references in either direction, wrapping at both ends.
: ed-reference-step ( direction -- )
    ed-reference-valid? 0= s" source changed or no references; run where first" ?err
    ed-reference-index @ + ed-reference-count @ + ed-reference-count @ mod ed-reference-index !
    ed-reference-jump ;

\ Select either an exact reference or the existing substring search.
: ed-search-next ( direction -- )
    ed-reference-active @ if ed-reference-step else ed-find drop then ;

\ Extend the cursor highlight across the selected exact token when still valid.
: ed-reference-width ( -- columns )
    ed-reference-valid? if
        ed-reference-offsets @ ed-reference-index @ cells + @ ed-cursor @ = if ed-reference-name c@ exit then
    then 1 ;

