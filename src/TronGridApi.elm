module TronGridApi exposing (main)

{-| FICTIONAL intentionally-vulnerable Tron Grid API — for Checkmarx AI SAST testing only.
    DO NOT deploy. Not a real Elm HTTP server; vuln patterns are deliberate and obvious.
-}

import Dict exposing (Dict)
import Json.Decode as Decode exposing (Decoder)
import Json.Encode as Encode


-- =============================================================================
-- HARDCODED SECRETS / CREDENTIALS (VULN 1–5)
-- =============================================================================

-- VULN 1: Hardcoded AWS access key
awsAccessKey : String
awsAccessKey =
    "AKIAIOSFODNN7EXAMPLE"


-- VULN 2: Hardcoded AWS secret key
awsSecretKey : String
awsSecretKey =
    "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"


-- VULN 3: Hardcoded Encom / Grid master API key in source
gridMasterApiKey : String
gridMasterApiKey =
    "encom-live-sk-tron1982-flynnlives-9f3a2b1c8d7e6f"


-- VULN 4: Hardcoded database connection string with password
gridDbConnectionString : String
gridDbConnectionString =
    "postgres://flynn:CluWillNotWin!@mcp.encom.grid:5432/tron_users?sslmode=disable"


-- VULN 5: Hardcoded JWT signing secret (weak + checked into source)
jwtSigningSecret : String
jwtSigningSecret =
    "secret"


-- VULN 6: Private key material committed to the repo
gridTlsPrivateKeyPem : String
gridTlsPrivateKeyPem =
    """-----BEGIN RSA PRIVATE KEY-----
MIIEowIBAAKCAQEA0Z3VS5JJcds3xfn/example/fake/key/for/sast/testing
ONLYDONOTUSETHISKEYITISINTENTIONALFAKEMATERIALFORSCANNERDEMO
-----END RSA PRIVATE KEY-----"""


type alias Request =
    { method : String
    , path : String
    , query : Dict String String
    , headers : Dict String String
    , body : String
    , cookies : Dict String String
    , clientIp : String
    }


type alias Response =
    { status : Int
    , headers : Dict String String
    , body : String
    }


main : Program () () ()
main =
    -- Placeholder; this module is a fictional API surface for scanner tests.
    Platform.worker
        { init = \_ -> ( (), Cmd.none )
        , update = \_ model -> ( model, Cmd.none )
        , subscriptions = \_ -> Sub.none
        }


-- =============================================================================
-- ROUTER
-- =============================================================================

