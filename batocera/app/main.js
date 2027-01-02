// Runs the game full screen on Batocera. Files are served from a private app:// address
// so the best score in localStorage stays put between launches.
const { app, BrowserWindow, ipcMain, net, protocol } = require('electron');
const fs = require('node:fs');
const path = require('node:path');
const { pathToFileURL } = require('node:url');

const ROOT = path.join(__dirname, 'game');

// This port runs on one machine: Ryzen 5 3500U, Vega 8, TV at 1920x1080.
// Pin devicePixelRatio to 1. The page then draws below 1080p and stretches the canvas to the TV.
const DRAW_SCALE = `<script>Object.defineProperty(window, 'devicePixelRatio', { get: () => 1 }); window.MT_LOW = true; window.MT_BOX = true;</script>`;

app.setPath('userData', process.env.MTA_SAVE_DIR || '/userdata/saves/ports/MonsterTruckArena');
app.commandLine.appendSwitch('ignore-gpu-blocklist');
app.commandLine.appendSwitch('autoplay-policy', 'no-user-gesture-required');

protocol.registerSchemesAsPrivileged([
  { scheme: 'app', privileges: { standard: true, secure: true, supportFetchAPI: true, stream: true } },
]);

app.whenReady().then(() => {
  protocol.handle('app', (request) => {
    const file = path.normalize(path.join(ROOT, decodeURIComponent(new URL(request.url).pathname)));
    if (file !== ROOT && !file.startsWith(ROOT + path.sep)) return new Response('', { status: 403 });
    if (file === path.join(ROOT, 'index.html')) {
      const html = fs.readFileSync(file, 'utf8').replace('<head>', `<head>${DRAW_SCALE}`);
      return new Response(html, { headers: { 'content-type': 'text/html' } });
    }
    return net.fetch(pathToFileURL(file).toString());
  });

  const win = new BrowserWindow({
    fullscreen: true,
    frame: false,
    autoHideMenuBar: true,
    backgroundColor: '#000000',
    webPreferences: { preload: path.join(__dirname, 'preload.js'), backgroundThrottling: false },
  });
  win.webContents.on('did-finish-load', () => {
    win.webContents.insertCSS('* { cursor: none !important; }');
  });
  // Renderer console.log does not always reach the launcher log. Copy the fps lines through.
  // Electron 45 still passes the old positional message; later versions only fill event.message.
  win.webContents.on('console-message', (event, _level, message) => {
    const text = typeof message === 'string' ? message : event && event.message;
    if (String(text || '').startsWith('MTA ')) console.log(text);
  });
  // Batocera's exit hotkey sends Alt+F4. Quit on release, otherwise the menu behind
  // catches the same keypress and restarts itself.
  let exitPending = false;
  win.webContents.on('before-input-event', (event, input) => {
    if (input.key !== 'F4') return;
    if (input.type === 'keyDown' && input.alt) exitPending = true;
    if (!exitPending) return;
    event.preventDefault();
    if (input.type === 'keyUp') app.quit();
  });
  win.loadURL('app://game/index.html');
});

ipcMain.on('quit', () => app.quit());
app.on('window-all-closed', () => app.quit());
