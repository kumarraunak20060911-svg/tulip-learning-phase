#!/usr/bin/env bash
set -e

# Stop strongSwan instances
for ns in ns1 ns2; do
  if [ -f "/run/strongswan-${ns}/charon.pid" ]; then
    kill "$(cat /run/strongswan-${ns}/charon.pid)" 2>/dev/null || true
    rm -f "/run/strongswan-${ns}/charon.pid" "/run/strongswan-${ns}/charon.vici"
  fi
done

# Remove any leftover tc netem rules
ip netns exec router tc qdisc del dev veth-r1 root 2>/dev/null || true

# Remove Week 1 namespaces
ip netns del ns1 2>/dev/null || true
ip netns del router 2>/dev/null || true
ip netns del ns2 2>/dev/null || true

echo "strongSwan stopped and namespaces deleted."
