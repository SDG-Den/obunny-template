# Browser policy

The Browser page selects Firefox or Chromium and owns one shared allow and deny
policy. Both lists accept URLs, IP addresses and wildcard patterns. The same
policy is applied to the browser and to the generated web apps:

- Chromium receives `/etc/chromium/policies/managed/obunny.json` with
  `URLAllowlist` and `URLBlocklist`.
- Firefox receives the `WebsiteFilter` policy with `Exceptions` and `Block`.
- Web apps are generated as desktop entries that run the selected browser in
  app mode, so they inherit the same policy.

The Web apps page is an attribute set of enabled apps with a name and URL. The
generated package provides one wrapper and desktop entry per enabled app and
the app drawer adds them when enabled.
