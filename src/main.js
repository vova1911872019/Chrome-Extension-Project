const { app, BrowserWindow, ipcMain, dialog, session, shell } = require('electron');
const path = require('node:path');
const fs = require('node:fs');
const os = require('node:os');
const extract = require('extract-zip');

let win;
const extensionSession = session.defaultSession;
const downloadDir = path.join(app.getPath('downloads'), 'Orion Browser');
const extensionDir = path.join(app.getPath('userData'), 'extensions');

function ensureDirs() {
  fs.mkdirSync(downloadDir, { recursive: true });
  fs.mkdirSync(extensionDir, { recursive: true });
}

function createWindow() {
  win = new BrowserWindow({
    width: 1440, height: 920, minWidth: 980, minHeight: 650,
    backgroundColor: '#10121b',
    title: 'Orion Browser',
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
      webviewTag: true,
      sandbox: true
    }
  });
  win.loadFile(path.join(__dirname, 'index.html'));
}

function getLanIPv4() {
  for (const list of Object.values(os.networkInterfaces())) {
    for (const item of list || []) {
      if (item.family === 'IPv4' && !item.internal) return item.address;
    }
  }
  return null;
}

async function unpackCrx(filePath) {
  const data = fs.readFileSync(filePath);
  if (data.length < 16 || data.toString('ascii', 0, 4) !== 'Cr24') {
    throw new Error('Выбранный файл не распознан как CRX.');
  }
  const version = data.readUInt32LE(4);
  let zipOffset;
  if (version === 3) {
    const headerLength = data.readUInt32LE(8);
    zipOffset = 12 + headerLength;
  } else if (version === 2) {
    const publicKeyLength = data.readUInt32LE(8);
    const signatureLength = data.readUInt32LE(12);
    zipOffset = 16 + publicKeyLength + signatureLength;
  } else {
    throw new Error('Поддерживаются CRX2 и CRX3.');
  }
  if (zipOffset >= data.length || data.toString('ascii', zipOffset, zipOffset + 2) !== 'PK') {
    throw new Error('В CRX не найден ZIP-пакет расширения.');
  }
  const target = path.join(extensionDir, 'extension-' + Date.now());
  fs.mkdirSync(target, { recursive: true });
  const zipPath = path.join(target, 'extension.zip');
  fs.writeFileSync(zipPath, data.subarray(zipOffset));
  try {
    await extract(zipPath, { dir: target });
  } finally {
    fs.rmSync(zipPath, { force: true });
  }
  return target;
}

async function loadExtension(folder) {
  const manifestPath = path.join(folder, 'manifest.json');
  if (!fs.existsSync(manifestPath)) throw new Error('В папке отсутствует manifest.json.');
  const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
  if (!manifest.manifest_version || !manifest.name) throw new Error('Некорректный manifest.json.');
  const ext = await extensionSession.loadExtension(folder, { allowFileAccess: true });
  return { id: ext.id, name: manifest.name, version: manifest.version || 'unknown' };
}

app.whenReady().then(() => {
  ensureDirs();
  createWindow();

  extensionSession.on('will-download', (_event, item) => {
    const safeName = path.basename(item.getFilename()).replace(/[<>:"/\\|?*]/g, '_');
    const target = path.join(downloadDir, safeName);
    item.setSavePath(target);
    const send = (channel, data) => win && !win.isDestroyed() && win.webContents.send(channel, data);
    send('download-started', { name: safeName, total: item.getTotalBytes() });
    item.on('updated', () => send('download-progress', {
      name: safeName, received: item.getReceivedBytes(), total: item.getTotalBytes()
    }));
    item.once('done', (_e, state) => send('download-finished', { name: safeName, state, path: target }));
  });

  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});

ipcMain.handle('extensions:list', async () => {
  return extensionSession.getAllExtensions().map(e => ({ id: e.id, name: e.name, version: e.version }));
});
ipcMain.handle('extensions:install-folder', async () => {
  const pick = await dialog.showOpenDialog(win, { properties: ['openDirectory'], title: 'Выберите папку расширения' });
  if (pick.canceled || !pick.filePaths[0]) return { canceled: true };
  try { return { ok: true, extension: await loadExtension(pick.filePaths[0]) }; }
  catch (e) { return { ok: false, error: e.message }; }
});
ipcMain.handle('extensions:install-crx', async () => {
  const pick = await dialog.showOpenDialog(win, {
    properties: ['openFile'], title: 'Выберите CRX-файл',
    filters: [{ name: 'Chrome extensions', extensions: ['crx'] }]
  });
  if (pick.canceled || !pick.filePaths[0]) return { canceled: true };
  try {
    const folder = await unpackCrx(pick.filePaths[0]);
    return { ok: true, extension: await loadExtension(folder) };
  } catch (e) { return { ok: false, error: e.message }; }
});
ipcMain.handle('extensions:remove', async (_e, id) => {
  const ext = extensionSession.getAllExtensions().find(x => x.id === id);
  if (ext) extensionSession.removeExtension(id);
  return { ok: !!ext };
});
ipcMain.handle('downloads:folder', () => downloadDir);
ipcMain.handle('app:open-external', async (_e, url) => {
  if (typeof url === 'string' && /^https?:\/\//i.test(url)) await shell.openExternal(url);
});
ipcMain.handle('proxy:set', async (_e, config) => {
  const mode = config && config.mode;
  if (mode === 'direct') {
    await extensionSession.setProxy({ mode: 'direct' });
    return { ok: true, message: 'Прямое подключение' };
  }
  if (mode === 'system') {
    await extensionSession.setProxy({ mode: 'system' });
    return { ok: true, message: 'Системные настройки прокси' };
  }
  if (mode === 'fixed_servers') {
    const proxyRules = String(config.proxyRules || '').trim();
    if (!proxyRules) return { ok: false, message: 'Укажи адрес прокси-сервера.' };
    await extensionSession.setProxy({ mode: 'fixed_servers', proxyRules });
    return { ok: true, message: 'Прокси применён. Это не VPN-туннель.' };
  }
  return { ok: false, message: 'Неизвестный режим прокси.' };
});

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});