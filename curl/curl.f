\ Native libcurl easy-interface bindings. No transfer occurs while building.

\ Select the shared library for the following bindings.
library curl curl.dll libcurl.so.4

\ Call libcurl's curl_global_init entry point.
function: curl_global_init ( i -- i )

\ Call libcurl's curl_easy_init entry point.
function: curl_easy_init ( -- a )

\ Call libcurl's curl_easy_setopt entry point.
function: curl_easy_setopt ( h i *a -- i )

\ Call libcurl's curl_easy_perform entry point.
function: curl_easy_perform ( h -- i )

\ Call libcurl's curl_easy_getinfo entry point.
function: curl_easy_getinfo ( h i ? -- i )

\ Call libcurl's curl_easy_reset entry point.
function: curl_easy_reset ( h -- )

\ Call libcurl's curl_easy_cleanup entry point.
function: curl_easy_cleanup ( h -- )

\ Call libcurl's curl_easy_escape entry point.
function: curl_easy_escape ( h s n -- a )

\ Call libcurl's curl_easy_unescape entry point.
function: curl_easy_unescape ( h s n *i -- a )

\ Call libcurl's curl_easy_duphandle entry point.
function: curl_easy_duphandle ( h1 -- a )

\ Call libcurl's curl_easy_pause entry point.
function: curl_easy_pause ( h i -- i )

\ Call libcurl's curl_easy_upkeep entry point.
function: curl_easy_upkeep ( h -- i )

\ Call libcurl's curl_easy_recv entry point.
function: curl_easy_recv ( h a n *n -- i )

\ Call libcurl's curl_easy_send entry point.
function: curl_easy_send ( h a n *n -- i )

\ Call libcurl's curl_easy_option_by_id entry point.
function: curl_easy_option_by_id ( i -- a )

\ Call libcurl's curl_easy_option_by_name entry point.
function: curl_easy_option_by_name ( s -- a )

\ Call libcurl's curl_easy_option_next entry point.
function: curl_easy_option_next ( p -- a )

\ Call libcurl's curl_easy_strerror entry point.
function: curl_easy_strerror ( e -- s )

\ Release libcurl's process-wide resources after every handle is closed.
function: curl_global_cleanup ( -- )

\ Initialize every supported libcurl subsystem.
3 constant CURL_GLOBAL_ALL

\ Successful libcurl status.
0 constant CURLE_OK

\ Option type tag for long values.
0 constant CURLOPTTYPE_LONG

\ Option type tag for objectpoint values.
10000 constant CURLOPTTYPE_OBJECTPOINT

\ Option type tag for functionpoint values.
20000 constant CURLOPTTYPE_FUNCTIONPOINT

\ Option type tag for off t values.
30000 constant CURLOPTTYPE_OFF_T

\ Option type tag for blob values.
40000 constant CURLOPTTYPE_BLOB

\ Option type tag for stringpoint values.
10000 constant CURLOPTTYPE_STRINGPOINT

\ Option type tag for slistpoint values.
10000 constant CURLOPTTYPE_SLISTPOINT

\ Option type tag for cbpoint values.
10000 constant CURLOPTTYPE_CBPOINT

\ Option type tag for values values.
0 constant CURLOPTTYPE_VALUES

\ libcurl option writedata.
10001 constant CURLOPT_WRITEDATA

\ libcurl option url.
10002 constant CURLOPT_URL

\ libcurl option port.
3 constant CURLOPT_PORT

\ libcurl option proxy.
10004 constant CURLOPT_PROXY

\ libcurl option userpwd.
10005 constant CURLOPT_USERPWD

\ libcurl option proxyuserpwd.
10006 constant CURLOPT_PROXYUSERPWD

\ libcurl option range.
10007 constant CURLOPT_RANGE

\ libcurl option readdata.
10009 constant CURLOPT_READDATA

\ libcurl option errorbuffer.
10010 constant CURLOPT_ERRORBUFFER

