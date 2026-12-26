\ Native easy-interface bindings and all original CURLOPT constants.
s" curl/curl.f" extend

\ Checked URL-to-file transfer with a guarded write callback.
s" curl/download.f" extend

\ Dependency staging for native Firth sources.
s" curl/pkg.f" extend

\ Build the native curl image.
s" firth-curl" rebuild

