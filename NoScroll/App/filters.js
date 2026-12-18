(() => {
  const ig = /(^|\.)instagram\.com$/i.test(location.hostname);
  if (!ig && !/(^|\.)youtube\.com$/i.test(location.hostname)) return;

  const options = typeof prefs === 'undefined' ? {short:true} : prefs;
  const route = ig ? /^\/(?:reels?|[^/]+\/reels)(?:\/|$)/i : /^\/shorts(?:\/|$)/i;
  function checkRoute() {
    if (options.short && route.test(location.pathname)) location.replace('/');
    if (document.documentElement) refresh();
  }

  const sponsored = /^(sponsored|patrocinad[oa]|publicidad|publicidade|anúncio)$/i;
  const suggested = /^(suggested for you|recommended for you|sugestões para você|sugestão para você|recomendado para você|pessoas que talvez você conheça|people you may know)$/i;

  function refresh() {
    const root = document.documentElement;
    if (!root) return;
    if (ig) {
      const grid = location.pathname.replace(/\/$/, '') === '/explore' && !location.search.includes('q=');
      root.dataset.nsExplore = grid ? options.explore : 'normal';
      if (!options.ads && !options.suggestions) return;
      const home = location.pathname === '/';
      document.querySelectorAll('article, [role="article"]').forEach(post => {
        let hide = false;
        if (home) {
          const labels = post.querySelectorAll('header span, header a, [role="heading"], [aria-label], span[dir="auto"]');
          for (const label of labels) {
            if (label.closest('footer, [role="dialog"], [contenteditable="true"]')) continue;
            const text = (label.getAttribute('aria-label') || label.textContent).trim();
            if ((options.ads && sponsored.test(text)) || (options.suggestions && suggested.test(text))) {
              hide = true;
              break;
            }
          }
        }
        post.toggleAttribute('data-ns-hide', hide);
      });
    } else if (options.autoplay) {
      const switchButton = document.querySelector('.ytp-autonav-toggle-button[aria-checked="true"], [role="switch"][aria-checked="true"]:is([aria-label*="autoplay" i],[aria-label*="reprodução automática" i])');
      if (switchButton && !switchButton.hasAttribute('data-ns-clicked')) {
        switchButton.setAttribute('data-ns-clicked','');
        switchButton.click();
      }
    }
  }

  function setup(style) {
    const rules = ['[data-ns-hide]'];
    if (ig) {
      rules.push('[data-ns-explore="search"] main a:is([href^="/p/"],[href^="/reel/"],[href^="/reels/"])',
        '[data-ns-explore="search"] main [role="grid"]:not(:has(input))',
        '[data-ns-explore="photos"] main a:is([href^="/reel/"],[href^="/reels/"],:has(video, [aria-label="Video"], [aria-label="Vídeo"]))');
      if (!options.stories) rules.push('main a[href^="/stories/"]','main [aria-label="Stories"]');
      if (options.suggestions) rules.push('main [aria-label="Suggested for you"]','main [aria-label="Sugestões para você"]');
    } else if (options.ads) {
      rules.push('ytm-promoted-sparkles-web-renderer','ytm-ad-slot-renderer','ytd-ad-slot-renderer',
        'ytm-promoted-video-renderer','ytd-promoted-video-renderer','#masthead-ad','#player-ads','.ytp-ad-overlay-container');
    }
    style.textContent += rules.join(',') + '{display:none!important}';
    let pending = false;
    const schedule = () => {
      if (!window.document || pending) return;
      pending = true;
      requestAnimationFrame(() => { pending = false; refresh(); });
    };
    new MutationObserver(schedule).observe(document.documentElement, {
      childList: true, subtree: true, characterData: true, attributes: true,
      attributeFilter: ['aria-label', 'aria-checked']
    });
    refresh();
  }

  function install() {
    const style = document.createElement('style');
    style.textContent = (ig ?
      'a[href="/reel"], a[href="/reels"], a[href^="/reels/"], a[href^="/reel/"], nav a[href$="/reels/"], article:has(a[href^="/reel/"])' :
      'ytm-reel-shelf-renderer, ytd-reel-shelf-renderer, ytm-shorts-lockup-view-model, ytm-shorts-lockup-view-model-v2, ytd-rich-item-renderer:has(a[href^="/shorts/"]), ytm-pivot-bar-item-renderer:has(a[href^="/shorts"]), a[href="/shorts"], a[href^="/shorts/"]'
    ) + ' { display: none !important; }';
    if (!options.short) style.textContent = '';
    setup(style);
    document.documentElement.append(style);
  }
  if (document.documentElement) install();
  else document.addEventListener('DOMContentLoaded', install, {once: true});

  document.addEventListener('click', event => {
    const link = event.target.closest?.('a[href]');
    if (options.short && link && link.origin === location.origin && route.test(link.pathname)) {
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
