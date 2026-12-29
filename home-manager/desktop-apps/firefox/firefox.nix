{ pkgs, ... }:
let
  ROOT = toString ./.;
in
{
  imports = [
    ./betterfox.nix
  ];

  home.sessionVariables.BROWSER = "firefox";

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
    };
  };

  # Source: https://discourse.nixos.org/t/declare-firefox-extensions-and-settings/36265
  programs.firefox = {
    enable = true;
    configPath = ".mozilla/firefox";
    package = (
      pkgs.wrapFirefox (pkgs.firefox-unwrapped.override {
        pipewireSupport = true;
      }) { }
    );

    profiles = {
      default = {
        id = 0;
        path = "default";
        # source: https://github.com/Jamir-boop/minimalisticfox
        userChrome = builtins.readFile "${ROOT}/userChrome.css";
        userContent = builtins.readFile "${ROOT}/userContent.css";

        # overriding to install eextensions
        extensions = {
          force = true;
        };
      };
    };

    # source: about:policies#documentation
    policies = {
      AppAutoUpdate = true;
      DisableAppUpdate = false;
      DisplayBookmarksToolbar = "never";
      DisablePrivateBrowsing = true;
      DisplayMenuBar = "default-off";
      SearchBar = "unified";
      Preferences = {
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        "browser.ctrlTab.sortByRecentlyUsed" = true;
        # "browser.display.use_document_fonts" = 0; # not default
        "browser.fullscreen.autohide" = false;
        "browser.startup.page" = 3;
        "font.name.monospace.x-western" = "Lilex Nerd Font Propo";
        "browser.compactmode.show" = true;
        "browser.startup.homepage" = "https://duckduckgo.com";
        "layout.css.prefers-color-scheme.content-override" = 0;

        # enable AI
        "browser.ml.enable" = true;
        "browser.ml.chat.enabled" = false;
        "browser.ml.chat.shortcuts" = false;
        "browser.ml.chat.shortcuts.custom" = false;
        "browser.ml.chat.sidebar" = false;
      };

      # source: about:support
      ExtensionSettings = import ./extensions.nix;

      # source: https://github.com/mozilla/policy-templates/blob/master/docs/index.md#websitefilter
      # WebsiteFilter = import ./filter.nix;
    };
  };
}
