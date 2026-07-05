#!/usr/bin/env bash
# Deploy dist/ to Netlify via the ZIP-upload API (one HTTP call, no CLI needed).
#
# Required env:
#   NETLIFY_AUTH_TOKEN  — personal access token (app.netlify.com/user/applications)
# Optional env:
#   NETLIFY_SITE_ID     — existing site ID or name.netlify.app; omit to create a new site
set -euo pipefail

cd "$(dirname "$0")/.."

: "${NETLIFY_AUTH_TOKEN:?Set NETLIFY_AUTH_TOKEN (create one at app.netlify.com/user/applications)}"

[ -d dist ] || { echo "dist/ not found — run 'npm run build' first" >&2; exit 1; }

ZIP="$(mktemp -t site-XXXXXX.zip)"
trap 'rm -f "$ZIP"' EXIT
(cd dist && zip -qr "$ZIP" .)

if [ -n "${NETLIFY_SITE_ID:-}" ]; then
  echo "Deploying to existing site $NETLIFY_SITE_ID ..."
  URL="https://api.netlify.com/api/v1/sites/${NETLIFY_SITE_ID}/deploys"
else
  echo "No NETLIFY_SITE_ID set — creating a new site ..."
  URL="https://api.netlify.com/api/v1/sites"
fi

RESPONSE="$(curl -sS -X POST "$URL" \
  -H "Authorization: Bearer ${NETLIFY_AUTH_TOKEN}" \
  -H "Content-Type: application/zip" \
  --data-binary "@${ZIP}")"

echo "$RESPONSE" | node -e "
  let d = '';
  process.stdin.on('data', c => d += c).on('end', () => {
    const r = JSON.parse(d);
    if (r.error || r.code >= 400) { console.error('Netlify error:', d); process.exit(1); }
    const url = r.ssl_url || r.url || (r.subdomain ? 'https://' + r.subdomain + '.netlify.app' : null);
    const site = r.site_id || r.id;
    console.log('Deployed:', url);
    console.log('Site ID :', site, '(export NETLIFY_SITE_ID=' + site + ' for future deploys)');
  });
"
