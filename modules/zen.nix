{ zen-browser, username, ... }:
{
  home-manager.users.${username} = {
    imports = [ zen-browser.homeModules.beta ];

    # Required for the mimeapps.list handler associations that
    # `setAsDefaultBrowser` declares to actually be written out
    xdg.mimeApps.enable = true;

    programs.zen-browser = {
      enable = true;
      setAsDefaultBrowser = true;
      policies = {
        DontCheckDefaultBrowser = true;
        DisableTelemetry = true;
        DisableFirefoxStudies = true;
        DisablePocket = true;
        Permissions.Notifications.BlockNewRequests = true;
        # Passwords are handled by Proton Pass
        PasswordManagerEnabled = false;
        OfferToSaveLogins = false;
        ExtensionSettings =
          let
            fromAddons = slug: {
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
              installation_mode = "force_installed";
            };
          in
          {
            "uBlock0@raymondhill.net" = fromAddons "ublock-origin";
            "sponsorBlocker@ajay.app" = fromAddons "sponsorblock";
            "78272b6fa58f4a1abaac99321d503a20@proton.me" = fromAddons "proton-pass";
          };
      };
      profiles.default = {
        settings = {
          # Skip the onboarding flow
          "zen.welcome-screen.seen" = true;
          "browser.aboutwelcome.enabled" = false;
          # Translation stays available from the menu
          "browser.translations.automaticallyPopup" = false;
          "browser.translations.alwaysTranslateLanguages" = "";
          "signon.autofillForms" = false;
          # Form filling is handled by Proton Pass
          "extensions.formautofill.addresses.enabled" = false;
          "extensions.formautofill.creditCards.enabled" = false;
          # Tracking
          "privacy.globalprivacycontrol.enabled" = true;
          "cookiebanners.service.mode" = 1;
          "browser.urlbar.suggest.quicksuggest.sponsored" = false;
          # Apply zoom level globally instead of per-site
          "browser.zoom.siteSpecific" = false;
        };
        search = {
          force = true;
          default = "startpage";
          privateDefault = "startpage";
          engines.startpage = {
            name = "Startpage";
            urls = [{ template = "https://www.startpage.com/sp/search?query={searchTerms}"; }];
            iconMapObj."16" = "https://www.startpage.com/favicon.ico";
            definedAliases = [ "@sp" ];
          };
        };
      };
    };
  };
}