\ libcurl option writefunction.
20011 constant CURLOPT_WRITEFUNCTION

\ libcurl option readfunction.
20012 constant CURLOPT_READFUNCTION

\ libcurl option timeout.
13 constant CURLOPT_TIMEOUT

\ libcurl option infilesize.
14 constant CURLOPT_INFILESIZE

\ libcurl option postfields.
10015 constant CURLOPT_POSTFIELDS

\ libcurl option referer.
10016 constant CURLOPT_REFERER

\ libcurl option ftpport.
10017 constant CURLOPT_FTPPORT

\ libcurl option useragent.
10018 constant CURLOPT_USERAGENT

\ libcurl option low speed limit.
19 constant CURLOPT_LOW_SPEED_LIMIT

\ libcurl option low speed time.
20 constant CURLOPT_LOW_SPEED_TIME

\ libcurl option resume from.
21 constant CURLOPT_RESUME_FROM

\ libcurl option cookie.
10022 constant CURLOPT_COOKIE

\ libcurl option httpheader.
10023 constant CURLOPT_HTTPHEADER

\ libcurl option sslcert.
10025 constant CURLOPT_SSLCERT

\ libcurl option keypasswd.
10026 constant CURLOPT_KEYPASSWD

\ libcurl option crlf.
27 constant CURLOPT_CRLF

\ libcurl option quote.
10028 constant CURLOPT_QUOTE

\ libcurl option headerdata.
10029 constant CURLOPT_HEADERDATA

\ libcurl option cookiefile.
10031 constant CURLOPT_COOKIEFILE

\ libcurl option sslversion.
32 constant CURLOPT_SSLVERSION

\ libcurl option timecondition.
33 constant CURLOPT_TIMECONDITION

\ libcurl option timevalue.
34 constant CURLOPT_TIMEVALUE

\ libcurl option customrequest.
10036 constant CURLOPT_CUSTOMREQUEST

\ libcurl option stderr.
10037 constant CURLOPT_STDERR

\ libcurl option postquote.
10039 constant CURLOPT_POSTQUOTE

\ libcurl option obsolete40.
10040 constant CURLOPT_OBSOLETE40

\ libcurl option verbose.
41 constant CURLOPT_VERBOSE

\ libcurl option header.
42 constant CURLOPT_HEADER

\ libcurl option noprogress.
43 constant CURLOPT_NOPROGRESS

\ libcurl option nobody.
44 constant CURLOPT_NOBODY

\ libcurl option failonerror.
45 constant CURLOPT_FAILONERROR

\ libcurl option upload.
46 constant CURLOPT_UPLOAD

\ libcurl option post.
47 constant CURLOPT_POST

\ libcurl option dirlistonly.
48 constant CURLOPT_DIRLISTONLY

\ libcurl option append.
50 constant CURLOPT_APPEND

\ libcurl option netrc.
51 constant CURLOPT_NETRC

\ libcurl option followlocation.
52 constant CURLOPT_FOLLOWLOCATION

\ libcurl option transfertext.
53 constant CURLOPT_TRANSFERTEXT

\ libcurl option xferinfodata.
10057 constant CURLOPT_XFERINFODATA

\ libcurl option progressdata.
10057 constant CURLOPT_PROGRESSDATA

\ libcurl option autoreferer.
58 constant CURLOPT_AUTOREFERER

\ libcurl option proxyport.
59 constant CURLOPT_PROXYPORT

\ libcurl option postfieldsize.
60 constant CURLOPT_POSTFIELDSIZE

\ libcurl option httpproxytunnel.
61 constant CURLOPT_HTTPPROXYTUNNEL

\ libcurl option interface.
10062 constant CURLOPT_INTERFACE

\ libcurl option krblevel.
10063 constant CURLOPT_KRBLEVEL

\ libcurl option ssl verifypeer.
64 constant CURLOPT_SSL_VERIFYPEER

