# Browser policy

The Browser page selects Chromium by default or hardened Firefox ESR and owns
one shared allow and deny policy. Both lists accept URLs, IPs and wildcard
patterns. The policy is compiled once in `packages/browser-policy.nix` and
applied to the child browser and to generated web apps. The parent account
additionally has regular Firefox in its user profile, which is not governed by
the shared child URL policy.

## Policy modes

- An empty explicit allow list leaves the browser in blocklist mode: only deny
  entries are blocked.
- A non-empty explicit allow list activates default-deny mode. Chromium emits
  `URLBlocklist = [ "*" ]` with `URLAllowlist`; Firefox emits
  `WebsiteFilter.Block = [ "<all_urls>" ]` with `WebsiteFilter.Exceptions`.
- Enabled web app URLs are automatically added to the effective allow list.
  They do not activate default-deny mode on their own.
- Overlap between explicit allow and deny entries fails evaluation. An enabled
  web app URL that matches a deny entry also fails evaluation.
- Emitted allow and deny lists are capped at 1000 entries.

## Browser hardening

Firefox means Firefox ESR through `programs.firefox`, with telemetry, studies,
accounts, form history, sponsored content, suggestion services and DoH disabled,
strict tracking protection, cookie restrictions, locked permissions, safe search
through DuckDuckGo `kp=1`, and uBlock Origin force-installed while other
extensions are blocked.

Chromium uses the NixOS policy module with telemetry, sync, sign-in,
suggestions, password manager, developer tools and Privacy Sandbox features
disabled, Safe Browsing Standard, session-only cookies, uBlock Origin Lite
force-installed, no DoH and the system resolver.

When `ojuny.obunny.browser.dnsFilter` is enabled, local Blocky filtering binds
to loopback with ad and family denylists, disabled query logging, and local
resolver wiring.

Web apps use upstream `chromium-webapps` in Chromium app mode and inherit the
system Chromium policy. The browser desktop entry and MIME handlers use
`firefox-esr.desktop` for Firefox ESR and `chromium.desktop` for Chromium.
