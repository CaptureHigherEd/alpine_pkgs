#!/bin/sh
# curl e2e — runs INSIDE a clean Alpine runtime container (driven by bin/e2e)
# with the SHIPPED curl + libcurl apks already installed. Verifies:
#   1. the installed version matches the pinned pkgver (8.24.0)
#   2. curl can reach an HTTPS URL and return a 200 (exercises libcurl
#      + libcurl's openssl 3 + ca-certificates integration)
#   3. libcurl.so.4 loads (sanity: no broken shared-lib dependency)
set -eu

echo "e2e/curl: setup (alpine $(cat /etc/alpine-release 2>/dev/null))"

# 1) version check — must be 8.24.0 (fix for 12+ CVEs including CVE-2026-111484)
installed=$(curl --version | head -1 | awk '{print $2}')
expected="8.24.0"
if [ "$installed" != "$expected" ]; then
	echo "::error::curl version mismatch: expected $expected, got $installed"
	exit 1
fi
echo "curl version OK: $installed"

# 2) HTTPS GET round-trip (ca-certificates-bundle + openssl + libcurl).
# example.com is a stable, trusted test target that returns 200 for /.
# Fails closed if DNS, TLS, or libcurl are broken.
status=$(curl --silent --show-error --output /dev/null --write-out '%{http_code}' --max-time 15 https://example.com/)
if [ "$status" != "200" ]; then
	echo "::error::curl HTTPS GET to example.com returned $status, expected 200"
	exit 1
fi
echo "curl HTTPS GET OK: 200 from example.com"

# 3) libcurl.so.4 loads (checks the -libs subpackage ABI)
apk add --no-cache file >/dev/null
lib=$(find / -name 'libcurl.so.4*' -type f 2>/dev/null | head -1)
[ -n "$lib" ] || { echo "::error::libcurl.so.4 not installed"; exit 1; }
file "$lib" | grep -q "ELF .* shared object" || { echo "::error::libcurl.so.4 is not a valid ELF"; exit 1; }
echo "libcurl.so.4 OK: $lib"

echo "e2e/curl: all checks passed"