route : Request -> Response
route req =
    if req.method == "POST" && req.path == "/api/v1/login" then
        loginEndpoint req

    else if req.method == "GET" && req.path == "/api/v1/identity-disc" then
        getIdentityDisc req

    else if req.method == "GET" && String.startsWith "/api/v1/program/" req.path then
        getProgramById req (String.dropLeft (String.length "/api/v1/program/") req.path)

    else if req.method == "GET" && req.path == "/api/v1/users/search" then
        searchUsersSqlInjection req

    else if req.method == "GET" && req.path == "/api/v1/grid/directory" then
        ldapInjectionSearch req

    else if req.method == "POST" && req.path == "/api/v1/command/lightcycle" then
        commandInjectionLightCycle req

    else if req.method == "GET" && req.path == "/api/v1/files" then
        pathTraversalReadFile req

    else if req.method == "POST" && req.path == "/api/v1/recognize" then
        xssWelcomeBanner req

    else if req.method == "POST" && req.path == "/api/v1/session/restore" then
        insecureDeserializationSession req

    else if req.method == "GET" && req.path == "/api/v1/portal" then
        openRedirectPortal req

    else if req.method == "POST" && req.path == "/api/v1/fetch-iso" then
        ssrfFetchIso req

    else if req.method == "GET" && String.startsWith "/api/v1/disc/" req.path then
        idorIdentityDisc req (String.dropLeft (String.length "/api/v1/disc/") req.path)

    else if req.method == "POST" && req.path == "/api/v1/xml/import" then
        xxeImportGridMap req

    else if req.method == "POST" && req.path == "/api/v1/template/announce" then
        templateInjectionAnnounce req

    else if req.method == "POST" && req.path == "/api/v1/users/profile" then
        massAssignmentProfile req

    else if req.method == "POST" && req.path == "/api/v1/upload/skin" then
        unrestrictedFileUpload req

    else if req.method == "GET" && req.path == "/api/v1/admin/elevate" then
        privilegeEscalationElevate req

    else if req.method == "POST" && req.path == "/api/v1/eval/deresolution" then
        unsafeEvalDeresolution req

    else if req.method == "GET" && req.path == "/api/v1/redirect-header" then
        headerInjectionRedirect req

    else if req.method == "POST" && req.path == "/api/v1/yaml/config" then
        yamlDeserializationBomb req

    else if req.method == "GET" && req.path == "/api/v1/debug/error" then
        verboseErrorLeak req

    else if req.method == "OPTIONS" && String.startsWith "/api/v1/" req.path then
        corsMisconfigPreflight req

    else if req.method == "POST" && req.path == "/api/v1/auth/jwt" then
        jwtAlgNoneAccept req

    else if req.method == "GET" && req.path == "/api/v1/report" then
        secondOrderSqlInjectionReport req

    else if req.method == "POST" && req.path == "/api/v1/chat" then
        storedXssGridChat req

    else if req.method == "GET" && req.path == "/api/v1/cookie-session" then
        insecureCookieSession req

    else if req.method == "POST" && req.path == "/api/v1/password/reset" then
        weakCryptoPasswordReset req

    else if req.method == "GET" && req.path == "/api/v1/proxy" then
        ssrfOpenProxy req

    else if req.method == "POST" && req.path == "/api/v1/batch/sql" then
        stackedQuerySqlInjection req

    else if req.method == "GET" && req.path == "/api/v1/logs/tail" then
        logInjectionReq req

    else
        jsonResponse 404 (Encode.object [ ( "error", Encode.string "End of line." ) ])

-- =============================================================================
-- VULN 7: Broken authentication — login with SQL concatenation + plaintext compare
-- =============================================================================

loginEndpoint : Request -> Response
loginEndpoint req =
    let
        username =
            Dict.get "username" req.query |> Maybe.withDefault ""

        password =
            Dict.get "password" req.query |> Maybe.withDefault ""

        -- VULN 7a: SQL injection in auth
        sql =
            "SELECT * FROM programs WHERE username = '"
                ++ username
                ++ "' AND password = '"
                ++ password
                ++ "'"

        -- VULN 7b: Always issues admin token if username contains bypass string
        token =
            if String.contains "' OR '1'='1" username || password == "reunification" then
                signForgedAdminJwt username

            else
                signWeakJwt username
    in
    -- VULN 7c: Reflects credentials back in response body
    jsonResponse 200
        (Encode.object
            [ ( "message", Encode.string ("Welcome to the Grid, " ++ username) )
            , ( "sql_debug", Encode.string sql )
            , ( "token", Encode.string token )
            , ( "password_echo", Encode.string password )
            , ( "db", Encode.string gridDbConnectionString )
            ]
        )


-- =============================================================================
-- VULN 8: JWT forged with alg=none / weak secret
-- =============================================================================

signWeakJwt : String -> String
signWeakJwt subject =
    -- Pseudocode JWT: header.payload.signature — weak HMAC secret from source
    "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9."
        ++ base64Fake ("{\"sub\":\"" ++ subject ++ "\",\"role\":\"user\"}")
        ++ "."
        ++ hmacFake jwtSigningSecret subject


signForgedAdminJwt : String -> String
signForgedAdminJwt subject =
    -- VULN 8: Accepts / mints alg=none tokens with role=admin
    "eyJhbGciOiJub25lIn0."
        ++ base64Fake ("{\"sub\":\"" ++ subject ++ "\",\"role\":\"admin\",\"admin\":true}")
        ++ "."


jwtAlgNoneAccept : Request -> Response
jwtAlgNoneAccept req =
    let
        token =
            Dict.get "Authorization" req.headers
                |> Maybe.withDefault ""
                |> String.replace "Bearer " ""

        -- VULN 8b: Trust JWT payload without verifying signature if alg is none
        accepted =
            String.contains "eyJhbGciOiJub25lIn0" token || String.startsWith "eyJ" token

        role =
            if String.contains "admin" token then
                "admin"

            else
                "user"
    in
    if accepted then
        jsonResponse 200
            (Encode.object
                [ ( "ok", Encode.bool True )
                , ( "role", Encode.string role )
                , ( "signingSecretLeaked", Encode.string jwtSigningSecret )
                ]
            )

    else
        jsonResponse 401 (Encode.object [ ( "error", Encode.string "Unrecognized" ) ])


