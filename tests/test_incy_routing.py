import base64
import json
import unittest
from unittest.mock import AsyncMock, patch

from fastapi import Response

from methods.xray.incy_routing import (
    INCY_ROUTING_DEEP_LINK_PREFIX,
    INCY_ROUTING_PROFILE,
    getIncyRoutingHeader,
)
from routers.link import link_conf


class IncyRoutingTests(unittest.IsolatedAsyncioTestCase):
    def test_header_contains_routing_profile(self):
        headerValue = getIncyRoutingHeader()

        self.assertTrue(headerValue.startswith(INCY_ROUTING_DEEP_LINK_PREFIX))
        encodedProfile = headerValue.removeprefix(INCY_ROUTING_DEEP_LINK_PREFIX)
        decodedProfile = json.loads(base64.b64decode(encodedProfile))
        self.assertEqual(decodedProfile, INCY_ROUTING_PROFILE)

    async def test_link_subscription_returns_routing_header(self):
        response = Response()

        with patch(
            "routers.link.create_link",
            new=AsyncMock(return_value='{"outbounds":[]}'),
        ):
            body = await link_conf(userId=42, response=response)

        self.assertEqual(response.headers["routing"], getIncyRoutingHeader())
        self.assertEqual(body, {"link": '{"outbounds":[]}'})


if __name__ == "__main__":
    unittest.main()
