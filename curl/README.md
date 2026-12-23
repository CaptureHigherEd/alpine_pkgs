# curl — alpine 3.24 backport

Backports `curl` + `libcurl` + subpackages from alpine edge to the v3.24 branch
of this repo's signed apk store at `mmedia-stage.capturehighered.net`.

**Target CVEs:** 9 HIGH in curl 8.23.0-r0 — all addressed in 8.24.0-r0:
CVE-2026-111484, 111878, 111950, 111951, 111952, 111954, 124334, 125700,
125701 (plus three others also in the fix set: 111480, 111481, 124333).
alpine 3.24 main still ships 8.23.0-r0.

## Consumption

Images that already add this repo (morningstar, morningstar-auth, aletheia,
slim-tracking) will pick up the patched version on the next `apk upgrade`
layer. No Dockerfile change required — apk selects the higher version.

```sh
# already in these images' Dockerfile layer 4
echo "https://mmedia-stage.capturehighered.net/apk/v3.24/main" >> /etc/apk/repositories
apk update && apk upgrade
```

Because the PHP `curl` extension in these images links against `libcurl`,
the ABI-compatible minor bump (8.23 → 8.24 within the libcurl.so.4 SONAME)
is transparent to PHP — no PHP rebuild needed.

## Build

Reuses the generic `bin/build-package`, `bin/publish`, and `bin/e2e` scripts
(copied from `pdo_snowflake`; each script resolves its own `REPO` from its
own location). `bin/verify-acceptance` is a curl-specific rewrite (asserts
version + basic HTTPS GET works), mirroring the sqlite project.

The reusable `.github/workflows/build.yml` matrix covers (alpine, arch)
cells; `curl-ci.yml` fans it out on every push to `main` / `development`
and on PRs.

## Retire

Remove this project when alpine 3.24 main backports 8.24.0+ via its own
security update process. Our custom apk then no longer wins over official
(version comparison), and consumers automatically pick alpine's.