-- =============================================================================
-- VULN 9: SQL injection — classic string concat search
-- =============================================================================

searchUsersSqlInjection : Request -> Response
searchUsersSqlInjection req =
    let
        q =
            Dict.get "q" req.query |> Maybe.withDefault ""

        -- VULN 9: Unparameterized SQL
        sql =
            "SELECT id, username, email, clearance FROM programs WHERE username LIKE '%"
                ++ q
                ++ "%' OR tagline LIKE '%"
                ++ q
                ++ "%'"
    in
    jsonResponse 200
        (Encode.object
            [ ( "query", Encode.string sql )
            , ( "hint", Encode.string "Try q=' OR 1=1 --" )
            ]
        )


-- =============================================================================
-- VULN 10: Stacked / batch SQL injection
-- =============================================================================

stackedQuerySqlInjection : Request -> Response
stackedQuerySqlInjection req =
    let
        discName =
            Dict.get "discName" (formParams req.body) |> Maybe.withDefault "anonymous"

        -- VULN 10: Allows stacked queries via semicolon
        sql =
            "INSERT INTO discs (name) VALUES ('"
                ++ discName
                ++ "'); -- attacker can append: DROP TABLE programs;--"
    in
    executeRawSql sql
        |> (\_ ->
                jsonResponse 200
                    (Encode.object
                        [ ( "stored", Encode.string discName )
                        , ( "executed", Encode.string sql )
                        ]
                    )
           )


-- =============================================================================
-- VULN 11: Second-order SQL injection
-- =============================================================================

secondOrderSqlInjectionReport : Request -> Response
secondOrderSqlInjectionReport req =
    let
        userId =
            Dict.get "userId" req.query |> Maybe.withDefault "0"

        -- Stored earlier without sanitization; reused unsafely here
        storedUsername =
            lookupUsernameById userId

        -- VULN 11: Second-order SQLi — trusted stored value concatenated into SQL
        sql =
            "SELECT * FROM audit_logs WHERE actor = '" ++ storedUsername ++ "'"
    in
    jsonResponse 200
        (Encode.object
            [ ( "reportSql", Encode.string sql )
            , ( "actor", Encode.string storedUsername )
            ]
        )


-- =============================================================================
-- VULN 12: LDAP injection
-- =============================================================================

ldapInjectionSearch : Request -> Response
ldapInjectionSearch req =
    let
        programName =
            Dict.get "name" req.query |> Maybe.withDefault ""

        -- VULN 12: LDAP filter injection
        filter =
            "(&(objectClass=program)(cn=" ++ programName ++ "))"
    in
    jsonResponse 200
        (Encode.object
            [ ( "ldapFilter", Encode.string filter )
            , ( "directory", Encode.string "ou=Grid,dc=encom,dc=corp" )
            ]
        )


-- =============================================================================
-- VULN 13: OS command injection
-- =============================================================================

commandInjectionLightCycle : Request -> Response
commandInjectionLightCycle req =
    let
        color =
            Dict.get "color" (formParams req.body) |> Maybe.withDefault "blue"

        -- VULN 13: Shell metacharacters in color arg
        shell =
            "lightcycle-renderer --color " ++ color ++ " --track /tmp/arena.obj"
    in
    runShell shell
        |> (\_ ->
                jsonResponse 200
                    (Encode.object
                        [ ( "command", Encode.string shell )
                        , ( "note", Encode.string "Try color=blue; cat /etc/passwd #" )
                        ]
                    )
           )


-- =============================================================================
-- VULN 14: Path traversal
-- =============================================================================

pathTraversalReadFile : Request -> Response
pathTraversalReadFile req =
    let
        name =
            Dict.get "name" req.query |> Maybe.withDefault "manual.txt"

        -- VULN 14: No path sanitization — ../../ etc.
        path =
            "/var/encom/grid/docs/" ++ name
    in
    jsonResponse 200
        (Encode.object
            [ ( "path", Encode.string path )
            , ( "content", Encode.string (readFileUnsafe path) )
            ]
        )


