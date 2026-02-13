#!/usr/bin/env bash
set -euo pipefail

GATEWAY_URL="${GATEWAY_URL:-http://localhost:8090}"
NOTIFICATION_URL="${NOTIFICATION_URL:-http://localhost:8089}"

TEST_USER="itest_$(date +%s)"
TEST_PASS="test123"
TEST_EMAIL="${TEST_USER}@example.com"

log(){ echo "[integration-check] $*"; }
fail(){ echo "[integration-check][FAIL] $*" >&2; exit 1; }

require_cmd(){ command -v "$1" >/dev/null 2>&1 || fail "Required command not found: $1"; }
require_cmd curl
require_cmd python3

check_health(){
  local name="$1" url="$2"
  log "Checking $name at $url"
  curl -fsS "$url" >/dev/null || fail "$name is not reachable"
}

extract_json_field(){
  local file="$1" field="$2"
  python3 - "$file" "$field" <<'PY'
import json,sys
path,key=sys.argv[1],sys.argv[2]
with open(path,'r',encoding='utf-8') as f:
    data=json.load(f)
value=data.get(key,'')
if isinstance(value,(dict,list)):
    print(json.dumps(value))
else:
    print(value)
PY
}

count_events(){
  local file="$1" event_type="$2"
  python3 - "$file" "$event_type" <<'PY'
import json,sys
path,event_type=sys.argv[1],sys.argv[2]
with open(path,'r',encoding='utf-8') as f:
    data=json.load(f)
if not isinstance(data,list):
    print(0)
    raise SystemExit
print(sum(1 for x in data if isinstance(x,dict) and x.get('eventType')==event_type))
PY
}

log "Starting end-to-end integration checks"
check_health "API Gateway" "$GATEWAY_URL/actuator/health"
check_health "Product endpoint (public GET)" "$GATEWAY_URL/products"
check_health "Notification service" "$NOTIFICATION_URL/notifications/health"

log "Reading baseline notification events"
curl -fsS "$NOTIFICATION_URL/notifications/processed-events" -o /tmp/processed_before.json
before_registered=$(count_events /tmp/processed_before.json USER_REGISTERED)
before_login=$(count_events /tmp/processed_before.json USER_LOGGED_IN)

log "Registering test user: $TEST_USER"
register_code=$(curl -s -o /tmp/signup.txt -w "%{http_code}" \
  -X POST "$GATEWAY_URL/signup" \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"$TEST_USER\",\"password\":\"$TEST_PASS\",\"email\":\"$TEST_EMAIL\",\"roles\":\"ROLE_USER\"}")
[[ "$register_code" == "200" ]] || fail "Signup failed with status $register_code: $(cat /tmp/signup.txt)"

log "Signing in test user to obtain JWT"
login_code=$(curl -s -o /tmp/signin.json -w "%{http_code}" \
  -X POST "$GATEWAY_URL/signin" \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"$TEST_USER\",\"password\":\"$TEST_PASS\"}")
[[ "$login_code" == "200" ]] || fail "Signin failed with status $login_code: $(cat /tmp/signin.json)"
TOKEN=$(extract_json_field /tmp/signin.json token)
[[ -n "$TOKEN" && "$TOKEN" != "None" ]] || fail "JWT token was not returned by signin"

log "Verifying JWT enforcement"
unauth_code=$(curl -s -o /tmp/unauth.txt -w "%{http_code}" "$GATEWAY_URL/cart/$TEST_USER")
[[ "$unauth_code" == "401" ]] || fail "Expected 401 without JWT for protected endpoint, got $unauth_code"

auth_code=$(curl -s -o /tmp/auth_cart.json -w "%{http_code}" \
  -H "Authorization: Bearer $TOKEN" \
  "$GATEWAY_URL/cart/$TEST_USER")
[[ "$auth_code" == "200" ]] || fail "Expected 200 with JWT for /cart/{username}, got $auth_code"

log "Waiting for Kafka-driven notification processing"
sleep 5
curl -fsS "$NOTIFICATION_URL/notifications/processed-events" -o /tmp/processed_after.json
after_registered=$(count_events /tmp/processed_after.json USER_REGISTERED)
after_login=$(count_events /tmp/processed_after.json USER_LOGGED_IN)

(( after_registered > before_registered )) || fail "USER_REGISTERED event not observed in notification service"
(( after_login > before_login )) || fail "USER_LOGGED_IN event not observed in notification service"

if command -v docker >/dev/null 2>&1; then
  log "Checking Kafka topics via docker (best-effort)"
  docker exec ecom-kafka kafka-topics --bootstrap-server localhost:9092 --list | grep -E "USER_REGISTERED|USER_LOGGED_IN" >/dev/null \
    || fail "Expected Kafka topics USER_REGISTERED/USER_LOGGED_IN not found"
fi

log "All integration checks passed successfully"
