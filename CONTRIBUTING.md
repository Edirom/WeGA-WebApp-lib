# Contributing to WeGA-WebApp-lib

Thanks for your interest in contributing. WeGA-WebApp-lib is an eXist-db 
XQuery library: reusable modules are in `xquery/`, and XQSuite tests are in 
`testing/`.

## Where to start

- **Bugs and feature requests**: open an issue in the [WeGA-WebApp-lib repository](https://github.com/Edirom/WeGA-WebApp-lib/issues). 
  For changes, include a brief description of the problem and, where possible, 
  a minimal example.
- **Using the library**: see the [README](README.md) for ways to use the 
  modules or build the package.
- **WeGA application questions**: this repository contains shared library 
  code, not the WeGA WebApp itself. 
  Application-specific issues belong in the [WeGA-WebApp repository](https://github.com/Edirom/WeGA-WebApp).

## Branches and pull requests

The repository uses these branches:

| Branch | Purpose |
|---|---|
| `main` | Stable branch for the current release |
| `develop` | Development and integration branch; target pull requests here |
| topic branches | Focused branches for a change or issue |

For a pull request:

1. Branch from `develop` and keep the change focused.
2. Add or update XQSuite tests when changing behavior.
3. Build the XAR and run the tests when you can (see below). 
   Include relevant test results in the pull request description.
4. Open the pull request against `develop`, explain the motivation and 
   behavior change, and link any related issue.

Use concise commit messages that describe the change, preferably in imperative 
mood and starting in lowercase (for example, `handle empty date values`).
Keep unrelated changes in separate commits.

## Development setup and build

A recent eXist-db installation is needed to run the library; the README lists 
eXist-db 5.2.0 or newer. 
Apache Ant is needed to build the package.

Build the XAR with:

```bash
ant clean xar
```

This creates `build/WeGA-WebApp-lib-<version>.xar`. 
The build also generates `dist/`; both directories are build output, so edit 
source files under `xquery/` or `testing/`, not generated files.

The checked-in `build.properties` contains project defaults. 
If you need machine-specific eXist paths or credentials (for example, for 
deployment), copy it to `local.build.properties` and make local changes there. 
Do not change `build.properties` for local settings or commit 
`local.build.properties` or credentials.

`ant deploy` connects to the configured eXist database and undeploys/reinstalls 
the package. 
Only use it when deployment is intentional, and you have confirmed that the 
configured database is safe to modify.

## Tests

Tests are XQSuite modules in `testing/`. 
The suite entry point is `testing/run-tests.xql`, which runs against the 
deployed package at `/exist/apps/WeGA-WebApp-lib/testing/run-tests.xql`. 
The CI workflow (`.github/workflows/build-test.yml`) builds the XAR and runs 
the suite against eXist-db containers, installing the required XAR 
dependencies first. 
There is no standalone local test runner; run the suite in an eXist-db 
instance with the package, its dependencies, and XQSuite available.

When adding a test module, import it and include its functions in the 
`test:suite()` call in `testing/run-tests.xql`.

**Use an isolated test database.** Setting `RUN_WEBAPPLIB_TESTS=true` during 
package installation creates `/db/WebApp-lib-testfiles` with world-writable 
permissions for tests. 
Do not enable this option on a shared, production, or otherwise sensitive 
database.

## License

Contributions are made under the project's [MIT License](LICENSE).
