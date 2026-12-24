#!/bin/sh
# sqlite e2e — runs INSIDE a clean Alpine runtime container (driven by bin/e2e)
# with the SHIPPED sqlite apk already installed. Verifies:
#   1. the installed version matches the pinned pkgver (3.55.0)
#   2. sqlite3 CLI opens an in-memory db and round-trips a CREATE/INSERT/SELECT
#   3. libsqlite3.so.0 loads (sanity: no broken dependency)
set -eu

echo "e2e/sqlite: setup (alpine $(cat /etc/alpine-release 2>/dev/null))"

# 1) version check — pinned pkgver from APKBUILD, passed in by bin/e2e
installed=$(sqlite3 --version | awk '{print $1}')
if [ "$installed" != "$EXPECTED_VER" ]; then
	echo "::error::sqlite version mismatch: expected $EXPECTED_VER, got $installed"
	exit 1
fi
echo "sqlite version OK: $installed"

# 2) round-trip through an in-memory db
out=$(sqlite3 :memory: <<'SQL'
CREATE TABLE t (id INTEGER PRIMARY KEY, name TEXT);
INSERT INTO t (name) VALUES ('alice'), ('bob');
SELECT name FROM t ORDER BY id;
SQL
)
if [ "$out" != "alice
bob" ]; then
	echo "::error::sqlite CRUD round-trip wrong output:"
	echo "$out"
	exit 1
fi
echo "sqlite CRUD round-trip OK"

# 3) libsqlite3.so.0 loads (checks the -libs subpackage ABI)
# The SONAME is libsqlite3.so.0 (symlink). The real file is named by sqlite's
# version scheme — libsqlite3.so.3.X.Y — not by SONAME major, so match broadly.
apk add --no-cache file >/dev/null
lib=$(find /usr/lib -type f -name 'libsqlite3.so.*' 2>/dev/null | head -1)
[ -n "$lib" ] || { echo "::error::libsqlite3.so.* not installed"; exit 1; }
file "$lib" | grep -q "ELF .* shared object" || { echo "::error::$lib is not a valid ELF"; exit 1; }
[ -e /usr/lib/libsqlite3.so.0 ] || { echo "::error::SONAME symlink libsqlite3.so.0 missing"; exit 1; }
echo "libsqlite3.so.0 OK: $lib"

echo "e2e/sqlite: all checks passed"