\ libcurl option cainfo.
10065 constant CURLOPT_CAINFO

\ libcurl option maxredirs.
68 constant CURLOPT_MAXREDIRS

\ libcurl option filetime.
69 constant CURLOPT_FILETIME

\ libcurl option telnetoptions.
10070 constant CURLOPT_TELNETOPTIONS

\ libcurl option maxconnects.
71 constant CURLOPT_MAXCONNECTS

\ libcurl option obsolete72.
72 constant CURLOPT_OBSOLETE72

\ libcurl option fresh connect.
74 constant CURLOPT_FRESH_CONNECT

\ libcurl option forbid reuse.
75 constant CURLOPT_FORBID_REUSE

\ libcurl option connecttimeout.
78 constant CURLOPT_CONNECTTIMEOUT

\ libcurl option headerfunction.
20079 constant CURLOPT_HEADERFUNCTION

\ libcurl option httpget.
80 constant CURLOPT_HTTPGET

\ libcurl option ssl verifyhost.
81 constant CURLOPT_SSL_VERIFYHOST

\ libcurl option cookiejar.
10082 constant CURLOPT_COOKIEJAR

\ libcurl option ssl cipher list.
10083 constant CURLOPT_SSL_CIPHER_LIST

\ libcurl option http version.
84 constant CURLOPT_HTTP_VERSION

\ libcurl option ftp use epsv.
85 constant CURLOPT_FTP_USE_EPSV

\ libcurl option sslcerttype.
10086 constant CURLOPT_SSLCERTTYPE

\ libcurl option sslkey.
10087 constant CURLOPT_SSLKEY

\ libcurl option sslkeytype.
10088 constant CURLOPT_SSLKEYTYPE

\ libcurl option sslengine.
10089 constant CURLOPT_SSLENGINE

\ libcurl option sslengine default.
90 constant CURLOPT_SSLENGINE_DEFAULT

\ libcurl option dns cache timeout.
92 constant CURLOPT_DNS_CACHE_TIMEOUT

\ libcurl option prequote.
10093 constant CURLOPT_PREQUOTE

\ libcurl option debugfunction.
20094 constant CURLOPT_DEBUGFUNCTION

\ libcurl option debugdata.
10095 constant CURLOPT_DEBUGDATA

\ libcurl option cookiesession.
96 constant CURLOPT_COOKIESESSION

\ libcurl option capath.
10097 constant CURLOPT_CAPATH

\ libcurl option buffersize.
98 constant CURLOPT_BUFFERSIZE

\ libcurl option nosignal.
99 constant CURLOPT_NOSIGNAL

\ libcurl option share.
10100 constant CURLOPT_SHARE

\ libcurl option proxytype.
101 constant CURLOPT_PROXYTYPE

\ libcurl option accept encoding.
10102 constant CURLOPT_ACCEPT_ENCODING

\ libcurl option private.
10103 constant CURLOPT_PRIVATE

\ libcurl option http200aliases.
10104 constant CURLOPT_HTTP200ALIASES

\ libcurl option unrestricted auth.
105 constant CURLOPT_UNRESTRICTED_AUTH

\ libcurl option ftp use eprt.
106 constant CURLOPT_FTP_USE_EPRT

\ libcurl option httpauth.
107 constant CURLOPT_HTTPAUTH

\ libcurl option ssl ctx function.
20108 constant CURLOPT_SSL_CTX_FUNCTION

\ libcurl option ssl ctx data.
10109 constant CURLOPT_SSL_CTX_DATA

\ libcurl option ftp create missing dirs.
110 constant CURLOPT_FTP_CREATE_MISSING_DIRS

\ libcurl option proxyauth.
111 constant CURLOPT_PROXYAUTH

\ libcurl option server response timeout.
112 constant CURLOPT_SERVER_RESPONSE_TIMEOUT

\ libcurl option ipresolve.
113 constant CURLOPT_IPRESOLVE

