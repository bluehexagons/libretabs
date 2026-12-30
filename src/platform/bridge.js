// SPDX-License-Identifier: Apache-2.0
// Included verbatim in the Godot HTML head. No imported text is executed.
(() => {
  let chooser, generation = 0, fullscreenFailure;
  const displayChoiceKeys = new Set(['interface', 'studio', 'motion', 'font', 'shape_cues', 'startup_help', 'control_position', 'handedness', 'background_style', 'tv_zoom', 'theater_controls', 'music_lines', 'music_spacing', 'music_staff', 'tv_music_lines', 'tv_music_spacing', 'tv_music_staff', 'notation_rows', 'capture_notation', 'capture_background', 'capture_title', 'capture_zoom', 'capture_position']);
  function cancelPick() {
    generation++;
    chooser?.remove();
    chooser = null;
  }

  window.libretabsHost = {
    isFullscreen() { return !!(document.fullscreenElement || document.webkitFullscreenElement); },
    onFullscreen(callback) {
      document.addEventListener('fullscreenchange', () => callback());
      document.addEventListener('webkitfullscreenchange', () => callback());
    },
    onFullscreenError(callback) { fullscreenFailure = callback; },
    setFullscreen(enabled) {
      if (enabled === this.isFullscreen()) return true;
      const target = enabled ? document.documentElement : document;
      const action = enabled
        ? (target.requestFullscreen || target.webkitRequestFullscreen)
        : (target.exitFullscreen || target.webkitExitFullscreen);
      if (!action) return false;
      try {
        Promise.resolve(action.call(target)).catch(() => fullscreenFailure?.());
        return true;
      } catch (_) { return false; }
    },
    viewWidth() { return Math.round(document.getElementById('canvas')?.getBoundingClientRect().width || innerWidth); },
    viewHeight() { return Math.round(document.getElementById('canvas')?.getBoundingClientRect().height || innerHeight); },
    onResize(callback) {
      window.addEventListener('resize', () => requestAnimationFrame(() => callback()));
      window.visualViewport?.addEventListener('resize', () => requestAnimationFrame(() => callback()));
    },
    cancelPick,
    pick(callback, limit) {
      cancelPick();
      const ticket = generation;
      const input = document.createElement('input');
      chooser = input;
      input.type = 'file'; input.accept = '.mid,.midi'; input.hidden = true;
      document.body.append(input);
      let settled = false;
      const finish = (name, bytes, error) => {
        if (ticket !== generation || settled) return;
        settled = true;
        input.remove();
        if (chooser === input) chooser = null;
        callback(name, bytes, error);
      };
      input.addEventListener('cancel', () => finish('', null, 'CANCELLED'), {once: true});
      input.addEventListener('change', async () => {
        if (ticket !== generation || settled) return;
        const file = input.files[0];
        if (!file) { finish('', null, 'CANCELLED'); return; }
        if (file.size > limit) { finish('', null, 'ERR_SIZE'); return; }
        try {
          const bytes = await file.arrayBuffer();
          finish(file.name, bytes, '');
        } catch (_) { finish('', null, 'ERR_READ'); }
      }, {once: true});
      input.click();
    },
    onHidden(callback) {
      document.addEventListener('visibilitychange', () => { if (document.hidden) callback(); });
      window.addEventListener('pagehide', () => callback());
    },
    allowCanvasBrowserZoom(canvas) {
      // Godot consumes canvas input. Reserve the browser's zoom shortcuts,
      // including trackpad pinches reported as Ctrl+wheel.
      const browserInput = {capture: true, passive: true};
      const zoomKeys = new Set(['+', '=', '-', '0']);
      for (const type of ['keydown', 'keyup']) {
        canvas.addEventListener(type, event => {
          if ((event.ctrlKey || event.metaKey) && !event.altKey && zoomKeys.has(event.key)) {
            event.stopImmediatePropagation();
          }
        }, browserInput);
      }
      canvas.addEventListener('wheel', event => {
        if (event.ctrlKey) event.stopImmediatePropagation();
      }, browserInput);
      if (!window.CSS?.supports('touch-action', 'pinch-zoom')) return;
      const add = canvas.addEventListener.bind(canvas);
      const remove = canvas.removeEventListener.bind(canvas);
      const adapters = new WeakMap();
      const passiveTouch = type => type === 'touchstart' || type === 'touchmove';
      // Godot's canvas handlers (checked on 4.8) read changedTouches and check cancelable.
      // Pass start/move through passively so the browser can recognize a pinch.
      // Keep the regular touchend handler, which prevents duplicate mouse clicks.
      canvas.addEventListener = (type, listener, options) => {
        if (!passiveTouch(type) || typeof listener !== 'function') {
          return add(type, listener, options);
        }
        let adapter = adapters.get(listener);
        if (!adapter) {
          adapter = event => listener({changedTouches: event.changedTouches, cancelable: false});
          adapters.set(listener, adapter);
        }
        const flags = typeof options === 'boolean' ? {capture: options} : options;
        return add(type, adapter, {...flags, passive: true});
      };
      canvas.removeEventListener = (type, listener, options) =>
        remove(type, (passiveTouch(type) && adapters.get(listener)) || listener, options);
    },
    onTouchCancel(callback) {
      const viewport = window.visualViewport;
      const view = () => [viewport?.scale, viewport?.offsetLeft, viewport?.offsetTop];
      let startView;
      let multiTouch = false;
      document.addEventListener('touchstart', event => {
        if (event.target?.id !== 'canvas') return;
        if (!startView) startView = view();
        multiTouch ||= event.touches.length > 1;
      }, {capture: true, passive: true});
      // Capture before Godot turns a canceled browser touch into release.
      const finish = event => {
        if (event.target?.id !== 'canvas') return;
        const changedView = multiTouch && startView && view().some((value, index) => value !== startView[index]);
        if (event.type === 'touchcancel' || changedView) {
          for (const touch of event.changedTouches) callback(touch.identifier);
          if (changedView) for (const touch of event.touches) callback(touch.identifier);
        }
        if (!event.touches?.length) {
          startView = undefined;
          multiTouch = false;
        }
      };
      document.addEventListener('touchcancel', finish, true);
      document.addEventListener('touchend', finish, true);
    },
    onBlur(callback) { window.addEventListener('blur', () => callback()); },
    loadPractice() {
      try { const raw = localStorage.getItem('libretabs.practice.v1') || ''; return raw.length <= 4096 ? raw : '!oversize'; }
      catch (_) { return '!unavailable'; }
    },
    savePractice(raw) {
      try { localStorage.setItem('libretabs.practice.v1', raw); return true; } catch (_) { return false; }
    },
    resetPractice() {
      try { localStorage.removeItem('libretabs.practice.v1'); return true; } catch (_) { return false; }
    },
    loadProgress() {
      try { const raw = localStorage.getItem('libretabs.learning.v1') || ''; return raw.length <= 49152 ? raw : '!oversize'; }
      catch (_) { return '!unavailable'; }
    },
    saveProgress(raw, expected = '') {
      if (typeof raw !== 'string' || raw.length > 49152 || typeof expected !== 'string') return false;
      try {
        if ((localStorage.getItem('libretabs.learning.v1') || '') !== expected) return false;
        localStorage.setItem('libretabs.learning.v1', raw); return true;
      } catch (_) { return false; }
    },
    resetProgress() {
      try { localStorage.removeItem('libretabs.learning.v1'); return true; } catch (_) { return false; }
    },
    resetSettings() {
      // Remove only settings owned by this release. Learning and unrelated
      // same-origin data survive; failures are reported even after partial reset.
      let success = true;
      for (const key of ['practice', 'scale', 'appearance', ...displayChoiceKeys]) {
        try { localStorage.removeItem('libretabs.' + key + '.v1'); }
        catch (_) { success = false; }
      }
      return success;
    },
    report(json) {
      if (new URLSearchParams(location.search).has('trace')) window.libretabsEvidence = JSON.parse(json);
    },
    loadScale() {
      try { return Number(localStorage.getItem('libretabs.scale.v1')) || 1; } catch (_) { return 1; }
    },
    saveScale(value) {
      try { localStorage.setItem('libretabs.scale.v1', String(value)); return true; } catch (_) { return false; }
    },
    loadAppearance() {
      try { return localStorage.getItem('libretabs.appearance.v1') || 'system'; } catch (_) { return 'system'; }
    },
    saveAppearance(value) {
      try { localStorage.setItem('libretabs.appearance.v1', value); return true; } catch (_) { return false; }
    },
    loadDisplayChoice(key, fallback) {
      if (!displayChoiceKeys.has(key)) return fallback;
      try { return localStorage.getItem('libretabs.' + key + '.v1') || fallback; } catch (_) { return fallback; }
    },
    saveDisplayChoice(key, value) {
      if (!displayChoiceKeys.has(key)) return false;
      try { localStorage.setItem('libretabs.' + key + '.v1', value); return true; } catch (_) { return false; }
    },
    prefersTouchControls() { return matchMedia('(pointer: coarse)').matches; },
    prefersReducedMotion() { return matchMedia('(prefers-reduced-motion: reduce)').matches; },
    onMotion(callback) { matchMedia('(prefers-reduced-motion: reduce)').addEventListener('change', () => callback()); },
    downloadPrint(html, filename) {
      if (typeof html !== 'string' || html.length > 24000000) return false;
      try {
        const url = URL.createObjectURL(new Blob([html], {type: 'text/html;charset=utf-8'}));
        const link = document.createElement('a');
        link.href = url; link.download = typeof filename === 'string' && /^libretabs-[^\x00-\x1f\x7f/\\:*?"<>|]{1,110}\.html$/.test(filename) ? filename : 'libretabs-score.html';
        document.body.append(link); link.click(); link.remove();
        setTimeout(() => URL.revokeObjectURL(url), 60000);
        return true;
      } catch (_) { return false; }
    },
    prefersDark() { return matchMedia('(prefers-color-scheme: dark)').matches; },
    onAppearance(callback) { matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () => callback()); },
    applyAppearance(dark, background) {
      document.documentElement.style.colorScheme = dark ? 'dark' : 'light';
      document.body.style.backgroundColor = background;
    },
    applyCaptureBackground(mode, color) {
      document.body.style.backgroundColor = mode === 'transparent' ? 'transparent' : color;
    },
    traceEnabled: new URLSearchParams(location.search).has('trace'),
    offlineReady: false
  };
  let readinessChecks = 0;
  async function checkOffline() {
    readinessChecks++;
    if (!('serviceWorker' in navigator) || !navigator.serviceWorker.controller) {
      if (readinessChecks < 60) setTimeout(checkOffline, 1000);
      return;
    }
    try {
      const channel = new MessageChannel();
      const result = await new Promise(resolve => {
        const timeout = setTimeout(() => { channel.port1.close(); resolve(null); }, 1500);
        channel.port1.onmessage = event => {
          clearTimeout(timeout);
          channel.port1.close();
          resolve(event.data);
        };
        navigator.serviceWorker.controller.postMessage('libretabs-offline-status', [channel.port2]);
      });
      window.libretabsHost.offlineReady = !!result?.ready;
      window.libretabsHost.release = result?.release || '';
    } catch (_) { /* Offline capability remains unconfirmed. */ }
    if (!window.libretabsHost.offlineReady && readinessChecks < 60) setTimeout(checkOffline, 1000);
  }
  window.addEventListener('load', checkOffline);
  if ('serviceWorker' in navigator) navigator.serviceWorker.addEventListener('controllerchange', checkOffline);
})();
