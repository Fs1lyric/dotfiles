// Turn on custom CSS (userChrome.css / userContent.css)
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// Ctrl+T / "+" opens Zen's floating search bar (the default)
user_pref("zen.urlbar.replace-newtab", true);
user_pref("browser.newtabpage.enabled", true);
user_pref("browser.newtabpage.activity-stream.feeds.topsites", false);
user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);

// Translucent glass: Zen draws its own see-through surfaces (Hyprland blurs behind them),
// so the window stays fully opaque and videos are never see-through.
user_pref("zen.widget.linux.transparency", true);
user_pref("browser.tabs.allow_transparent_browser", true);

// Hardware video decoding through VA-API (AMD Radeon, Mesa radeonsi) so video doesn't run on the CPU
user_pref("media.hardware-video-decoding.force-enabled", true);
user_pref("media.ffmpeg.vaapi.enabled", true);

// Keep the new tab page clean: no stories, no sponsored content
user_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
user_pref("browser.newtabpage.activity-stream.showSponsored", false);

// DNS over HTTPS (Quad9). Mode 2 = always try DoH first, plain DNS only if DoH fails.
user_pref("network.trr.mode", 2);
user_pref("network.trr.uri", "https://dns.quad9.net/dns-query");
user_pref("network.trr.custom_uri", "https://dns.quad9.net/dns-query");
