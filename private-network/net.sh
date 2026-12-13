#!/usr/bin/env bash
# Private EscrowBurn test network: N validators on this machine, each a real xrpld process.
# Usage: net.sh bootstrap | start | stop | status | stop-one <n> | start-one <n> [wipe] | usage | clean
#
# Environment:
#   NET         where the network lives            (default ~/xrpburn/net)
#   VALIDATORS  how many validators, at bootstrap  (default 3)
#   TRACKERS    how many more servers that follow the network without validating, at bootstrap
#               (default 0). They are numbered after the validators.
#   MAJORITY    how long an amendment must hold its majority, at bootstrap (default "15 minutes")
#   LOGLEVEL    severity written to each debug.log, at bootstrap (default "debug")
#   LEAN        1 to give each validator few threads and few memory arenas, at bootstrap. Needed to
#               fit dozens of validators on one desktop machine; it changes no protocol behaviour.
#   RULES, LISTED_KEY, EXTRA   passed on to make_ledger.py at start; see there.
#
# A server runs the build in XRPLD unless the file v<n>/binary names another one. Mixed-version
# tests use that to run some servers on a build that does not contain the amendment.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
XRPLD="${XRPLD:-$HOME/xrpburn/rippled/.build/xrpld}"
NET="${NET:-$HOME/xrpburn/net}"
RPC_BASE=5100   # validator N answers JSON-RPC on 5100+N
PEER_BASE=51300 # and talks to its peers on 51300+N
# Each validator dials its four neighbours on either side of a ring, as a stand-in for a real
# network where nobody is connected to everybody. With five validators or fewer that is all of them.
NEIGHBOURS=4
N=$(cat "$NET/count" 2>/dev/null || echo "${VALIDATORS:-3}")
ALL=$(seq 1 "$N")

base_cfg() { # <dir> <rpc-port>
  cat <<EOF
[server]
port_rpc
port_peer

[port_rpc]
port = $2
ip = 127.0.0.1
admin = 127.0.0.1
protocol = http

[node_db]
type = NuDB
path = $1/db/nudb

[database_path]
$1/db

[debug_logfile]
$1/debug.log

[node_size]
tiny

[signing_support]
true

[ssl_verify]
0
EOF
}

wait_rpc() { # <port>
  for _ in $(seq 1 90); do
    curl -s -m 2 -o /dev/null -d '{"method":"server_info"}' "http://127.0.0.1:$1/" && return 0
    sleep 1
  done
  return 1
}

neighbours() { # <n>: the validators that n dials
  for k in $(seq 1 $NEIGHBOURS); do
    for m in $(( ($1 - 1 + k) % N + 1 )) $(( ($1 - 1 - k + N * NEIGHBOURS) % N + 1 )); do
      [ "$m" -ne "$1" ] && echo "$m"
    done
  done | sort -un
}

launch() { # <n> [first]: "first" loads the prepared ledger; otherwise the node syncs from its peers
  local d="$NET/v$1" bin="$XRPLD"
  [ -f "$d/binary" ] && bin=$(cat "$d/binary")
  [ "$(cat "$NET/lean" 2>/dev/null)" = 1 ] && export MALLOC_ARENA_MAX=2
  if [ "${2:-}" = first ]; then
    # --valid: treat the loaded ledger as the network's validated ledger, since no network exists yet.
    nohup "$bin" --conf "$d/xrpld.cfg" --ledgerfile "$NET/ledger.json" --valid --silent >> "$d/stdout.log" 2>&1 &
  else
    nohup "$bin" --conf "$d/xrpld.cfg" --silent >> "$d/stdout.log" 2>&1 &
  fi
}

