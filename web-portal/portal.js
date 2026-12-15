(() => {
  const landingView = document.getElementById("landing-view");
  const streamView = document.getElementById("stream-view");
  const streamFrame = document.getElementById("stream-frame");

  const statusPill = document.getElementById("server-status");
  const statusText = document.getElementById("server-status-text");

  const btnPlay = document.getElementById("btn-play");
  const btnRecheck = document.getElementById("btn-recheck");
  const btnFullscreen = document.getElementById("btn-fullscreen");
  const btnMute = document.getElementById("btn-mute");
  const btnReconnect = document.getElementById("btn-reconnect");
  const btnBack = document.getElementById("btn-back");

  let nekoPassword = "";
  let isMuted = false;

  async function loadPortalConfig() {
    try {
      const res = await fetch("/api/config.json", { cache: "no-store" });
      if (!res.ok) return;
      const data = await res.json();
      if (typeof data.nekoPassword === "string") {
        nekoPassword = data.nekoPassword;
      }
    } catch {
      // fallback to manual password prompt inside Neko if config endpoint is unavailable
    }
  }

  async function checkServerStatus() {
    if (!statusPill || !statusText) return;
    statusPill.className = "status-pill checking";
    statusText.textContent = "Checking GrowServer...";

    try {
      const res = await fetch("/api/health", { cache: "no-store" });
      if (res.ok) {
        statusPill.className = "status-pill online";
        statusText.textContent = "GrowServer Online";
      } else {
        statusPill.className = "status-pill offline";
        statusText.textContent = `GrowServer Unavailable (${res.status})`;
      }
    } catch {
      statusPill.className = "status-pill offline";
      statusText.textContent = "GrowServer Offline";
    }
  }

  function buildStreamUrl() {
    const params = new URLSearchParams();
    if (nekoPassword) {
      params.set("pwd", nekoPassword);
    }
    const qs = params.toString();
    return qs ? `/stream/?${qs}` : "/stream/";
  }

  function openStream() {
    if (!landingView || !streamView || !(streamFrame instanceof HTMLIFrameElement)) return;
    streamFrame.src = buildStreamUrl();
    landingView.classList.add("hidden");
    streamView.classList.remove("hidden");
  }

  function closeStream() {
    if (!landingView || !streamView || !(streamFrame instanceof HTMLIFrameElement)) return;
    if (document.fullscreenElement) {
      void document.exitFullscreen().catch(() => {});
    }
    streamFrame.src = "about:blank";
    streamView.classList.add("hidden");
    landingView.classList.remove("hidden");
    void checkServerStatus();
  }

  function toggleFullscreen() {
    if (!streamView) return;
    if (document.fullscreenElement) {
      void document.exitFullscreen().catch(() => {});
    } else {
      void streamView.requestFullscreen().catch(() => {});
    }
  }

  function toggleMute() {
    isMuted = !isMuted;
    if (btnMute) {
      btnMute.textContent = isMuted ? "Unmute" : "Mute";
    }
    if (streamFrame instanceof HTMLIFrameElement && streamFrame.contentWindow) {
      try {
        const doc = streamFrame.contentWindow.document;
        const mediaElements = doc.querySelectorAll("video, audio");
        mediaElements.forEach((el) => {
          el.muted = isMuted;
        });
      } catch {
        // ignore if iframe is still loading
      }
    }
  }

  function reconnectStream() {
    if (!(streamFrame instanceof HTMLIFrameElement)) return;
    streamFrame.src = "about:blank";
    setTimeout(() => {
      streamFrame.src = buildStreamUrl();
    }, 150);
  }

  btnPlay?.addEventListener("click", openStream);
  btnRecheck?.addEventListener("click", () => void checkServerStatus());
  btnFullscreen?.addEventListener("click", toggleFullscreen);
  btnMute?.addEventListener("click", toggleMute);
  btnReconnect?.addEventListener("click", reconnectStream);
  btnBack?.addEventListener("click", closeStream);

  void loadPortalConfig();
  void checkServerStatus();
})();
