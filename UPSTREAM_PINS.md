# EBO Air 2 engine pins

- Base: `Playcolors-co/ha-enabot`, tag `v0.26.100`, commit
  `501bd8126f055bdf1c95af127ef6f7647005a85a`.
- MCP extension source: `crimsonnoah/ebo-air2-mcp-guide`, commit
  `b2a0feb9a0e8fd755176f381de1d9c87962b7519`.
- Applied extension: `patches/ebo_mcp.py` from the guide, installed over
  `ebo/ebo_mcp.py` by the guide's installer and syntax-checked in this tree.

The bridge remains the sole owner of the Agora/RTC session. The extension's
Streamable HTTP server is a thin proxy over that bridge's local API; it does
not open a second robot session or encode TUTK/MAVLink movement frames.
