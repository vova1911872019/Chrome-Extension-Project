const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('orion', {
  listExtensions: () => ipcRenderer.invoke('extensions:list'),
  installExtensionFolder: () => ipcRenderer.invoke('extensions:install-folder'),
  installCrx: () => ipcRenderer.invoke('extensions:install-crx'),
  removeExtension: id => ipcRenderer.invoke('extensions:remove', id),
  getDownloadFolder: () => ipcRenderer.invoke('downloads:folder'),
  setProxy: config => ipcRenderer.invoke('proxy:set', config),
  openExternal: url => ipcRenderer.invoke('app:open-external', url),
  onDownloadStarted: cb => ipcRenderer.on('download-started', (_e, d) => cb(d)),
  onDownloadProgress: cb => ipcRenderer.on('download-progress', (_e, d) => cb(d)),
  onDownloadFinished: cb => ipcRenderer.on('download-finished', (_e, d) => cb(d))
});