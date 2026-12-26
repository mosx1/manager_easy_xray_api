from __future__ import annotations

import base64
import json
from typing import Any, Final


INCY_ROUTING_DEEP_LINK_PREFIX: Final = "incy://routing/onadd/"

# Increase LastUpdated when changing the profile so INCY refreshes an existing
# profile with the same name.
INCY_ROUTING_PROFILE: Final[dict[str, Any]] = {
    "DirectSites": [
        "geosite:vk",
        "geosite:kinopoisk",
        "geosite:aviasales",
        "geosite:drweb",
        "geosite:wildberries",
        "geosite:rutube",
        "geosite:ozon",
        "geosite:wink",
        "geosite:2gis",
        "geosite:kaspersky",
        "geosite:ok",
        "geosite:yandex",
        "geosite:okko",
        "geosite:avito",
        "geosite:mosmetro",
        "geosite:dzen",
        "geosite:mailru",
        "geosite:mailru-group",
        "geosite:category-travel-ru",
        "geosite:x5",
        "geosite:category-gov-ru",
        "geosite:category-entertainment-ru",
        "geosite:category-retail-ru",
        "geosite:category-medicine-ru",
        "geosite:category-media-ru",
        "geosite:category-ecommerce-ru",
        "geosite:category-ru",
        "geosite:category-bank-ru",
    ],
    "DomesticDNSDomain": "https://dns.google/dns-query",
    "LastUpdated": "0",
    "FakeDNS": "true",
    "ProxyIp": [],
    "DnsHosts": {
        "dns.google": "8.8.8.8",
        "cloudflare-dns.com": "1.1.1.1",
    },
    "ProxySites": [],
    "DomainStrategy": "IPIfNonMatch",
    "RemoteDNSType": "DoU",
    "RemoteDNSIP": "1.1.1.1",
    "DomesticDNSIP": "1.0.0.1",
    "RouteOrder": "block-direct-proxy",
    "UseChunkFiles": "true",
    "Geositeurl": (
        "https://github.com/kepler103b/geo-for-ru-only/"
        "releases/download/latest/geosite.dat"
    ),
    "DomesticDNSType": "DoU",
    "BlockIp": [],
    "Name": "RU Routing",
    "GlobalProxy": "true",
    "RemoteDNSDomain": "https://cloudflare-dns.com/dns-query",
    "Geoipurl": (
        "https://github.com/kepler103b/geo-for-ru-only/"
        "releases/download/latest/geoip.dat"
    ),
    "DirectIp": [
        "10.0.0.0/8",
        "100.64.0.0/10",
        "172.16.0.0/12",
        "192.168.0.0/16",
        "169.254.0.0/16",
        "224.0.0.0/4",
        "255.255.255.255",
        "geoip:ru",
        "geoip:private",
    ],
    "BlockSites": [],
}


def getIncyRoutingHeader() -> str:
    """Return an INCY deeplink containing the Base64 routing profile."""

    profileJson = json.dumps(
        INCY_ROUTING_PROFILE,
        ensure_ascii=False,
        separators=(",", ":"),
    )
    encodedProfile = base64.b64encode(profileJson.encode("utf-8")).decode("ascii")
    return f"{INCY_ROUTING_DEEP_LINK_PREFIX}{encodedProfile}"