\ libcurl option maxfilesize.
114 constant CURLOPT_MAXFILESIZE

\ libcurl option infilesize large.
30115 constant CURLOPT_INFILESIZE_LARGE

\ libcurl option resume from large.
30116 constant CURLOPT_RESUME_FROM_LARGE

\ libcurl option maxfilesize large.
30117 constant CURLOPT_MAXFILESIZE_LARGE

\ libcurl option netrc file.
10118 constant CURLOPT_NETRC_FILE

\ libcurl option use ssl.
119 constant CURLOPT_USE_SSL

\ libcurl option postfieldsize large.
30120 constant CURLOPT_POSTFIELDSIZE_LARGE

\ libcurl option tcp nodelay.
121 constant CURLOPT_TCP_NODELAY

\ libcurl option ftpsslauth.
129 constant CURLOPT_FTPSSLAUTH

\ libcurl option ftp account.
10134 constant CURLOPT_FTP_ACCOUNT

\ libcurl option cookielist.
10135 constant CURLOPT_COOKIELIST

\ libcurl option ignore content length.
136 constant CURLOPT_IGNORE_CONTENT_LENGTH

\ libcurl option ftp skip pasv ip.
137 constant CURLOPT_FTP_SKIP_PASV_IP

\ libcurl option ftp filemethod.
138 constant CURLOPT_FTP_FILEMETHOD

\ libcurl option localport.
139 constant CURLOPT_LOCALPORT

\ libcurl option localportrange.
140 constant CURLOPT_LOCALPORTRANGE

\ libcurl option connect only.
141 constant CURLOPT_CONNECT_ONLY

\ libcurl option max send speed large.
30145 constant CURLOPT_MAX_SEND_SPEED_LARGE

\ libcurl option max recv speed large.
30146 constant CURLOPT_MAX_RECV_SPEED_LARGE

\ libcurl option ftp alternative to user.
10147 constant CURLOPT_FTP_ALTERNATIVE_TO_USER

\ libcurl option sockoptfunction.
20148 constant CURLOPT_SOCKOPTFUNCTION

\ libcurl option sockoptdata.
10149 constant CURLOPT_SOCKOPTDATA

\ libcurl option ssl sessionid cache.
150 constant CURLOPT_SSL_SESSIONID_CACHE

\ libcurl option ssh auth types.
151 constant CURLOPT_SSH_AUTH_TYPES

\ libcurl option ssh public keyfile.
10152 constant CURLOPT_SSH_PUBLIC_KEYFILE

\ libcurl option ssh private keyfile.
10153 constant CURLOPT_SSH_PRIVATE_KEYFILE

\ libcurl option ftp ssl ccc.
154 constant CURLOPT_FTP_SSL_CCC

\ libcurl option timeout ms.
155 constant CURLOPT_TIMEOUT_MS

\ libcurl option connecttimeout ms.
156 constant CURLOPT_CONNECTTIMEOUT_MS

\ libcurl option http transfer decoding.
157 constant CURLOPT_HTTP_TRANSFER_DECODING

\ libcurl option http content decoding.
158 constant CURLOPT_HTTP_CONTENT_DECODING

\ libcurl option new file perms.
159 constant CURLOPT_NEW_FILE_PERMS

\ libcurl option new directory perms.
160 constant CURLOPT_NEW_DIRECTORY_PERMS

\ libcurl option postredir.
161 constant CURLOPT_POSTREDIR

\ libcurl option ssh host public key md5.
10162 constant CURLOPT_SSH_HOST_PUBLIC_KEY_MD5

\ libcurl option opensocketfunction.
20163 constant CURLOPT_OPENSOCKETFUNCTION

\ libcurl option opensocketdata.
10164 constant CURLOPT_OPENSOCKETDATA

\ libcurl option copypostfields.
10165 constant CURLOPT_COPYPOSTFIELDS

\ libcurl option proxy transfer mode.
166 constant CURLOPT_PROXY_TRANSFER_MODE

