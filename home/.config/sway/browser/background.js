// Connect to the pywal native host; retry forever if the manifest or host
// is not available yet (e.g. right after install).
function connect() {
  let port;
  try {
    port = browser.runtime.connectNative('pywal_live');
  } catch (e) {
    setTimeout(connect, 3000);
    return;
  }
  port.onMessage.addListener((msg) => {
    if (msg && msg.theme) {
      browser.theme.update(msg.theme).catch((e) => console.error('theme update failed', e));
    }
  });
  port.onDisconnect.addListener(() => setTimeout(connect, 3000));
}
connect();
