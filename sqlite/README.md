# sqlite — alpine 3.24 backport

Backports `sqlite` (and its subpackages `sqlite-libs`, `sqlite-dev`,
`sqlite-static`, `sqlite-doc`) from alpine edge to the v3.24 branch of this
repo's signed apk store at `mmedia-stage.capturehighered.net`.

**Target CVE:** CVE-2026-119586 (sqlite command-line shell command injection
in `.recover` command, CVSS 8.5 HIGH). Fixed in sqlite 3.55.0-r0; alpine 3.24
main still ships 3.54.1-r1.

## Consumption

Images that already add this repo (morningstar, morningstar-auth, aletheia,
slim-tracking) will pick up the patched version on the next `apk upgrade`
layer. No Dockerfile change required — apk selects the higher version.

```sh
# already in these images' Dockerfile layer 4
echo "https://mmedia-stage.capturehighered.net/apk/v3.24/main" >> /etc/apk/repositories
apk update && apk upgrade
```

## Build

Reuses the generic `bin/build-package`, `bin/publish`, and `bin/e2e` scripts
from `pdo_snowflake` (copied, not symlinked; each script resolves its own
`REPO` from its own location). `bin/verify-acceptance` is a sqlite-specific
rewrite (sqlite3 version + CRUD round-trip, no PHP symbols to grep).
The reusable `.github/workflows/build.yml` matrix covers (alpine, arch) cells;
`sqlite-ci.yml` fans it out on every push to `main` / `development` and on PRs.

## Retire

Remove this project when alpine 3.24 main backports 3.55.0+ via its own
security update process. Our custom apk then no longer wins over official
(version comparison), and consumers automatically pick alpine's.
