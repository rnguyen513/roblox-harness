# Third-party components

The MIT license applies to the framework's code. The source release includes
its small demo and remote-counter example; `games/` and generated assets are
excluded. Roblox Studio, accounts, and assets remain subject to Roblox's own
terms. Studio binaries and authenticated state are not included in the source
release; the Docker build downloads Studio directly from Roblox.

The runtime also downloads Ubuntu packages, VinegarHQ Kombucha (Wine), Rojo,
noVNC, Mozilla Firefox ESR, Microsoft Edge WebView2, and the Python dependencies listed in `scripts/requirements.lock`.
Their respective upstream licenses and notices apply independently of this
repository. Source links:

- https://github.com/vinegarhq/kombucha
- https://www.winehq.org/
- https://github.com/rojo-rbx/rojo
- https://github.com/novnc/noVNC
- https://github.com/novnc/websockify
- https://github.com/modelcontextprotocol/python-sdk
- https://www.mozilla.org/firefox/enterprise/

This repository's release workflow packages source only. Publishing a combined
runtime image requires reviewing the bundled components' redistribution and
source-provision requirements separately.

WebView2 is downloaded from Microsoft's distribution API and installed into
the user's prefix for Studio's sign-in browser. Its pinned SHA-256 is checked
before installation. The API uses Microsoft's Root Certificate Authority 2011;
`container/microsoft-root-2011.pem` supplies that root for this API request only
and does not change the system trust store. The setup follows Vinegar's
WebView2 configuration (https://github.com/vinegarhq/vinegar). WebView2 remains
subject to Microsoft's runtime terms.
