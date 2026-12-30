{ self, ... }:
{
  flake.modules.nixos.applications-browser-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny.browser;
      enabledWebapps = lib.filterAttrs (_: app: app.enable) config.ojuny.obunny.webapps;
      haveEnabledWebapps =
        cfg.enable && config.ojuny.obunny.webappsEnable && enabledWebapps != { };
      webappUrls = map (app: app.url) (lib.attrValues enabledWebapps);

      policy = import ../../../packages/browser-policy.nix { inherit lib; };
      compiled = policy.compile {
        explicitAllow = cfg.allow;
        deny = cfg.deny;
        webappUrls = if haveEnabledWebapps then webappUrls else [ ];
      };

      firefoxNeeded = cfg.enable && cfg.default == "firefox";
      chromiumNeeded = cfg.enable && (cfg.default == "chromium" || haveEnabledWebapps);

      firefoxHardening = {
        DisableTelemetry = true;
        DisableFirefoxStudies = true;
        DisableFirefoxAccounts = true;
        DisableFormHistory = true;
        DisableFirefoxScreenshots = true;
        PasswordManagerEnabled = false;
        OfferToSaveLogins = false;
        AutofillAddressEnabled = false;
        AutofillCreditCardEnabled = false;
        SearchSuggestEnabled = false;
        DisablePocket = true;
        EnableTrackingProtection = {
          Category = "strict";
          Locked = true;
        };
        Cookies = {
          Behavior = "reject-tracker-and-partition-foreign";
          Locked = true;
        };
        FirefoxHome = {
          SponsoredTopSites = false;
          SponsoredPocket = false;
          SponsoredStories = false;
          Pocket = false;
          Stories = false;
          Snippets = false;
          Locked = true;
        };
        UserMessaging = {
          ExtensionRecommendations = false;
          FeatureRecommendations = false;
          UrlbarInterventions = false;
          SkipOnboarding = true;
          MoreFromMozilla = false;
          FirefoxLabs = false;
          Locked = true;
        };
        SearchEngines = {
          Default = "DuckDuckGo Safe";
          PreventInstalls = true;
          Add = [
            {
              Name = "DuckDuckGo Safe";
              URLTemplate = "https://duckduckgo.com/?q={searchTerms}&kp=1";
              Method = "GET";
              Alias = "ddg";
            }
          ];
        };
        ExtensionSettings = {
          "*" = {
            installation_mode = "blocked";
          };
          "uBlock0@raymondhill.net" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/uBlock0@raymondhill.net/latest.xpi";
          };
        };
        DNSOverHTTPS = {
          Enabled = false;
          Locked = true;
          Fallback = false;
        };
        Proxy = {
          Mode = "system";
          Locked = true;
        };
        HttpsOnlyMode = "force_enabled";
        NetworkPrediction = false;
        BlockAboutConfig = true;
        DisableDeveloperTools = true;
        SanitizeOnShutdown = true;
        OverrideFirstRunPage = "";
        OverridePostUpdatePage = "";
        NoDefaultBookmarks = true;
        DisableDefaultBrowserAgent = true;
        DontCheckDefaultBrowser = true;
        Permissions = {
          Camera = {
            BlockNewRequests = true;
            Locked = true;
          };
          Microphone = {
            BlockNewRequests = true;
            Locked = true;
          };
          Location = {
            BlockNewRequests = true;
            Locked = true;
          };
          Notifications = {
            BlockNewRequests = true;
            Locked = true;
          };
          ScreenShare = {
            BlockNewRequests = true;
            Locked = true;
          };
          Autoplay = {
            Default = "block-audio-video";
            Locked = true;
          };
        };
      };

      chromiumHardening = {
        MetricsReportingEnabled = false;
        FeedbackSurveysEnabled = false;
        PromotionsEnabled = false;
        SyncDisabled = true;
        BrowserSignin = 0;
        SearchSuggestEnabled = false;
        BackgroundModeEnabled = false;
        SpellCheckServiceEnabled = false;
        TranslateEnabled = false;
        PasswordManagerEnabled = false;
        IncognitoModeAvailability = 1;
        DeveloperToolsAvailability = 2;
        HttpsOnlyMode = "force_enabled";
        SafeBrowsingEnabled = true;
        SafeBrowsingProtectionLevel = 1;
        AdsSettingForIntrusiveAdsSites = 2;
        BlockThirdPartyCookies = true;
        DefaultCookiesSetting = 4;
        DefaultNotificationsSetting = 2;
        DefaultGeolocationSetting = 2;
        DefaultPopupsSetting = 2;
        DefaultSensorsSetting = 2;
        DefaultAutomaticDownloadsSetting = 2;
        PrivacySandboxAdTopicsEnabled = false;
        PrivacySandboxSiteEnabledAdsEnabled = false;
        PrivacySandboxAdMeasurementEnabled = false;
        PrivacySandboxPromptEnabled = false;
        DefaultSearchProviderEnabled = true;
        DefaultSearchProviderName = "DuckDuckGo Safe";
        DefaultSearchProviderSearchURL = "https://duckduckgo.com/?q={searchTerms}&kp=1";
        DefaultSearchProviderContextMenuAccessAllowed = false;
        ExtensionInstallForcelist = [ "ddkjiahejlhfcafbddmgiahcphecmpfh" ];
        ExtensionInstallBlocklist = [ "*" ];
        DnsOverHttpsMode = "off";
        BuiltInDnsClientEnabled = false;
        DnsPrefetchingEnabled = false;
        NetworkPredictionOptions = 2;
        DNSInterceptionChecksEnabled = false;
        ProxyMode = "system";
      };

      browserDesktop =
        if cfg.default == "chromium" then "chromium.desktop" else "firefox-esr.desktop";

      blockySettings = {
        ports.dns = [ "127.0.0.1:53" "[::1]:53" ];
        upstreams.groups.default = [ "https://dns.quad9.net/dns-query" ];
        bootstrapDns = [
          {
            upstream = "https://dns.quad9.net/dns-query";
            ips = [ "9.9.9.9" "149.112.112.112" ];
          }
        ];
        blocking = {
          denylists.ads = [
            "https://adguardteam.github.io/AdGuardSDNSFilter/Filters/filter.txt"
          ];
          denylists.family = [ "https://nsfw.oisd.nl/" ];
          clientGroupsBlock.default = [ "ads" "family" ];
          blockType = "zeroIp";
        };
        queryLog.type = "none";
        log.level = "warn";
        log.privacy = true;
      };
    in
    {
      config = {
        programs.firefox.enable = firefoxNeeded;
        programs.firefox.package = lib.mkIf firefoxNeeded pkgs.firefox-esr;
        programs.firefox.policies = lib.mkIf firefoxNeeded (
          firefoxHardening
          // lib.optionalAttrs (compiled.firefox ? WebsiteFilter) {
            inherit (compiled.firefox) WebsiteFilter;
          }
        );

        programs.chromium.enable = lib.mkDefault chromiumNeeded;
        programs.chromium.extraOpts = lib.mkIf cfg.enable (chromiumHardening // compiled.chromium);

        environment.systemPackages = lib.optional (cfg.enable && cfg.default == "chromium") pkgs.chromium;

        xdg.mime.enable = lib.mkIf cfg.enable true;
        xdg.mime.defaultApplications = lib.mkIf cfg.enable {
          "text/html" = browserDesktop;
          "x-scheme-handler/http" = browserDesktop;
          "x-scheme-handler/https" = browserDesktop;
        };

        services.blocky = lib.mkIf (cfg.enable && cfg.dnsFilter) {
          enable = true;
          settings = blockySettings;
        };
        networking.resolvconf.useLocalResolver = lib.mkIf (cfg.enable && cfg.dnsFilter) true;
        networking.networkmanager.dns = lib.mkIf (cfg.enable && cfg.dnsFilter) "none";
      };
    };
}
