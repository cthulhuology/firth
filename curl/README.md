# libcurl for Firth

From the Firth repository root, run `make firth-curl`. The image is built from
`firth-host`; it needs no graphics or GPU library. Transfers load `libcurl.so.4`
lazily. The original easy-interface functions and all original `CURLOPT_*`
constants are available. Integer options and pointers occupy one 64-bit cell.

```sh
./firth-curl 's" https://example.com/" s" /tmp/example.html" curl-download bye'
```

`curl-download ( url-a url-n path-a path-n -- )` follows redirects, checks HTTP
errors, writes through a guarded native C callback, and closes its file and easy
handle on success or failure. A failure throws a diagnostic; an uncaught throw
prints it and exits with status 1. `pkg-fetch ( zurl zpath -- )` is the equivalent
interface for NUL-terminated strings. The raw easy functions remain available
for custom protocols, callbacks, uploads, and option combinations.

`curl/pkg.f` ports the package resolver to **staging**, following Firth's native
`extend`/`rebuild` model. In a build recipe:

```forth

\ Stage an additional native module, once per recipe process.
need owner/gguf/ggml-types.f

\ Compile the complete package and write a new image.
s" /tmp/curl-with-types" rebuild

```

`need` searches `$HOME/forth/firth/<repo>/<path>` first, dropping a trailing `.f`
from the local repository directory name. `pkg-root! ( a n -- )` overrides this
root. It then checks `$HOME/.forth-pkg/firth/<owner>/<repo>/<path>` and fetches a
cache miss from the original GitHub `master` raw-source URL. References reject
empty components, `.` and `..`, and punctuation outside letters, digits, `_`,
`-`, `.`, and path separators. Cache parents are created without a shell.
Failed downloads are removed from the cache.

Dependencies must contain native Firth source. Use `need` in build recipes;
staged words become visible in the rebuilt image. It does not supply
SwiftForth's nested include interpreter. The old SwiftForth option generator and
experimental GitHub debugging script are replaced by the checked-in constants
and the resolver above; builds do not download dependencies automatically.

The image oracle tests transfers with `file://` fixtures, callback byte counts,
error cleanup, and local reference validation. It performs no network requests.
