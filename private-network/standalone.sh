#!/usr/bin/env bash
# One standalone server (no network, ledgers close on request) on a prepared ledger file.
# Usage: standalone.sh start <dir> <xrpld> <ledger.json> <rpc-port>
#        standalone.sh fresh <dir> <xrpld> <rpc-port>      a fresh ledger instead of a file
#        standalone.sh stop <rpc-port>
set -uo pipefail
wait_rpc() {
  for _ in $(seq 1 60); do
    curl -s -m 2 -o /dev/null -d '{"method":"server_info"}' "http://127.0.0.1:$1/" && return 0
    sleep 0.5
  done
  return 1
}
case "${1:-}" in
start|fresh)
  d="$2"; bin="$3"
  if [ "$1" = start ]; then ledger="$4"; port="$5"; else ledger=""; port="$4"; fi
  # A server that used this folder before must be gone before its files are removed.
  for _ in $(seq 1 240); do pgrep -f -- "--conf $d/xrpld.cfg" > /dev/null || break; sleep 0.25; done
  rm -rf "$d"; mkdir -p "$d/db"
  cat > "$d/xrpld.cfg" <<EOF
[server]
port_rpc

[port_rpc]
port = $port
ip = 127.0.0.1
admin = 127.0.0.1
protocol = http

[node_db]
type = NuDB
path = $d/db/nudb

[database_path]
$d/db

[debug_logfile]
$d/debug.log

[node_size]
tiny

[signing_support]
true

[ssl_verify]
0

[rpc_startup]
{ "command": "log_level", "severity": "warning" }
EOF
  if [ -n "$ledger" ]; then
    nohup "$bin" --conf "$d/xrpld.cfg" -a --ledgerfile "$ledger" --silent > "$d/stdout.log" 2>&1 &
  else
    nohup "$bin" --conf "$d/xrpld.cfg" -a --start --silent > "$d/stdout.log" 2>&1 &
  fi
  echo $! > "/tmp/xrpld-standalone-$port.pid"
  wait_rpc "$port" || { echo "standalone server did not start"; tail -5 "$d/stdout.log"; exit 1; }
  ;;
stop)
  curl -s -m 5 -o /dev/null -d '{"method":"stop"}' "http://127.0.0.1:$2/"
  for _ in $(seq 1 40); do curl -s -m 1 -o /dev/null -d '{"method":"ping"}' "http://127.0.0.1:$2/" || break; sleep 0.25; done
  # The server stops answering before it has closed its databases: wait until the process is gone.
  pid=$(cat "/tmp/xrpld-standalone-$2.pid" 2>/dev/null)
  if [ -n "$pid" ]; then
    for _ in $(seq 1 240); do kill -0 "$pid" 2>/dev/null || break; sleep 0.25; done
    kill -0 "$pid" 2>/dev/null && { echo "standalone server $pid did not exit; killing it"; kill -9 "$pid"; }
    rm -f "/tmp/xrpld-standalone-$2.pid"
  fi
  ;;
*)
  echo "usage: standalone.sh start <dir> <xrpld> <ledger.json> <rpc-port> | fresh <dir> <xrpld> <rpc-port> | stop <rpc-port>"; exit 2
  ;;
esac
