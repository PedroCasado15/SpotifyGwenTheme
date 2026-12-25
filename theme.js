// Gwen Theme — Lightweight runtime enhancement
// Mirrors playback state onto <html data-gwen-playing="true|false">
// so the floating glass player bar softly breathes in cyan Hallowed Mist.

(function GwenTheme() {
  if (!window.Spicetify || !Spicetify.Player) {
    setTimeout(GwenTheme, 200);
    return;
  }

  function syncPlayingState() {
    try {
      const playing = Boolean(Spicetify.Player.isPlaying());
      document.documentElement.setAttribute(
        "data-gwen-playing",
        playing ? "true" : "false"
      );
    } catch (_) {
      document.documentElement.setAttribute("data-gwen-playing", "false");
    }
  }

  syncPlayingState();
  Spicetify.Player.addEventListener("onplaypause", syncPlayingState);
  Spicetify.Player.addEventListener("songchange", syncPlayingState);
})();
