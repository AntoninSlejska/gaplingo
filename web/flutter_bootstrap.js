{{flutter_js}}
{{flutter_build_config}}

(function () {
  var rawBuildId = {{flutter_service_worker_version}};
  var currentBuildId =
    typeof rawBuildId === 'string' && rawBuildId.length > 0
      ? rawBuildId
      : typeof window.__GAPLINGO_BUILD_ID__ === 'string' &&
          window.__GAPLINGO_BUILD_ID__.length > 0
        ? window.__GAPLINGO_BUILD_ID__
        : null;

  var pendingBuildId = null;
  var updateAvailable = false;
  var inFlightCheck = null;
  var applyingUpdate = null;
  var lastAutoCheckAt = 0;
  var AUTO_CHECK_INTERVAL_MS = 30000;

  function parseBuildIdFromHtml(html) {
    var match = html.match(
      /__GAPLINGO_BUILD_ID__\s*=\s*["']([A-Za-z0-9._-]{1,64})["']/
    );
    return match ? match[1] : null;
  }

  function markUpdateAvailable(nextBuildId) {
    pendingBuildId = nextBuildId;
    updateAvailable = true;
    window.dispatchEvent(
      new CustomEvent('gaplingo-pwa-update-available', {
        detail: { buildId: nextBuildId },
      })
    );
  }

  async function checkForUpdate() {
    if (!currentBuildId) return false;
    if (updateAvailable) return true;
    if (typeof navigator !== 'undefined' && navigator.onLine === false) {
      return false;
    }
    if (inFlightCheck) return inFlightCheck;

    inFlightCheck = (async function () {
      try {
        var checkUrl = new URL(
          'index.html?_gaplingo_update_check=' + Date.now(),
          document.baseURI
        ).toString();
        var response = await fetch(checkUrl, {
          cache: 'no-store',
          credentials: 'same-origin',
        });
        if (!response.ok) return updateAvailable;
        var html = await response.text();
        var serverBuildId = parseBuildIdFromHtml(html);
        if (serverBuildId && serverBuildId !== currentBuildId) {
          markUpdateAvailable(serverBuildId);
          return true;
        }
        return updateAvailable;
      } catch (_) {
        return updateAvailable;
      } finally {
        inFlightCheck = null;
      }
    })();

    return inFlightCheck;
  }

  function waitForWorkerActivation(worker) {
    if (!worker || worker.state === 'activated') {
      return Promise.resolve();
    }
    return new Promise(function (resolve) {
      var settled = false;
      function finish() {
        if (settled) return;
        settled = true;
        clearTimeout(timer);
        resolve();
      }
      var timer = setTimeout(finish, 3000);
      function onStateChange() {
        if (worker.state === 'installed') {
          try {
            worker.postMessage({ type: 'SKIP_WAITING' });
          } catch (_) {
            // Ignore postMessage failures during shutdown.
          }
        } else if (worker.state === 'activated' || worker.state === 'redundant') {
          worker.removeEventListener('statechange', onStateChange);
          finish();
        }
      }
      worker.addEventListener('statechange', onStateChange);
      if (worker.state === 'installed') {
        try {
          worker.postMessage({ type: 'SKIP_WAITING' });
        } catch (_) {
          // Ignore postMessage failures during shutdown.
        }
      }
    });
  }

  async function clearBuildCaches() {
    if (!('caches' in window)) return;
    try {
      var keys = await caches.keys();
      await Promise.all(
        keys
          .filter(function (key) {
            return key.indexOf('gaplingo-pwa-') === 0;
          })
          .map(function (key) {
            return caches.delete(key);
          })
      );
    } catch (_) {
      // Ignore cache cleanup errors.
    }
  }

  async function applyUpdate() {
    if (typeof navigator !== 'undefined' && navigator.onLine === false) {
      return;
    }
    if (applyingUpdate) {
      return applyingUpdate;
    }

    applyingUpdate = (async function () {
      var targetVersion = pendingBuildId || currentBuildId;
      if ('serviceWorker' in navigator && targetVersion) {
        try {
          var swUrl = new URL(
            'pwa_sw.js?v=' + encodeURIComponent(targetVersion),
            document.baseURI
          ).toString();
          var registration = await navigator.serviceWorker.register(swUrl, {
            updateViaCache: 'none',
          });
          await registration.update().catch(function () {});
          var candidate = registration.waiting || registration.installing;
          if (candidate) {
            await waitForWorkerActivation(candidate);
          }
        } catch (_) {
          // Proceed to reload even if registration update fails.
        }
      } else {
        await clearBuildCaches();
      }
      window.location.reload();
    })().finally(function () {
      applyingUpdate = null;
    });

    return applyingUpdate;
  }

  window.__gaplingoPwaUpdate = {
    isSupported: function () {
      return currentBuildId !== null;
    },
    getCurrentBuildId: function () {
      return currentBuildId;
    },
    isUpdateAvailable: function () {
      return updateAvailable;
    },
    checkForUpdate: checkForUpdate,
    applyUpdate: applyUpdate,
  };

  function scheduleAutoCheck() {
    var now = Date.now();
    if (now - lastAutoCheckAt < AUTO_CHECK_INTERVAL_MS) return;
    lastAutoCheckAt = now;
    checkForUpdate();
  }

  if (currentBuildId !== null) {
    if ('serviceWorker' in navigator) {
      var initialSwUrl = new URL(
        'pwa_sw.js?v=' + encodeURIComponent(currentBuildId),
        document.baseURI
      ).toString();
      navigator.serviceWorker
        .register(initialSwUrl, { updateViaCache: 'none' })
        .catch(function () {});
    }

    document.addEventListener('visibilitychange', function () {
      if (document.visibilityState === 'visible') {
        scheduleAutoCheck();
      }
    });
    window.addEventListener('online', scheduleAutoCheck);

    if (
      window._flutter &&
      window._flutter.buildConfig &&
      Array.isArray(window._flutter.buildConfig.builds)
    ) {
      window._flutter.buildConfig.builds.forEach(function (build) {
        if (build && build.mainJsPath === 'main.dart.js') {
          build.mainJsPath =
            'main.dart.js?v=' + encodeURIComponent(currentBuildId);
        }
      });
    }
  }

  window._flutter.loader.load();
})();
