{{flutter_js}}
{{flutter_build_config}}

async function startLibrary() {
  const startup = document.getElementById('startup');
  document.getElementById('status').textContent = 'Opening Magen Emet…';
  const timeout = setTimeout(showStartupFailure, 45000);
  await _flutter.loader.load({
    config: {
      canvasKitBaseUrl: new URL('canvaskit/', document.baseURI).href,
      fontFallbackBaseUrl: new URL('fonts/', document.baseURI).href,
    },
    onEntrypointLoaded: async (initializer) => {
      try {
        const runner = await initializer.initializeEngine();
        await runner.runApp();
        startup.remove();
      } catch (error) {
        showStartupFailure();
      } finally {
        clearTimeout(timeout);
      }
    },
  });
}

// IndexedDB VFS keeps a local page cache. Serialize writers across tabs.
async function openLibrary() {
  if (!navigator.locks) return startLibrary();
  const waiting = setTimeout(() => {
    document.getElementById('status').textContent =
      'Magen Emet is open in another tab. Close that tab and this library will open automatically.';
  }, 1000);
  await navigator.locks.request('magen-emet-library', async () => {
    clearTimeout(waiting);
    await startLibrary();
    await new Promise(() => {});
  }).finally(() => clearTimeout(waiting));
}

openLibrary().catch(showStartupFailure);