case "${1:-}" in
bootstrap)
  V="${VALIDATORS:-3}"; N=$((V + ${TRACKERS:-0})); ALL=$(seq 1 "$N")
  rm -rf "$NET"; mkdir -p "$NET/boot/db"; echo "$N" > "$NET/count"; echo "${LEAN:-0}" > "$NET/lean"
  { base_cfg "$NET/boot" $RPC_BASE; printf '\n[port_peer]\nport = %s\nip = 127.0.0.1\nprotocol = peer\n' $PEER_BASE; } > "$NET/boot/xrpld.cfg"
  "$XRPLD" --conf "$NET/boot/xrpld.cfg" -a --start --silent > "$NET/boot/stdout.log" 2>&1 &
  wait_rpc $RPC_BASE || { echo "standalone server did not start"; tail -5 "$NET/boot/stdout.log"; exit 1; }
  python3 "$HERE/bootstrap.py" $RPC_BASE "$NET/bootstrap.json" "$V" || exit 1
  curl -s -o /dev/null -d '{"method":"stop"}' "http://127.0.0.1:$RPC_BASE/"; wait
  { echo "[validators]"; python3 -c "import json;[print(v['public_key']) for v in json.load(open('$NET/bootstrap.json'))['validators']]"; } > "$NET/validators.txt"
  for n in $ALL; do
    d="$NET/v$n"; mkdir -p "$d/db"
    seed=""
    [ "$n" -le "$V" ] && seed=$(python3 -c "import json;print(json.load(open('$NET/bootstrap.json'))['validators'][$((n-1))]['seed'])")
    {
      base_cfg "$d" $((RPC_BASE + n))
      # Each validator listens on its own loopback address, 127.0.1.N. xrpld keeps only one
      # outgoing connection per remote IP address, so validators sharing 127.0.0.1 would end up
      # in a chain instead of a mesh.
      printf '\n[port_peer]\nport = %s\nip = 127.0.1.%s\nprotocol = peer\n' $((PEER_BASE + n)) "$n"
      # No [peer_private]: with it a server refuses incoming peers whose address is not in its
      # fixed list, and connections between loopback addresses all arrive from 127.0.0.1.
      printf '\n[ips_fixed]\n'
      for m in $(neighbours "$n"); do echo "127.0.1.$m $((PEER_BASE + m))"; done
      [ -n "$seed" ] && printf '\n[validation_seed]\n%s\n' "$seed"
      printf '\n[validators_file]\n%s\n\n[amendment_majority_time]\n%s\n' "$NET/validators.txt" "${MAJORITY:-15 minutes}"
      printf '\n[rpc_startup]\n{ "command": "log_level", "severity": "%s" }\n' "${LOGLEVEL:-debug}"
      [ "${LEAN:-0}" = 1 ] && printf '\n[workers]\n2\n\n[io_workers]\n2\n\n[prefetch_workers]\n1\n'
    } > "$d/xrpld.cfg"
  done
  echo "$V validators${TRACKERS:+ and $TRACKERS more server(s)}; validator 1 dials: $(neighbours 1 | tr '\n' ' ')"
  ;;
start)
  # The ledger is built at start time: a server only joins consensus from a ledger that closed
  # within the last minute, and the escrow times in it are relative to now.
  pgrep -f "$NET/v" > /dev/null && { echo "already running; stop first"; exit 1; }
  for n in $ALL; do rm -rf "$NET/v$n/db" "$NET/v$n/debug.log" "$NET/v$n/stdout.log"; mkdir -p "$NET/v$n/db"; done
  # LEDGER_READY=1: the caller has just written ledger.json itself (the randomized network test).
  if [ "${LEDGER_READY:-0}" != 1 ]; then
    python3 "$HERE/make_ledger.py" "$NET/bootstrap.json" "$HERE/mainnet-escrows.json" "$NET/ledger.json" "$NET/manifest.json" || exit 1
  fi
  for n in $ALL; do launch "$n" first; done
  echo "$N validators started"
  for n in $ALL; do wait_rpc $((RPC_BASE + n)) || { echo "validator $n has no RPC"; tail -5 "$NET/v$n/stdout.log"; }; done
  ;;
stop)
  for n in $ALL; do curl -s -m 5 -o /dev/null -d '{"method":"stop"}' "http://127.0.0.1:$((RPC_BASE + n))/" & done; wait
  sleep 5; pgrep -f "$NET/v" > /dev/null && pkill -f "$NET/v"; echo stopped
  ;;
stop-one)
  curl -s -m 5 -o /dev/null -d '{"method":"stop"}' "http://127.0.0.1:$((RPC_BASE + $2))/"
  for _ in $(seq 1 30); do pgrep -f "$NET/v$2/xrpld.cfg" > /dev/null || break; sleep 1; done
  pgrep -f "$NET/v$2/xrpld.cfg" > /dev/null && pkill -f "$NET/v$2/xrpld.cfg"
  echo "validator $2 stopped"
  ;;
start-one)
  # Without "wipe" the node keeps its databases; with it, the node comes back knowing nothing.
  # Either way it starts from no ledger at all and must fetch the network's from its peers.
  [ "${3:-}" = wipe ] && { rm -rf "$NET/v$2/db"; mkdir -p "$NET/v$2/db"; }
  launch "$2"
  wait_rpc $((RPC_BASE + $2)) || { echo "validator $2 has no RPC"; exit 1; }
  echo "validator $2 started${3:+ with empty databases}"
  ;;
status)
  python3 "$HERE/status.py" "${@:2}"
  ;;
usage)
  echo "processes: $(pgrep -fc "$NET/v")"
  ps -eo rss=,pcpu=,nlwp=,args= | grep "[x]rpld.cfg" | awk '{r+=$1; c+=$2; t+=$3; if($1>m)m=$1} END {printf "memory (rss, counts shared pages): %.0f MB in total, %.0f MB largest; cpu since start: %.0f%% of one core in total; threads: %d\n", r/1024, m/1024, c, t}'
  free -m | awk 'NR==2 {printf "machine: %d MB used, %d MB available of %d MB\n", $3, $7, $2}'
  echo "network files: $(du -sh "$NET" | cut -f1); drive C: free $(df --output=avail -BM /mnt/c | tail -1 | tr -d ' ')"
  uptime | sed 's/.*load average/load average/'
  ;;
clean)
  "$0" stop; rm -rf "$NET"
  ;;
*)
  echo "usage: net.sh bootstrap | start | stop | status | stop-one <n> | start-one <n> [wipe] | usage | clean"; exit 2
  ;;
esac