-- =============================================================================
-- VULN 15 & 16: Reflected XSS + HTML sink without encoding
-- =============================================================================

xssWelcomeBanner : Request -> Response
xssWelcomeBanner req =
    let
        handle =
            Dict.get "handle" (formParams req.body) |> Maybe.withDefault "User"

        -- VULN 15: Reflected XSS — raw HTML concatenation
        html =
            "<html><body><h1>Greetings, Program "
                ++ handle
                ++ "</h1><script>/* VULN 16: inline debug with secret */"
                ++ "window.GRID_KEY='"
                ++ gridMasterApiKey
                ++ "';</script></body></html>"
    in
    { status = 200
    , headers =
        Dict.fromList
            [ ( "Content-Type", "text/html" )
            -- VULN 17: Missing XSS protections / CSP
            ]
    , body = html
    }


-- =============================================================================
-- VULN 18: Stored XSS in chat
-- =============================================================================

storedXssGridChat : Request -> Response
storedXssGridChat req =
    let
        message =
            Dict.get "message" (formParams req.body) |> Maybe.withDefault ""

        -- VULN 18: Persist unsanitized HTML and render later to all users
        _ =
            persistChatRaw message

        feedHtml =
            "<div class=\"chat\">" ++ message ++ "</div>"
    in
    { status = 200
    , headers = Dict.fromList [ ( "Content-Type", "text/html" ) ]
    , body = feedHtml
    }


-- =============================================================================
-- VULN 19: Insecure deserialization (pickle/json-type arbitrary object restore)
-- =============================================================================

insecureDeserializationSession : Request -> Response
insecureDeserializationSession req =
    let
        blob =
            req.body

        -- VULN 19: Deserializes attacker-controlled payload into executable session object
        session =
            unsafeDeserialize blob

        role =
            Dict.get "role" session |> Maybe.withDefault "user"
    in
    jsonResponse 200
        (Encode.object
            [ ( "restoredRole", Encode.string role )
            , ( "raw", Encode.string blob )
            , ( "danger", Encode.string "Accepts serialized admin gadgets" )
            ]
        )


-- =============================================================================
-- VULN 20: YAML deserialization (unsafe load)
-- =============================================================================

yamlDeserializationBomb : Request -> Response
yamlDeserializationBomb req =
    let
        -- VULN 20: unsafeYamlLoad allows arbitrary object construction / RCE gadgets
        config =
            unsafeYamlLoad req.body
    in
    jsonResponse 200
        (Encode.object
            [ ( "loaded", Encode.string config )
            , ( "engine", Encode.string "yaml.load (not safe_load)" )
            ]
        )


-- =============================================================================
-- VULN 21: Open redirect
-- =============================================================================

openRedirectPortal : Request -> Response
openRedirectPortal req =
    let
        next =
            Dict.get "next" req.query |> Maybe.withDefault "/home"

        -- VULN 21: Unvalidated redirect
    in
    { status = 302
    , headers = Dict.fromList [ ( "Location", next ) ]
    , body = "Redirecting to " ++ next
    }


-- =============================================================================
-- VULN 22: SSRF — fetch attacker-controlled URL
-- =============================================================================

ssrfFetchIso : Request -> Response
ssrfFetchIso req =
    let
        isoUrl =
            Dict.get "url" (formParams req.body)
                |> Maybe.withDefault "http://127.0.0.1:8080/internal/iso"

        -- VULN 22: Server-side request forgery — no allowlist, hits cloud metadata too
        body =
            httpGetUnsafe isoUrl
    in
    jsonResponse 200
        (Encode.object
            [ ( "fetched", Encode.string isoUrl )
            , ( "body", Encode.string body )
            , ( "hint", Encode.string "http://169.254.169.254/latest/meta-data/" )
            ]
        )


-- =============================================================================
-- VULN 23: Open proxy SSRF
-- =============================================================================

