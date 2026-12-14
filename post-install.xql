xquery version "1.0";

import module namespace xdb="http://exist-db.org/xquery/xmldb";
import module namespace sm="http://exist-db.org/xquery/securitymanager";

(: The following external variables are set by the repo:deploy function :)

(: file path pointing to the exist installation directory :)
declare variable $home external;
(: path to the directory containing the unpacked .xar package :)
declare variable $dir external;
(: the target collection into which the app is deployed :)
declare variable $target external;

declare function local:mkcol-recursive($collection, $components) {
    if (exists($components)) then
        let $newColl := concat($collection, "/", $components[1])
        return (
            xdb:create-collection($collection, $components[1]),
            local:mkcol-recursive($newColl, subsequence($components, 2))
        )
    else
        ()
};

(: Helper function to recursively create a collection hierarchy. :)
declare function local:mkcol($collection, $path) {
    local:mkcol-recursive($collection, tokenize($path, "/"))
};

(: create tmp collection for caching all sorts of downloaded files :)
(:sm:chown(xs:anyURI(xdb:create-collection($target, 'tmp')), 'guest'),:)

(: create a logs collection for upload of ANT logs (only needed for development) :)
(:sm:chown(xs:anyURI(xdb:create-collection(concat($target, '/tmp'), 'logs')), 'guest'),:)

(: set options passed as environment variables :)
(:local:set-options(),:)

(: store the collection configuration :)
local:mkcol("/db/system/config", $target),

(: create a collection for test files if the environment variable is set to true :)
if(environment-variable("RUN_WEBAPPLIB_TESTS") = "true")
then (
    xdb:create-collection("/db", "WebApp-lib-testfiles"),
    sm:chmod(xs:anyURI("/db/WebApp-lib-testfiles"), "rwxrwxrwx")
)
(: remove testing files for non-testing environments :)
else xdb:remove(concat($target, "/testing")),

(: store index configuration :)
xdb:store-files-from-pattern(concat("/system/config", $target), $dir, "**/*.xconf", (), true()),

(: reindex our new collection :)
xdb:reindex($target)