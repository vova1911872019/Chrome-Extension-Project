(() => {
  "use strict";
  const $ = (id) => document.getElementById(id);
  const form = $("search-form"), query = $("query"), engine = $("engine");
  const settings = $("settings"), wallpaper = document.querySelector(".wallpaper");
  const searchUrl = (provider, value) => provider === "yandex"
    ? "https://yandex.com/search/?text=" + encodeURIComponent(value)
    : "https://www.google.com/search?q=" + encodeURIComponent(value);
  form.addEventListener("submit", (event) => {
    event.preventDefault();
    const value = query.value.trim();
    if (!value) return;
    if (/^(https?:\/\/|localhost(?::|\/)|\w[\w.-]*\.\w{2,}(?:\/|$))/i.test(value)) {
      const url = /^https?:\/\//i.test(value) ? value : "https://" + value;
      location.href = url;
      return;
    }
    const selected = engine.value;
    if (selected === "both") {
      window.open(searchUrl("google", value), "_blank", "noopener");
      window.open(searchUrl("yandex", value), "_blank", "noopener");
    } else location.href = searchUrl(selected, value);
  });
  $("customize").addEventListener("click", () => settings.classList.add("open"));
  $("close-settings").addEventListener("click", () => settings.classList.remove("open"));
  document.querySelectorAll("[data-accent]").forEach((button) => button.addEventListener("click", () => {
    document.documentElement.style.setProperty("--accent", button.dataset.accent);
    try { localStorage.setItem("orion.accent", button.dataset.accent); } catch (_) {}
  }));
  $("wallpaper-file").addEventListener("change", (event) => {
    const file = event.target.files && event.target.files[0];
    if (!file || !/^image\/(png|jpeg|webp)$/.test(file.type)) return;
    const reader = new FileReader();
    reader.onload = () => {
      wallpaper.style.backgroundImage = 'linear-gradient(180deg,rgba(8,10,18,.25),rgba(8,10,18,.4)),url("' + reader.result + '")';
      try { localStorage.setItem("orion.wallpaper", reader.result); } catch (_) {}
    };
    reader.readAsDataURL(file);
  });
  $("clear-wallpaper").addEventListener("click", () => {
    wallpaper.style.backgroundImage = "";
    try { localStorage.removeItem("orion.wallpaper"); } catch (_) {}
    $("wallpaper-file").value = "";
  });
  try {
    const accent = localStorage.getItem("orion.accent");
    const image = localStorage.getItem("orion.wallpaper");
    if (accent) document.documentElement.style.setProperty("--accent", accent);
    if (image && image.startsWith("data:image/")) wallpaper.style.backgroundImage =
      'linear-gradient(180deg,rgba(8,10,18,.25),rgba(8,10,18,.4)),url("' + image + '")';
  } catch (_) {}
})();