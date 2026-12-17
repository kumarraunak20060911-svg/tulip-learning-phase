from pathlib import Path
from count_esp_spi import count_esp_by_spi

SAMPLE_PCAP = Path(__file__).resolve().parent.parent / "captures" / "ikev2_tunnel.pcap"


def test_esp_spi_counts_match_capture():
    counts = count_esp_by_spi(str(SAMPLE_PCAP))
    assert len(counts) >= 2, "Expected at least two SPIs (inbound and outbound)"
    assert all(spi.startswith("0x") and len(spi) == 10 for spi in counts)
    assert sum(counts.values()) >= 10, "Expected at least 10 ESP packets from 5 pings"
