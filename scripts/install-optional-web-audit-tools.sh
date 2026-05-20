#!/usr/bin/env sh
set -eu

cat <<'EOF'
JuliOS optional web audit tools
===============================

This script is a placeholder for tools that are useful but not yet part of
the base ISO because Alpine package availability and image size need testing.

Install these only in authorized labs, internal assessments, or systems you
are explicitly allowed to test.

Planned optional groups:
  - sqlmap
  - whatweb
  - wpscan
  - wapiti
  - testssl.sh
  - chromium/firefox + Playwright
  - zaproxy

Next iteration: implement repeatable installers per group after validating
package sources and licensing.
EOF