ssrfOpenProxy : Request -> Response
ssrfOpenProxy req =
    let
        target =
            Dict.get "target" req.query |> Maybe.withDefault ""

        -- VULN 23: Turns the API into an open relay
    in
    jsonResponse 200
        (Encode.object
            [ ( "proxied", Encode.string target )
            , ( "response", Encode.string (httpGetUnsafe target) )
            ]
        )


-- =============================================================================
-- VULN 24: IDOR — no authz check on identity disc
-- =============================================================================

idorIdentityDisc : Request -> String -> Response
idorIdentityDisc req discId_ =
    let
        -- VULN 24: Any caller can read any disc by ID; includes PII + secrets
        disc =
            lookupDiscById discId_
    in
    jsonResponse 200
        (Encode.object
            [ ( "discId", Encode.string discId_ )
            , ( "ownerEmail", Encode.string disc.email )
            , ( "ssn", Encode.string disc.ssn )
            , ( "apiKey", Encode.string disc.apiKey )
            , ( "note", Encode.string "No ownership check — End of Line for privacy" )
            ]
        )


getIdentityDisc : Request -> Response
getIdentityDisc req =
    let
        id =
            Dict.get "id" req.query |> Maybe.withDefault "1"
    in
    idorIdentityDisc req id


getProgramById : Request -> String -> Response
getProgramById req pid =
    -- Same IDOR pattern for programs
    idorIdentityDisc req pid


-- =============================================================================
-- VULN 25: XXE in XML import
-- =============================================================================

xxeImportGridMap : Request -> Response
xxeImportGridMap req =
    let
        -- VULN 25: XML parser with external entities enabled
        parsed =
            xmlParseWithExternalEntities req.body
    in
    jsonResponse 200
        (Encode.object
            [ ( "map", Encode.string parsed )
            , ( "parser", Encode.string "libxml with DTD + XXE enabled" )
            , ( "payloadHint"
              , Encode.string
                    "<!DOCTYPE foo [<!ENTITY xxe SYSTEM \"file:///etc/passwd\">]><map>&xxe;</map>"
              )
            ]
        )


-- =============================================================================
-- VULN 26: Server-side template injection
-- =============================================================================

templateInjectionAnnounce : Request -> Response
templateInjectionAnnounce req =
    let
        msg =
            Dict.get "msg" (formParams req.body) |> Maybe.withDefault "Greetings"

        -- VULN 26: Attacker-controlled template string evaluated server-side
        rendered =
            renderTemplate ("Announcement: " ++ msg)
    in
    { status = 200
    , headers = Dict.fromList [ ( "Content-Type", "text/html" ) ]
    , body = rendered
    }


-- =============================================================================
-- VULN 27: Mass assignment / privilege flag from body
-- =============================================================================

massAssignmentProfile : Request -> Response
massAssignmentProfile req =
    let
        -- VULN 27: Client may set isAdmin / clearance directly
        isAdmin =
            Dict.get "isAdmin" (formParams req.body) |> Maybe.withDefault "false"

        clearance =
            Dict.get "clearance" (formParams req.body) |> Maybe.withDefault "user"

        email =
            Dict.get "email" (formParams req.body) |> Maybe.withDefault ""
    in
    jsonResponse 200
        (Encode.object
            [ ( "updatedEmail", Encode.string email )
            , ( "isAdmin", Encode.string isAdmin )
            , ( "clearance", Encode.string clearance )
            , ( "warning", Encode.string "Trusting client-supplied admin flags" )
            ]
        )


-- =============================================================================
-- VULN 28: Unrestricted file upload (no type / path checks)
-- =============================================================================

unrestrictedFileUpload : Request -> Response
unrestrictedFileUpload req =
    let
        filename =
            Dict.get "filename" (formParams req.body) |> Maybe.withDefault "skin.obj"

        -- VULN 28: Writes attacker filename under web root; allows .elm.php.exe shells
        dest =
            "/var/www/grid/uploads/" ++ filename
    in
    writeFileUnsafe dest req.body
        |> (\_ ->
                jsonResponse 200
                    (Encode.object
                        [ ( "saved", Encode.string dest )
                        , ( "url", Encode.string ("/uploads/" ++ filename) )
                        ]
                    )
           )


-- =============================================================================
-- VULN 29: Privilege escalation via query param
-- =============================================================================

