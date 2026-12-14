# Repository notes

- This is an eXist-db XQuery library, not a standalone application. Source modules are in `xquery/`; XQSuite tests are in `testing/`.
- Build the XAR with `ant clean xar` (CI uses this command). `build.xml` packages from the repository into generated `dist/` and `build/`; edit source files, not those generated directories.
- `build.properties` is the checked-in defaults file; put machine-specific eXist paths and credentials in ignored `local.build.properties`, not in the shared file. Treat that local file as secret and never commit or paste its contents.
- Tests require eXist-db and XQSuite: the suite entrypoint is `testing/run-tests.xql`, run against the deployed package at `/exist/apps/WeGA-WebApp-lib/testing/run-tests.xql`. CI provisions eXist in Docker and installs the XAR dependencies first; there is no standalone local test runner.
- Only enable `RUN_WEBAPPLIB_TESTS=true` in an isolated test database: `post-install.xql` then creates `/db/WebApp-lib-testfiles` with `rwxrwxrwx` permissions.
- `ant deploy` connects to the configured eXist database and undeploys/reinstalls the package. Run it only when deployment is intentional and the target instance is safe to modify.
