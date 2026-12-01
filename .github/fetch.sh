#!/usr/bin/env bash
# Downloads one file for CI, trying again when the server does not answer.
#
# Usage:  .github/fetch.sh <url> <file>
#
# A download is the one step in CI that depends on someone else's server.
# Four runs failed on 2026-12-01, 0.3 to 2.3 s after "Install tools" started,
# with `curl: (56) The requested URL returned error: 618`, and each passed
# when rerun on the same commit. The log did not say which of the seven
# downloads it was, nor which host answered: six of them are redirected from
# github.com to its asset host. So every failed attempt prints the URL that
# answered and its status, and the last one fails the step naming the URL
# asked for.
#
# Five attempts with 1, 4, 9 and 16 s between them, half a minute in all:
# the reruns that passed came minutes later, so how long such an outage
# lasts is not known, and this is a first size to correct from the next
# failure's log. Any failure is retried, a 404 included: the status printed
# beside each attempt is what tells a wrong pin from a server having a bad
# minute.
#
# A retry cannot let a bad file in: ci.yml checks every download against
# .github/tool-checksums.txt afterwards.
set -uo pipefail

url=$1
file=$2
attempts=5

for ((attempt = 1; attempt <= attempts; attempt++)); do
  # -f: an HTTP error is a failure. --no-progress-meter, not -s: -s also
  # hides curl's own error line. %{onerror} prints the rest only for a failed
  # transfer.
  if curl -fL --no-progress-meter \
    -w "%{onerror}%{stderr}fetch: attempt $attempt of $attempts: %{url_effective} answered %{http_code}\n" \
    "$url" -o "$file"; then
    exit 0
  fi
  [ "$attempt" = "$attempts" ] || sleep $((attempt * attempt))
done

echo "::error::download failed after $attempts attempts: $url"
exit 1