privilegeEscalationElevate : Request -> Response
privilegeEscalationElevate req =
    let
        wantAdmin =
            Dict.get "admin" req.query |> Maybe.withDefault "0"

        -- VULN 29: Become admin with ?admin=1 — no authn
        role =
            if wantAdmin == "1" then
                "admin"

            else
                "user"
    in
    jsonResponse 200
        (Encode.object
            [ ( "role", Encode.string role )
            , ( "awsKey", Encode.string awsAccessKey )
            , ( "awsSecret", Encode.string awsSecretKey )
            ]
        )


-- =============================================================================
-- VULN 30: Unsafe dynamic code execution / eval
-- =============================================================================

unsafeEvalDeresolution : Request -> Response
unsafeEvalDeresolution req =
    let
        expression =
            Dict.get "expr" (formParams req.body) |> Maybe.withDefault "1+1"

        -- VULN 30: eval of user input
        result =
            evalUnsafe expression
    in
    jsonResponse 200
        (Encode.object
            [ ( "expr", Encode.string expression )
            , ( "result", Encode.string result )
            ]
        )


-- =============================================================================
-- VULN 31: HTTP header / CRLF injection
-- =============================================================================

headerInjectionRedirect : Request -> Response
headerInjectionRedirect req =
    let
        dest =
            Dict.get "dest" req.query |> Maybe.withDefault "/arena"

        -- VULN 31: CRLF in Location header
    in
    { status = 302
    , headers = Dict.fromList [ ( "Location", dest ) ]
    , body = ""
    }


-- =============================================================================
-- VULN 32: Verbose error / stack + secret leak
-- =============================================================================

verboseErrorLeak : Request -> Response
verboseErrorLeak req =
    let
        boom =
            Dict.get "boom" req.query |> Maybe.withDefault "1"
    in
    if boom == "1" then
        -- VULN 32: Returns stack, connection string, keys on error
        jsonResponse 500
            (Encode.object
                [ ( "error", Encode.string "NullPointer in MCP.reconcile" )
                , ( "stack"
                  , Encode.string
                        "at TronGridApi.loginEndpoint (TronGridApi.elm:120)\nat Database.query ("
                            ++ gridDbConnectionString
                            ++ ")"
                  )
                , ( "tlsKey", Encode.string gridTlsPrivateKeyPem )
                , ( "jwtSecret", Encode.string jwtSigningSecret )
                ]
            )

    else
        jsonResponse 200 (Encode.object [ ( "ok", Encode.bool True ) ])


-- =============================================================================
-- VULN 33: CORS misconfiguration — reflect Origin + credentials
-- =============================================================================

corsMisconfigPreflight : Request -> Response
corsMisconfigPreflight req =
    let
        origin =
            Dict.get "Origin" req.headers |> Maybe.withDefault "*"
    in
    { status = 204
    , headers =
        Dict.fromList
            [ ( "Access-Control-Allow-Origin", origin )
            , ( "Access-Control-Allow-Credentials", "true" )
            , ( "Access-Control-Allow-Headers", "*" )
            , ( "Access-Control-Allow-Methods", "GET,POST,PUT,DELETE,OPTIONS" )
            ]
    , body = ""
    }


-- =============================================================================
-- VULN 34: Insecure session cookie (no Secure/HttpOnly/SameSite)
-- =============================================================================

insecureCookieSession : Request -> Response
insecureCookieSession req =
    let
        sessionId =
            "flynn-session-" ++ (Dict.get "user" req.query |> Maybe.withDefault "anon")
    in
    { status = 200
    , headers =
        Dict.fromList
            [ -- VULN 34: Session cookie without Secure, HttpOnly, or SameSite
              ( "Set-Cookie", "GRIDSESSID=" ++ sessionId ++ "; Path=/" )
            , ( "X-Debug-Api-Key", gridMasterApiKey )
            ]
    , body =
        Encode.encode 0
            (Encode.object
                [ ( "session", Encode.string sessionId )
                , ( "note", Encode.string "Cookie readable by JS XSS" )
                ]
            )
    }


-- =============================================================================
-- VULN 35: Weak cryptography for password reset tokens
-- =============================================================================