\ libcurl option seekfunction.
20167 constant CURLOPT_SEEKFUNCTION

\ libcurl option seekdata.
10168 constant CURLOPT_SEEKDATA

\ libcurl option crlfile.
10169 constant CURLOPT_CRLFILE

\ libcurl option issuercert.
10170 constant CURLOPT_ISSUERCERT

\ libcurl option address scope.
171 constant CURLOPT_ADDRESS_SCOPE

\ libcurl option certinfo.
172 constant CURLOPT_CERTINFO

\ libcurl option username.
10173 constant CURLOPT_USERNAME

\ libcurl option password.
10174 constant CURLOPT_PASSWORD

\ libcurl option proxyusername.
10175 constant CURLOPT_PROXYUSERNAME

\ libcurl option proxypassword.
10176 constant CURLOPT_PROXYPASSWORD

\ libcurl option noproxy.
10177 constant CURLOPT_NOPROXY

\ libcurl option tftp blksize.
178 constant CURLOPT_TFTP_BLKSIZE

\ libcurl option socks5 gssapi nec.
180 constant CURLOPT_SOCKS5_GSSAPI_NEC

\ libcurl option ssh knownhosts.
10183 constant CURLOPT_SSH_KNOWNHOSTS

\ libcurl option ssh keyfunction.
20184 constant CURLOPT_SSH_KEYFUNCTION

\ libcurl option ssh keydata.
10185 constant CURLOPT_SSH_KEYDATA

\ libcurl option mail from.
10186 constant CURLOPT_MAIL_FROM

\ libcurl option mail rcpt.
10187 constant CURLOPT_MAIL_RCPT

\ libcurl option ftp use pret.
188 constant CURLOPT_FTP_USE_PRET

\ libcurl option rtsp request.
189 constant CURLOPT_RTSP_REQUEST

\ libcurl option rtsp session id.
10190 constant CURLOPT_RTSP_SESSION_ID

\ libcurl option rtsp stream uri.
10191 constant CURLOPT_RTSP_STREAM_URI

\ libcurl option rtsp transport.
10192 constant CURLOPT_RTSP_TRANSPORT

\ libcurl option rtsp client cseq.
193 constant CURLOPT_RTSP_CLIENT_CSEQ

\ libcurl option rtsp server cseq.
194 constant CURLOPT_RTSP_SERVER_CSEQ

\ libcurl option interleavedata.
10195 constant CURLOPT_INTERLEAVEDATA

\ libcurl option interleavefunction.
20196 constant CURLOPT_INTERLEAVEFUNCTION

\ libcurl option wildcardmatch.
197 constant CURLOPT_WILDCARDMATCH

\ libcurl option chunk bgn function.
20198 constant CURLOPT_CHUNK_BGN_FUNCTION

\ libcurl option chunk end function.
20199 constant CURLOPT_CHUNK_END_FUNCTION

\ libcurl option fnmatch function.
20200 constant CURLOPT_FNMATCH_FUNCTION

\ libcurl option chunk data.
10201 constant CURLOPT_CHUNK_DATA

\ libcurl option fnmatch data.
10202 constant CURLOPT_FNMATCH_DATA

\ libcurl option resolve.
10203 constant CURLOPT_RESOLVE

\ libcurl option tlsauth username.
10204 constant CURLOPT_TLSAUTH_USERNAME

\ libcurl option tlsauth password.
10205 constant CURLOPT_TLSAUTH_PASSWORD

\ libcurl option tlsauth type.
10206 constant CURLOPT_TLSAUTH_TYPE

\ libcurl option transfer encoding.
207 constant CURLOPT_TRANSFER_ENCODING

\ libcurl option closesocketfunction.
20208 constant CURLOPT_CLOSESOCKETFUNCTION

\ libcurl option closesocketdata.
10209 constant CURLOPT_CLOSESOCKETDATA

