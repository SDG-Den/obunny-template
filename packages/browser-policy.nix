{ lib }:
let
  inherit (builtins) match;
  inherit (lib) trim hasPrefix hasSuffix splitString concatStringsSep elem filter length unique;

  fail = message: throw ("ojuny.obunny.browser: " + message);

  isValidHostname = host:
    host != ""
    && match "([A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?)(\\.[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?)*" host != null;

  isValidIPv4 = host:
    let
      parts = splitString "." host;
      validOctet = part:
        match "[0-9]+" part != null
        && builtins.fromJSON part <= 255;
    in
    length parts == 4 && lib.all validOctet parts;

  normalize = input:
    let
      raw = trim input;
      parsedScheme =
        if raw == "*" || raw == "<all_urls>" then null
        else match "([^:]+)://(.*)" raw;
      scheme =
        if raw == "*" || raw == "<all_urls>" then "any"
        else if parsedScheme == null then "*"
        else builtins.elemAt parsedScheme 0;
      rest =
        if raw == "*" || raw == "<all_urls>" then ""
        else if parsedScheme == null then raw
        else builtins.elemAt parsedScheme 1;
      parts = splitString "/" rest;
      hostPart = builtins.head parts;
      tail = builtins.tail parts;
      pathRaw =
        if tail == [ ] then ""
        else "/" + concatStringsSep "/" tail;
      path =
        let
          p =
            if pathRaw == "" then "/"
            else if hasSuffix "*" pathRaw then builtins.substring 0 (builtins.stringLength pathRaw - 1) pathRaw
            else pathRaw;
        in
        p;
      schemes =
        if scheme == "any" then [ "http" "https" ]
        else if scheme == "*" then [ "http" "https" ]
        else if elem scheme [ "http" "https" ] then [ scheme ]
        else fail "invalid pattern '${raw}': unsupported scheme '${scheme}'";
    in
    if raw == "" then
      fail "empty pattern"
    else if raw == "*" || raw == "<all_urls>" then
      {
        any = true;
        schemes = [ "http" "https" ];
        host = "";
        hostMatch = "any";
        path = "/";
      }
    else if pathRaw != "" && !(hasPrefix "/" pathRaw) then
      fail "invalid pattern '${raw}': path must start with /"
    else if builtins.match ".*[?#].*" pathRaw != null then
      fail "invalid pattern '${raw}': query and fragment are not supported"
    else if path != "/" && builtins.match ".*\\*.*" path != null then
      fail "invalid pattern '${raw}': internal path wildcards are not supported"
    else if builtins.match ".*:[0-9]+.*" hostPart != null then
      fail "invalid pattern '${raw}': explicit ports are not supported"
    else if match ".*:.*" hostPart != null then
      fail "invalid pattern '${raw}': IPv6 literals are not supported"
    else
      let
        host =
          if hostPart == "*" then
            { host = ""; hostMatch = "any"; }
          else if hasPrefix "*." hostPart then
            let base = builtins.substring 2 (builtins.stringLength hostPart - 2) hostPart; in
            if isValidHostname base then { host = base; hostMatch = "domain"; }
            else fail "invalid pattern '${raw}': invalid host"
          else if hasPrefix "." hostPart then
            let base = builtins.substring 1 (builtins.stringLength hostPart - 1) hostPart; in
            if isValidHostname base then { host = base; hostMatch = "exact"; }
            else fail "invalid pattern '${raw}': invalid host"
          else if builtins.match ".*\\*.*" hostPart != null then
            fail "invalid pattern '${raw}': invalid host wildcard"
          else if isValidIPv4 hostPart then
            { host = hostPart; hostMatch = "ip"; }
          else if isValidHostname hostPart then
            { host = hostPart; hostMatch = "domain"; }
          else
            fail "invalid pattern '${raw}': invalid host '${hostPart}'";
      in
      {
        any = false;
        inherit schemes;
        inherit (host) host hostMatch;
        inherit path;
      };

  key = rule: builtins.toJSON rule;

  toChromium = rule:
    if rule.any then
      [ "*" ]
    else
      map (
        scheme:
        let
          pathPart = if rule.path == "/" then "" else rule.path;
          hostPart =
            if rule.hostMatch == "any" then "*"
            else if rule.hostMatch == "exact" then "." + rule.host
            else rule.host;
        in
        "${scheme}://${hostPart}${pathPart}"
      ) rule.schemes;

  toFirefox = rule:
    if rule.any then
      [ "<all_urls>" ]
    else
      map (
        scheme:
        let
          hostPart =
            if rule.hostMatch == "any" then "*"
            else if rule.hostMatch == "domain" then "*." + rule.host
            else rule.host;
          pathPart = if rule.path == "/" then "/*" else rule.path + "*";
        in
        "${scheme}://${hostPart}${pathPart}"
      ) rule.schemes;

  hostOverlaps = a: b:
    if a.hostMatch == "any" || b.hostMatch == "any" then true
    else if a.host == b.host then true
    else if a.hostMatch == "domain" && b.hostMatch == "domain" then
      hasSuffix ".${b.host}" a.host || hasSuffix ".${a.host}" b.host
    else if a.hostMatch == "domain" && b.hostMatch == "exact" then
      a.host == b.host || hasSuffix ".${a.host}" b.host
    else if a.hostMatch == "exact" && b.hostMatch == "domain" then
      a.host == b.host || hasSuffix ".${b.host}" a.host
    else
      false;

  overlaps = a: b:
    lib.any (scheme: elem scheme b.schemes) a.schemes
    && hostOverlaps a b
    && (hasPrefix a.path b.path || hasPrefix b.path a.path);

  compile =
    { explicitAllow ? [ ], deny ? [ ], webappUrls ? [ ] }:
    let
      explicitAllowRules = map normalize explicitAllow;
      denyRules = map normalize deny;
      webappRules = map (
        url:
        if !(hasPrefix "http://" url || hasPrefix "https://" url) then
          fail "webapp URL '${url}' must be an absolute http or https URL"
        else
          normalize url
      ) webappUrls;

      allowDenyOverlaps = lib.any (
        allowRule: lib.any (denyRule: overlaps allowRule denyRule) denyRules
      ) explicitAllowRules;
      webappDenyOverlaps = lib.any (
        webRule: lib.any (denyRule: overlaps webRule denyRule) denyRules
      ) webappRules;

      defaultDeny = explicitAllow != [ ];
      effectiveAllow = unique (map key (explicitAllowRules ++ webappRules));
      effectiveAllowRules = map builtins.fromJSON effectiveAllow;

      chromiumAllow = lib.concatMap toChromium effectiveAllowRules;
      chromiumDeny = lib.concatMap toChromium denyRules;
      chromiumBlock = (if defaultDeny then [ "*" ] else [ ]) ++ chromiumDeny;

      firefoxExceptions = lib.concatMap toFirefox effectiveAllowRules;
      firefoxDeny = lib.concatMap toFirefox denyRules;
      firefoxBlock = (if defaultDeny then [ "<all_urls>" ] else [ ]) ++ firefoxDeny;

      checkLimit = name: values:
        if length values > 1000 then fail "${name} exceeds the 1000 entry limit"
        else values;
    in
    if allowDenyOverlaps then
      fail "an allow entry overlaps a deny entry"
    else if webappDenyOverlaps then
      fail "an enabled webapp URL matches a deny entry"
    else
      {
        inherit defaultDeny;
        effectiveAllow = effectiveAllowRules;
        chromium =
          (lib.optionalAttrs (chromiumAllow != [ ]) {
            URLAllowlist = checkLimit "URLAllowlist" chromiumAllow;
          })
          // (lib.optionalAttrs (chromiumBlock != [ ]) {
            URLBlocklist = checkLimit "URLBlocklist" chromiumBlock;
          });
        firefox =
          lib.optionalAttrs (firefoxExceptions != [ ] || firefoxBlock != [ ]) {
            WebsiteFilter =
              (lib.optionalAttrs (firefoxBlock != [ ]) {
                Block = checkLimit "WebsiteFilter.Block" firefoxBlock;
              })
              // (lib.optionalAttrs (firefoxExceptions != [ ]) {
                Exceptions = checkLimit "WebsiteFilter.Exceptions" firefoxExceptions;
              });
          };
        hasRules = chromiumAllow != [ ] || chromiumBlock != [ ] || firefoxExceptions != [ ] || firefoxBlock != [ ];
      };
in
{
  inherit normalize compile overlaps;
}