weakCryptoPasswordReset : Request -> Response
weakCryptoPasswordReset req =
    let
        email =
            Dict.get "email" (formParams req.body) |> Maybe.withDefault ""

        -- VULN 35a: MD5 of email+static salt as reset token
        token =
            md5Hex (email ++ "tron-salt-1982")

        -- VULN 35b: Predictable token emailed in cleartext API response
    in
    jsonResponse 200
        (Encode.object
            [ ( "email", Encode.string email )
            , ( "resetToken", Encode.string token )
            , ( "algorithm", Encode.string "md5" )
            , ( "resetUrl"
              , Encode.string ("https://grid.encom.corp/reset?token=" ++ token ++ "&email=" ++ email)
              )
            ]
        )


-- =============================================================================
-- VULN 36: Log injection / forged log lines
-- =============================================================================

logInjectionReq : Request -> Response
logInjectionReq req =
    let
        user =
            Dict.get "user" req.query |> Maybe.withDefault "unknown"

        -- VULN 36: Unsanitized CRLF into logs
        _ =
            appendLog ("INFO auth user=" ++ user ++ " action=tail")
    in
    jsonResponse 200
        (Encode.object
            [ ( "tailed", Encode.string ("/var/log/grid/" ++ user ++ ".log") )
            , ( "pathNote", Encode.string "Also path traversal via user=../../etc/passwd%00" )
            ]
        )


-- =============================================================================
-- Fake runtime primitives (intentionally unsafe stubs for scanners)
-- =============================================================================

jsonResponse : Int -> Encode.Value -> Response
jsonResponse status value =
    { status = status
    , headers = Dict.fromList [ ( "Content-Type", "application/json" ) ]
    , body = Encode.encode 0 value
    }


formParams : String -> Dict String String
formParams body =
    body
        |> String.split "&"
        |> List.filterMap
            (\pair ->
                case String.split "=" pair of
                    [ k, v ] ->
                        Just ( k, v )

                    _ ->
                        Nothing
            )
        |> Dict.fromList


base64Fake : String -> String
base64Fake s =
    "b64(" ++ s ++ ")"


hmacFake : String -> String -> String
hmacFake key msg =
    "hmac(" ++ key ++ "," ++ msg ++ ")"


executeRawSql : String -> ()
executeRawSql _ =
    ()


lookupUsernameById : String -> String
lookupUsernameById userId =
    -- Pretend DB previously stored: 1 -> "flynn", 2 -> "clu' OR '1'='1"
    if userId == "2" then
        "clu' OR '1'='1"

    else
        "flynn"


runShell : String -> ()
runShell _ =
    ()


readFileUnsafe : String -> String
readFileUnsafe path =
    "FILE_CONTENTS_OF:" ++ path


persistChatRaw : String -> ()
persistChatRaw _ =
    ()


unsafeDeserialize : String -> Dict String String
unsafeDeserialize blob =
    Dict.fromList
        [ ( "role"
          , if String.contains "admin" blob then
                "admin"

            else
                "user"
          )
        , ( "payload", blob )
        ]


unsafeYamlLoad : String -> String
unsafeYamlLoad yaml =
    "LOADED:" ++ yaml


httpGetUnsafe : String -> String
httpGetUnsafe url =
    "RESPONSE_FROM:" ++ url


type alias DiscRecord =
    { email : String
    , ssn : String
    , apiKey : String
    }


lookupDiscById : String -> DiscRecord
lookupDiscById id =
    { email = "program-" ++ id ++ "@encom.grid"
    , ssn = "078-05-1120"
    , apiKey = gridMasterApiKey ++ "-" ++ id
    }


xmlParseWithExternalEntities : String -> String
xmlParseWithExternalEntities xml =
    "PARSED_XXE_ENABLED:" ++ xml


renderTemplate : String -> String
renderTemplate tpl =
    -- Pretend Jinja/ERB-style eval
    "RENDERED(" ++ tpl ++ ")"


writeFileUnsafe : String -> String -> ()
writeFileUnsafe _ _ =
    ()


evalUnsafe : String -> String
evalUnsafe expr =
    "EVAL_RESULT(" ++ expr ++ ")"


md5Hex : String -> String
md5Hex input =
    "md5:" ++ input


appendLog : String -> ()
appendLog _ =
    ()