\ libcurl option gssapi delegation.
210 constant CURLOPT_GSSAPI_DELEGATION

\ libcurl option dns servers.
10211 constant CURLOPT_DNS_SERVERS

\ libcurl option accepttimeout ms.
212 constant CURLOPT_ACCEPTTIMEOUT_MS

\ libcurl option tcp keepalive.
213 constant CURLOPT_TCP_KEEPALIVE

\ libcurl option tcp keepidle.
214 constant CURLOPT_TCP_KEEPIDLE

\ libcurl option tcp keepintvl.
215 constant CURLOPT_TCP_KEEPINTVL

\ libcurl option ssl options.
216 constant CURLOPT_SSL_OPTIONS

\ libcurl option mail auth.
10217 constant CURLOPT_MAIL_AUTH

\ libcurl option sasl ir.
218 constant CURLOPT_SASL_IR

\ libcurl option xferinfofunction.
20219 constant CURLOPT_XFERINFOFUNCTION

\ libcurl option xoauth2 bearer.
10220 constant CURLOPT_XOAUTH2_BEARER

\ libcurl option dns interface.
10221 constant CURLOPT_DNS_INTERFACE

\ libcurl option dns local ip4.
10222 constant CURLOPT_DNS_LOCAL_IP4

\ libcurl option dns local ip6.
10223 constant CURLOPT_DNS_LOCAL_IP6

\ libcurl option login options.
10224 constant CURLOPT_LOGIN_OPTIONS

\ libcurl option ssl enable alpn.
226 constant CURLOPT_SSL_ENABLE_ALPN

\ libcurl option expect 100 timeout ms.
227 constant CURLOPT_EXPECT_100_TIMEOUT_MS

\ libcurl option proxyheader.
10228 constant CURLOPT_PROXYHEADER

\ libcurl option headeropt.
229 constant CURLOPT_HEADEROPT

\ libcurl option pinnedpublickey.
10230 constant CURLOPT_PINNEDPUBLICKEY

\ libcurl option unix socket path.
10231 constant CURLOPT_UNIX_SOCKET_PATH

\ libcurl option ssl verifystatus.
232 constant CURLOPT_SSL_VERIFYSTATUS

\ libcurl option ssl falsestart.
233 constant CURLOPT_SSL_FALSESTART

\ libcurl option path as is.
234 constant CURLOPT_PATH_AS_IS

\ libcurl option proxy service name.
10235 constant CURLOPT_PROXY_SERVICE_NAME

\ libcurl option service name.
10236 constant CURLOPT_SERVICE_NAME

\ libcurl option pipewait.
237 constant CURLOPT_PIPEWAIT

\ libcurl option default protocol.
10238 constant CURLOPT_DEFAULT_PROTOCOL

\ libcurl option stream weight.
239 constant CURLOPT_STREAM_WEIGHT

\ libcurl option stream depends.
10240 constant CURLOPT_STREAM_DEPENDS

\ libcurl option stream depends e.
10241 constant CURLOPT_STREAM_DEPENDS_E

\ libcurl option tftp no options.
242 constant CURLOPT_TFTP_NO_OPTIONS

\ libcurl option connect to.
10243 constant CURLOPT_CONNECT_TO

\ libcurl option tcp fastopen.
244 constant CURLOPT_TCP_FASTOPEN

\ libcurl option keep sending on error.
245 constant CURLOPT_KEEP_SENDING_ON_ERROR

\ libcurl option proxy cainfo.
10246 constant CURLOPT_PROXY_CAINFO

\ libcurl option proxy capath.
10247 constant CURLOPT_PROXY_CAPATH

\ libcurl option proxy ssl verifypeer.
248 constant CURLOPT_PROXY_SSL_VERIFYPEER

\ libcurl option proxy ssl verifyhost.
249 constant CURLOPT_PROXY_SSL_VERIFYHOST

\ libcurl option proxy sslversion.
250 constant CURLOPT_PROXY_SSLVERSION

