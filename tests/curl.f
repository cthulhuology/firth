\ Offline libcurl file transfer, data integrity, and error-path checks.

\ Keep a URL and a short readback buffer alive through the transfer.
create test-url 1024 allot

\ Read back a downloaded payload without depending on external services.
create test-download 64 allot

\ Copy a tiny fixture through libcurl's actual write callback.
: curl-regressions ( -- )
    s" /curl-source" test-path w/o create-file throw >r
    s" native curl payload" r@ write-file throw r> close-file throw
    s" file://" test-url zplace
    s" /curl-source" test-path test-url 7 + zplace
    test-url zcount s" /curl-copy" test-path curl-download
    s" /curl-copy" test-path r/o open-file throw >r
    test-download 64 r@ read-file throw
    test-download swap s" native curl payload" compare 0= test-assert
    r> close-file throw
    ." curl regressions passed" cr ;

\ Use an unsupported protocol to check cleanup and the thrown curl error.
: curl-failure ( -- )
    s" firth-invalid://resource" s" /curl-failed" test-path curl-download ;

curl-regressions

['] curl-failure test-reject

\ Reject malformed references before either filesystem or network access.
: package-failure ( -- )
    s" owner/curl.f/../escape" pkg-parse ;

\ Validate local resolution of legacy repository names into Firth directories.
: package-regressions ( -- )
    s" ." pkg-root!
    s" owner/curl.f/curl.f" pkg-parse pkg-local
    pkg-buf zcount s" ./curl/curl.f" compare 0= test-assert
    ['] package-failure test-reject ;

package-regressions

