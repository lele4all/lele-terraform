#!/usr/bin/env bash
# Applies the whole stack on the local Docker Engine, checks it like a user would, and destroys it.
# Runs in CI and on your computer, with Terraform or OpenTofu:
#   CLI=terraform ./ci/end-to-end.sh
#   CLI=tofu ./ci/end-to-end.sh
set -euo pipefail

CLI="${CLI:-terraform}"
cd "$(dirname "$0")/.."

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

section() {
  echo
  echo "== $* =="
}

# Destroy in reverse order, also after a failure. The state database goes last.
cleanup() {
  status=$?
  trap - EXIT
  section "Destroy"
  if [ -n "${PG_CONN_STR:-}" ]; then
    "${CLI}" -chdir=stack destroy -auto-approve -input=false > /dev/null || status=1
  fi
  "${CLI}" -chdir=state-backend destroy -auto-approve -input=false > /dev/null || status=1

  left="$(docker ps -aq --filter name=lele-catalog --filter name=lele-state-db)"
  left+="$(docker volume ls -q --filter name=lele-catalog --filter name=lele-state-db)"
  left+="$(docker network ls -q --filter name=lele-catalog)"
  if [ -n "${left}" ]; then
    echo "FAIL: destroy left objects behind: ${left}" >&2
    status=1
  fi
  if [ "${status}" -eq 0 ]; then echo "Everything passed, and nothing is left."; fi
  exit "${status}"
}
trap cleanup EXIT

section "State backend"
"${CLI}" -chdir=state-backend init -input=false > /dev/null
"${CLI}" -chdir=state-backend apply -auto-approve -input=false > /dev/null
PG_CONN_STR="$("${CLI}" -chdir=state-backend output -raw conn_str)"
export PG_CONN_STR

section "Apply the stack"
"${CLI}" -chdir=stack init -input=false > /dev/null
"${CLI}" -chdir=stack apply -auto-approve -input=false
url="$("${CLI}" -chdir=stack output -raw url)"

section "The API answers"
curl -fsS "${url}/health" | jq -e '.status == "ok"' > /dev/null || fail "health is not ok"
[ "$(curl -fsS "${url}/products" | jq length)" -eq 3 ] || fail "expected the 3 seed products"
echo "healthy, with 3 products"

section "The database is private"
if docker run --rm --network lele-catalog-public alpine:3.25 timeout 3 nc -z lele-catalog-db 5432 2> /dev/null; then
  fail "the database is reachable from the public network"
fi
echo "not reachable from the public network"

section "A second plan changes nothing, and the check passes"
"${CLI}" -chdir=stack plan -input=false -out=e2e.tfplan > /dev/null
plan="$("${CLI}" -chdir=stack show -json e2e.tfplan)"
rm -f stack/e2e.tfplan
# Not -detailed-exitcode: a data source inside a check block always counts as a change.
changes="$(jq '[.resource_changes[]? | select(.mode == "managed" and .change.actions != ["no-op"])] | length' <<< "${plan}")"
[ "${changes}" -eq 0 ] || fail "${changes} resources would change"
jq -e '[.checks[] | select(.address.kind == "check") | .status] == ["pass"]' <<< "${plan}" > /dev/null || fail "the health check did not pass"
echo "no changes, check passed"

section "Data survives a new API container"
curl -fsS -X POST "${url}/products" -H 'Content-Type: application/json' -d '{"name":"LeLe cap","price":"15.00"}' > /dev/null
"${CLI}" -chdir=stack apply -auto-approve -input=false -replace=module.catalog.docker_container.this > /dev/null
[ "$(curl -fsS "${url}/products" | jq length)" -eq 4 ] || fail "the new product is gone"
echo "4 products after the replacement"
