(() => {
  const ig = /(^|\.)instagram\.com$/i.test(location.hostname);
  if (!ig && !/(^|\.)youtube\.com$/i.test(location.hostname)) return;

  const route = ig ? /^\/(?:reels?|[^/]+\/reels)(?:\/|$)/i : /^\/shorts(?:\/|$)/i;
  function checkRoute() {
    if (route.test(location.pathname)) location.replace('/');
  }

  function install() {
    const style = document.createElement('style');
    style.textContent = (ig ?
      'a[href="/reel"], a[href="/reels"], a[href^="/reels/"], a[href^="/reel/"], nav a[href$="/reels/"], article:has(a[href^="/reel/"])' :
      'ytm-reel-shelf-renderer, ytd-reel-shelf-renderer, ytm-shorts-lockup-view-model, ytm-shorts-lockup-view-model-v2, ytd-rich-item-renderer:has(a[href^="/shorts/"]), ytm-pivot-bar-item-renderer:has(a[href^="/shorts"]), a[href="/shorts"], a[href^="/shorts/"]'
    ) + ' { display: none !important; }';
    document.documentElement.append(style);
  }
  if (document.documentElement) install();
  else document.addEventListener('DOMContentLoaded', install, {once: true});

  document.addEventListener('click', event => {
    const link = event.target.closest?.('a[href]');
    if (link && link.origin === location.origin && route.test(link.pathname)) {
      event.preventDefault();
      event.stopImmediatePropagation();
    }
  }, true);
  for (const key of ['pushState', 'replaceState']) {
    const original = history[key];
    history[key] = function (...args) {
      const result = original.apply(this, args);
      checkRoute();
      return result;
    };
  }
  window.addEventListener('popstate', checkRoute);
  window.addEventListener('pageshow', checkRoute);
  checkRoute();
})();