\ libcurl option proxy tlsauth username.
10251 constant CURLOPT_PROXY_TLSAUTH_USERNAME

\ libcurl option proxy tlsauth password.
10252 constant CURLOPT_PROXY_TLSAUTH_PASSWORD

\ libcurl option proxy tlsauth type.
10253 constant CURLOPT_PROXY_TLSAUTH_TYPE

\ libcurl option proxy sslcert.
10254 constant CURLOPT_PROXY_SSLCERT

\ libcurl option proxy sslcerttype.
10255 constant CURLOPT_PROXY_SSLCERTTYPE

\ libcurl option proxy sslkey.
10256 constant CURLOPT_PROXY_SSLKEY

\ libcurl option proxy sslkeytype.
10257 constant CURLOPT_PROXY_SSLKEYTYPE

\ libcurl option proxy keypasswd.
10258 constant CURLOPT_PROXY_KEYPASSWD

\ libcurl option proxy ssl cipher list.
10259 constant CURLOPT_PROXY_SSL_CIPHER_LIST

\ libcurl option proxy crlfile.
10260 constant CURLOPT_PROXY_CRLFILE

\ libcurl option proxy ssl options.
261 constant CURLOPT_PROXY_SSL_OPTIONS

\ libcurl option pre proxy.
10262 constant CURLOPT_PRE_PROXY

\ libcurl option proxy pinnedpublickey.
10263 constant CURLOPT_PROXY_PINNEDPUBLICKEY

\ libcurl option abstract unix socket.
10264 constant CURLOPT_ABSTRACT_UNIX_SOCKET

\ libcurl option suppress connect headers.
265 constant CURLOPT_SUPPRESS_CONNECT_HEADERS

\ libcurl option request target.
10266 constant CURLOPT_REQUEST_TARGET

\ libcurl option socks5 auth.
267 constant CURLOPT_SOCKS5_AUTH

\ libcurl option ssh compression.
268 constant CURLOPT_SSH_COMPRESSION

\ libcurl option mimepost.
10269 constant CURLOPT_MIMEPOST

\ libcurl option timevalue large.
30270 constant CURLOPT_TIMEVALUE_LARGE

\ libcurl option happy eyeballs timeout ms.
271 constant CURLOPT_HAPPY_EYEBALLS_TIMEOUT_MS

\ libcurl option resolver start function.
20272 constant CURLOPT_RESOLVER_START_FUNCTION

\ libcurl option resolver start data.
10273 constant CURLOPT_RESOLVER_START_DATA

\ libcurl option haproxyprotocol.
274 constant CURLOPT_HAPROXYPROTOCOL

\ libcurl option dns shuffle addresses.
275 constant CURLOPT_DNS_SHUFFLE_ADDRESSES

\ libcurl option tls13 ciphers.
10276 constant CURLOPT_TLS13_CIPHERS

\ libcurl option proxy tls13 ciphers.
10277 constant CURLOPT_PROXY_TLS13_CIPHERS

\ libcurl option disallow username in url.
278 constant CURLOPT_DISALLOW_USERNAME_IN_URL

\ libcurl option doh url.
10279 constant CURLOPT_DOH_URL

\ libcurl option upload buffersize.
280 constant CURLOPT_UPLOAD_BUFFERSIZE

\ libcurl option upkeep interval ms.
281 constant CURLOPT_UPKEEP_INTERVAL_MS

\ libcurl option curlu.
10282 constant CURLOPT_CURLU

\ libcurl option trailerfunction.
20283 constant CURLOPT_TRAILERFUNCTION

\ libcurl option trailerdata.
10284 constant CURLOPT_TRAILERDATA

\ libcurl option http09 allowed.
285 constant CURLOPT_HTTP09_ALLOWED

\ libcurl option altsvc ctrl.
286 constant CURLOPT_ALTSVC_CTRL

\ libcurl option altsvc.
10287 constant CURLOPT_ALTSVC

