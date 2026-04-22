#!/usr/bin/env bash
set -euo pipefail

CONFIG="/etc/macvlan-host-bridge/config"
source "$CONFIG"

usage() {
  echo "Usage: $0 {create|destroy}"
}

create() {
  ip link add "$MACVLAN_IF" link "$PARENT_IF" type macvlan mode bridge || true
  ip addr add "$HOST_IP" dev "$MACVLAN_IF" || true
  ip link set "$MACVLAN_IF" up

  ip link add name "$BRIDGE_IF" type bridge || true
  ip link set "$MACVLAN_IF" master "$BRIDGE_IF"
  ip link set "$BRIDGE_IF" up

  ip route add "$SUBNET" dev "$BRIDGE_IF" || true
}

destroy() {
  ip route del "$SUBNET" dev "$BRIDGE_IF" || true
  ip link set "$MACVLAN_IF" nomaster || true
  ip link del "$BRIDGE_IF" || true
  ip link del "$MACVLAN_IF" || true
}

case "${1:-}" in
  create) create ;;
  destroy) destroy ;;
  *) usage ; exit 1 ;;
esac