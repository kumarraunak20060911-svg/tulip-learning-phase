# Objective

Build a working **IKEv2 site-to-site IPsec tunnel** with **strongSwan (`swanctl` / `charon-systemd`)** across the Week 1 Linux network namespace topology (`ns1` — `router` — `ns2`), intentionally break it with mismatched proposals, trigger and capture a **`CREATE_CHILD_SA` rekey**, extract **ESP SPIs** with `tshark`, write a **Scapy + pytest** packet counter, simulate **200 ms delay and 10% packet loss** with `tc netem`, and automate strongSwan startup/shutdown inside `setup.sh` and `teardown.sh`.

---

## Steps / Implementation

1. **Topology & Isolated strongSwan Daemons (`setup.sh` / `teardown.sh`)**
   Reused the Week 1 namespaces (`ns1`: `10.0.1.2/24`, `router`: `10.0.1.1/24` & `10.0.2.1/24`, `ns2`: `10.0.2.2/24`). Launched separate `charon-systemd` instances using per-namespace `strongswan.conf` files (`STRONGSWAN_CONF=...`) with isolated VICI sockets:
   - `/run/strongswan-ns1/charon.vici` & `/var/log/strongswan-ns1/charon.log`
   - `/run/strongswan-ns2/charon.vici` & `/var/log/strongswan-ns2/charon.log`

2. **IKEv2 Tunnel with PSK (`swanctl.conf`)**
   Configured `configs/ns1/swanctl.conf` and `configs/ns2/swanctl.conf` with `aes256-sha256-modp2048` and a shared PSK. Loaded both with `swanctl --load-all`, verified with `swanctl --list-sas`, captured on `router` (`captures/ikev2_tunnel.pcap`), and pinged `10.0.2.2` from `ns1`.

3. **Proposal Mismatch Failure Test**
   Changed `ns1`'s proposal to `aes128-sha1-modp1024` (`configs/ns1/swanctl_bad.conf`), captured `captures/proposal_mismatch.pcap`, and extracted the `NO_PROPOSAL_CHOSEN` error from `charon.log` (`captures/proposal_mismatch_log.txt`).

4. **Short Rekey Time & `CREATE_CHILD_SA`**
   Set `rekey_time = 20s` and `rand_time = 2s` (`configs/ns1/swanctl_rekey.conf`), kept ICMP traffic running for 25 seconds, and captured `captures/rekey.pcap`. Compared `swanctl --list-sas` before and after (`captures/rekey_sas.txt`).

5. **Extract ESP SPIs with `tshark`**
   ```bash
   tshark -r captures/ikev2_tunnel.pcap -Y esp -T fields -e esp.spi | tee captures/esp_spis.txt
