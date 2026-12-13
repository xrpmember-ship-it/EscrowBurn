#!/usr/bin/env bash
# Runs a command inside a private network namespace in which every validator's loopback address
# (127.0.1.N) is a real address of its own. Needs no root: it uses an unprivileged user namespace.
#
# Usage: in_netns.sh <command> [args...]      for example: in_netns.sh bash run_35.sh results.json
#
# Why: without this, every connection between two validators on one machine leaves from
# 127.0.0.1, so a server sees all its peers at one IP address and tells them apart by port only.
# xrpld's peer finder looks up a new outgoing connection's local address-and-port among its
# peers' remote address-and-ports to detect a connection to itself. When all of them share one
# IP address, the port the system picks for a new connection can equal the port an existing peer
# connected from, which the peer finder takes for a self-connection; a build with assertions
# enabled then aborts ("onConnected : local and remote endpoints do match"). On a real network
# every peer has its own IP address and this cannot happen.
#
# With the addresses added below, a connection to 127.0.1.M leaves from 127.0.1.M, so on
# validator N the peers that dialled in appear at 127.0.1.N and the peers it dialled at their
# own addresses. The two can no longer collide.
#
# To look at the network from another shell, enter the namespace of any running validator:
#   nsenter --preserve-credentials -U -n -t "$(pgrep -f xrpld.cfg | head -1)" bash net.sh status
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: in_netns.sh <command> [args...]"; exit 2; }
exec unshare --user --map-root-user --net bash -c '
  ip link set lo up
  for n in $(seq 1 250); do ip addr add 127.0.1.$n/32 dev lo; done
  exec "$@"' in_netns "$@"
