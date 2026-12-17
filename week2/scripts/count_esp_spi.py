#!/usr/bin/env python3
from collections import Counter
import sys
from scapy.all import rdpcap, ESP


def count_esp_by_spi(pcap_path: str) -> dict[str, int]:
    """Read a pcap file and return a dict mapping hex SPI -> ESP packet count."""
    packets = rdpcap(pcap_path)
    counts = Counter()
    for pkt in packets:
        if pkt.haslayer(ESP):
            spi_hex = f"0x{pkt[ESP].spi:08x}"
            counts[spi_hex] += 1
    return dict(counts)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <pcap_file>")
        sys.exit(1)
    for spi, count in count_esp_by_spi(sys.argv[1]).items():
        print(f"{spi}: {count}")
