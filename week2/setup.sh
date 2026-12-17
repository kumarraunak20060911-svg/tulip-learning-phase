#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# --- Week 1 network setup ---
ip netns add ns1
ip netns add router
ip netns add ns2

ip link add veth1 type veth peer name veth-r1
ip link add veth2 type veth peer name veth-r2

ip link set veth1 netns ns1
ip link set veth-r1 netns router
ip link set veth-r2 netns router
ip link set veth2 netns ns2

ip netns exec ns1 ip addr add 10.0.1.2/24 dev veth1
ip netns exec router ip addr add 10.0.1.1/24 dev veth-r1
ip netns exec router ip addr add 10.0.2.1/24 dev veth-r2
ip netns exec ns2 ip addr add 10.0.2.2/24 dev veth2

ip netns exec ns1 ip link set lo up
ip netns exec ns1 ip link set veth1 up
ip netns exec router ip link set lo up
ip netns exec router ip link set veth-r1 up
ip netns exec router ip link set veth-r2 up
ip netns exec ns2 ip link set lo up
ip netns exec ns2 ip link set veth2 up

ip netns exec router sysctl -w net.ipv4.ip_forward=1 >/dev/null

ip netns exec ns1 ip route add default via 10.0.1.1
ip netns exec ns2 ip route add default via 10.0.2.1

ip netns exec ns1 ping -c 3 10.0.2.2

# --- Week 2: Start charon-systemd in ns1 and ns2 ---
mkdir -p /run/strongswan-ns1 /run/strongswan-ns2 /var/log/strongswan-ns1 /var/log/strongswan-ns2

ip netns exec ns1 env STRONGSWAN_CONF="$SCRIPT_DIR/configs/ns1/strongswan.conf" \
  /usr/sbin/charon-systemd > /var/log/strongswan-ns1/stdout.log 2>&1 &
echo $! > /run/strongswan-ns1/charon.pid

ip netns exec ns2 env STRONGSWAN_CONF="$SCRIPT_DIR/configs/ns2/strongswan.conf" \
  /usr/sbin/charon-systemd > /var/log/strongswan-ns2/stdout.log 2>&1 &
echo $! > /run/strongswan-ns2/charon.pid

sleep 2
echo "Network and strongSwan daemons are up."
