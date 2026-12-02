(function noctaliaColors(attempt) {
  attempt = attempt || 0;
  if (!(window.Spicetify && Spicetify.Menu && Spicetify.LocalStorage)) {
    if (attempt < 100) setTimeout(() => noctaliaColors(attempt + 1), 300);
    return;
  }
  if (window.__noctaliaColorsLoaded) return;
  window.__noctaliaColorsLoaded = true;

  const STORAGE_KEY = "noctalia:enabled";
  const STYLE_ID = "noctalia-colors";
  const POLL_MS = 5000;
  const SOURCE = new URL("extensions/noctalia-colors.json", location.href).href;

  let enabled = Spicetify.LocalStorage.get(STORAGE_KEY) !== "0";
  let colors = null;
  let last = "";

  function rgb(hex) {
    const n = parseInt(hex, 16);
    return ((n >> 16) & 255) + "," + ((n >> 8) & 255) + "," + (n & 255);
  }

  // Appended last with !important, so it wins over the theme's color.ini.
  function render() {
    let style = document.getElementById(STYLE_ID);
    if (!enabled || !colors) {
      if (style) style.remove();
      return;
    }
    if (!style) {
      style = document.createElement("style");
      style.id = STYLE_ID;
    }
    const lines = [];
    for (const [key, value] of Object.entries(colors)) {
      const hex = String(value).replace(/^#/, "");
      if (!/^[0-9a-fA-F]{6}$/.test(hex)) continue;
      lines.push("--spice-" + key + ": #" + hex + " !important;");
      lines.push("--spice-rgb-" + key + ": " + rgb(hex) + " !important;");
    }
    style.textContent = ":root {\n  " + lines.join("\n  ") + "\n}";
    document.head.appendChild(style);
  }

  async function poll() {
    try {
      const res = await fetch(SOURCE + "?t=" + Date.now(), { cache: "no-store" });
      if (!res.ok) return;
      const text = await res.text();
      if (text === last) return;
      colors = JSON.parse(text);
      last = text;
      render();
    } catch (_e) {
      // File not rendered yet, or caught mid-write: keep the current colors.
    }
  }

  new Spicetify.Menu.Item("Noctalia colors", enabled, (item) => {
    enabled = !enabled;
    item.setState(enabled);
    Spicetify.LocalStorage.set(STORAGE_KEY, enabled ? "1" : "0");
    render();
  }).register();

  poll();
  setInterval(poll, POLL_MS);
})();