\ libcurl option maxage conn.
288 constant CURLOPT_MAXAGE_CONN

\ libcurl option sasl authzid.
10289 constant CURLOPT_SASL_AUTHZID

\ libcurl option mail rcpt allowfails.
290 constant CURLOPT_MAIL_RCPT_ALLOWFAILS

\ libcurl option sslcert blob.
40291 constant CURLOPT_SSLCERT_BLOB

\ libcurl option sslkey blob.
40292 constant CURLOPT_SSLKEY_BLOB

\ libcurl option proxy sslcert blob.
40293 constant CURLOPT_PROXY_SSLCERT_BLOB

\ libcurl option proxy sslkey blob.
40294 constant CURLOPT_PROXY_SSLKEY_BLOB

\ libcurl option issuercert blob.
40295 constant CURLOPT_ISSUERCERT_BLOB

\ libcurl option proxy issuercert.
10296 constant CURLOPT_PROXY_ISSUERCERT

\ libcurl option proxy issuercert blob.
40297 constant CURLOPT_PROXY_ISSUERCERT_BLOB

\ libcurl option ssl ec curves.
10298 constant CURLOPT_SSL_EC_CURVES

\ libcurl option hsts ctrl.
299 constant CURLOPT_HSTS_CTRL

\ libcurl option hsts.
10300 constant CURLOPT_HSTS

\ libcurl option hstsreadfunction.
20301 constant CURLOPT_HSTSREADFUNCTION

\ libcurl option hstsreaddata.
10302 constant CURLOPT_HSTSREADDATA

\ libcurl option hstswritefunction.
20303 constant CURLOPT_HSTSWRITEFUNCTION

\ libcurl option hstswritedata.
10304 constant CURLOPT_HSTSWRITEDATA

\ libcurl option aws sigv4.
10305 constant CURLOPT_AWS_SIGV4

\ libcurl option doh ssl verifypeer.
306 constant CURLOPT_DOH_SSL_VERIFYPEER

\ libcurl option doh ssl verifyhost.
307 constant CURLOPT_DOH_SSL_VERIFYHOST

\ libcurl option doh ssl verifystatus.
308 constant CURLOPT_DOH_SSL_VERIFYSTATUS

\ libcurl option cainfo blob.
40309 constant CURLOPT_CAINFO_BLOB

\ libcurl option proxy cainfo blob.
40310 constant CURLOPT_PROXY_CAINFO_BLOB

\ libcurl option ssh host public key sha256.
10311 constant CURLOPT_SSH_HOST_PUBLIC_KEY_SHA256

\ libcurl option prereqfunction.
20312 constant CURLOPT_PREREQFUNCTION

\ libcurl option prereqdata.
10313 constant CURLOPT_PREREQDATA

\ libcurl option maxlifetime conn.
314 constant CURLOPT_MAXLIFETIME_CONN

\ libcurl option mime options.
315 constant CURLOPT_MIME_OPTIONS

\ libcurl option ssh hostkeyfunction.
20316 constant CURLOPT_SSH_HOSTKEYFUNCTION

\ libcurl option ssh hostkeydata.
10317 constant CURLOPT_SSH_HOSTKEYDATA

\ libcurl option protocols str.
10318 constant CURLOPT_PROTOCOLS_STR

\ libcurl option redir protocols str.
10319 constant CURLOPT_REDIR_PROTOCOLS_STR

\ libcurl option ws options.
320 constant CURLOPT_WS_OPTIONS

\ libcurl option ca cache timeout.
321 constant CURLOPT_CA_CACHE_TIMEOUT

\ libcurl option quick exit.
322 constant CURLOPT_QUICK_EXIT

\ libcurl option haproxy client ip.
10323 constant CURLOPT_HAPROXY_CLIENT_IP

\ libcurl option server response timeout ms.
324 constant CURLOPT_SERVER_RESPONSE_TIMEOUT_MS

