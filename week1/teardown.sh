#!/usr/bin/env bash
set -e

ip netns del ns1 2>/dev/null || true
ip netns del router 2>/dev/null || true
ip netns del ns2 2>/dev/null || true
