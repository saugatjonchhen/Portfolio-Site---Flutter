{{flutter_js}}
{{flutter_build_config}}

// Keep the name on screen until the first page is drawn.
window.addEventListener(
  "flutter-first-frame",
  () => document.getElementById("loading_indicator")?.remove(),
  { once: true },
);

_flutter.loader.load();
