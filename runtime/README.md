# EBO Air 2 runtime

`prepare-ebo-env.sh` is the only supported way to create the runtime
`data/options.json`.
It reads the existing private `rola-ebo-options.json` and deliberately refuses
to translate the legacy TUTK/RDT fields. The new engine needs the Enabot HOME
account fields `email`, `password`, `payload_key`, and `sign_key` in that same
private file. The generated options file is ignored and mode `0600`.

The compose file builds this pinned checkout (`platform: linux/amd64`) and
publishes the token-protected Streamable HTTP MCP endpoint on port `8100`.
The engine's one `ebo_bridge.py` process owns the persistent Agora/RTC session;
the MCP module only calls its local API.
