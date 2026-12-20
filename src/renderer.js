const $ = id => document.getElementById(id);
const tabsHost = $('tabs');
const webviewsHost = $('webviews');
const state = { tabs: [], active: null, theme: localStorage.getItem('orion-theme') || 'dark', engine: localStorage.getItem('orion-engine') || 'google', sound: localStorage.getItem('orion-sound') !== 'off', bookmarks: JSON.parse(localStorage.getItem('orion-bookmarks') || '[]'), history: JSON.parse(localStorage.getItem('orion-history') || '[]') };
let audioContext;

function tone(freq=660, duration=.07) {
  if (!state.sound) return;
  try {
    audioContext ||= new (window.AudioContext || window.webkitAudioContext)();
    const osc = audioContext.createOscillator(), gain = audioContext.createGain();
    osc.frequency.value = freq; osc.type = 'sine'; gain.gain.setValueAtTime(.035,audioContext.currentTime);
    gain.gain.exponentialRampToValueAtTime(.001,audioContext.currentTime+duration);
    osc.connect(gain); gain.connect(audioContext.destination); osc.start(); osc.stop(audioContext.currentTime+duration);
  } catch {}
}
function toast(message) { const el=$('toast'); el.textContent=message; el.classList.add('show'); setTimeout(()=>el.classList.remove('show'),2400); }
function normalize(value) {
  const s=String(value||'').trim(); if(!s) return 'https://www.google.com';
  if(/^https?:\/\//i.test(s)) return s;
  if(/^[\w.-]+\.[a-z]{2,}([/:?#].*)?$/i.test(s)) return 'https://'+s;
  return searchUrl(s, state.engine === 'yandex' ? 'yandex' : 'google');
}
function searchUrl(query, engine) {
  const q=encodeURIComponent(query);
  return engine==='yandex' ? 'https://yandex.ru/search/?text='+q : 'https://www.google.com/search?q='+q;
}
function submitSearchOrNavigate(value) {
  const s=String(value||'').trim(); if(!s) return;
  const isWebUrl=/^https?:\/\//i.test(s) || /^[\w.-]+\.[a-z]{2,}([/:?#].*)?$/i.test(s);
  if(isWebUrl) { navigate(s); return; }
  if(state.engine==='both') {
    const first=createTab(searchUrl(s,'google'));
    const second=createTab(searchUrl(s,'yandex'));
    activateTab(first.id);
    toast('Открыты результаты Google и Яндекса в двух вкладках');
  } else navigate(searchUrl(s,state.engine));
}
function activeTab(){return state.tabs.find(t=>t.id===state.active);}
function createTab(url='') {
  const id=crypto.randomUUID();
  const w=document.createElement('webview'); w.setAttribute('allowpopups',''); w.className=''; w.src=url||'about:blank';
  webviewsHost.appendChild(w);
  const tab={id,webview:w,title:'Новая вкладка',url:url||'',loading:false}; state.tabs.push(tab);
  w.addEventListener('page-title-updated',e=>{tab.title=e.title||tab.title;renderTabs();});
  w.addEventListener('did-navigate',e=>{tab.url=e.url;if(state.active===id){$('address').value=e.url;showStart(e.url==='about:blank');}pushHistory(tab);});
  w.addEventListener('did-navigate-in-page',e=>{tab.url=e.url;if(state.active===id)$('address').value=e.url;});
  w.addEventListener('did-start-loading',()=>{tab.loading=true;renderTabs();});
  w.addEventListener('did-stop-loading',()=>{tab.loading=false;renderTabs();});
  w.addEventListener('did-fail-load',e=>{if(e.errorCode!==-3)toast('Не удалось открыть страницу: '+e.errorDescription);});
  activateTab(id); if(url) navigateTab(tab,url); return tab;
}
function activateTab(id) {
  state.active=id; state.tabs.forEach(t=>t.webview.classList.toggle('active',t.id===id));
  renderTabs(); const t=activeTab(); $('address').value=t.url==='about:blank'?'':t.url; showStart(!t.url||t.url==='about:blank'); showUtility(false);
}
function renderTabs(){
  tabsHost.innerHTML='';
  state.tabs.forEach(t=>{
    const b=document.createElement('button'); b.className='tab'+(t.id===state.active?' active':'');
    const title=document.createElement('span');title.className='tab-title';title.textContent=(t.loading?'◌ ':'')+t.title;
    const close=document.createElement('button');close.className='tab-close';close.textContent='×';close.title='Закрыть вкладку';
    close.onclick=e=>{e.stopPropagation();closeTab(t.id);};
    b.append(title,close);b.onclick=()=>activateTab(t.id);tabsHost.appendChild(b);
  });
}
function closeTab(id){
  const i=state.tabs.findIndex(t=>t.id===id);if(i<0)return;
  state.tabs[i].webview.remove();state.tabs.splice(i,1);
  if(!state.tabs.length)createTab();else if(state.active===id)activateTab(state.tabs[Math.max(0,i-1)].id);
  tone(420);
}
function navigateTab(tab,value){
  const url=normalize(value);tab.url=url;tab.title=url;tab.webview.src=url;
  if(tab.id===state.active){$('address').value=url;showStart(false);showUtility(false);}
  tone(540);
}
function navigate(value){const t=activeTab();if(t)navigateTab(t,value);}
function showStart(show){$('startPage').classList.toggle('hidden',!show);}
function showUtility(show){$('utilityView').classList.toggle('hidden',!show);$('browserView').classList.toggle('hidden',show);}
function showUtilityPage(page){
  showUtility(true);document.querySelectorAll('.rail-btn').forEach(b=>b.classList.toggle('selected',b.dataset.view===page));
  const title=$('utilityTitle'),sub=$('utilitySubtitle'),body=$('utilityContent');
  body.innerHTML='';
  const card=(heading,desc,html)=>{const d=document.createElement('div');d.className='setting-card';d.innerHTML='<h3>'+heading+'</h3><p>'+desc+'</p>'+html;body.appendChild(d);};
  if(page==='settings'){
    title.textContent='Настройки';sub.textContent='Персонализируй Orion под себя.';
    body.className='settings-grid';
    card('Оформление','Выбери светлую или тёмную тему.','<button data-theme-choice="dark">Тёмная</button><button data-theme-choice="light">Светлая</button>');
    card('Звуки','Небольшие звуки интерфейса.','<button id="soundToggle"></button>');
    card('Прокси','Подключение через внешний прокси. Прокси не является полноценным VPN.','<input id="proxyRules" type="text" placeholder="http=127.0.0.1:8080;https=127.0.0.1:8080"><br><button id="proxyApply" class="primary">Применить прокси</button><button id="proxySystem">Системный</button><button id="proxyDirect">Отключить</button><p id="proxyStatus"></p>');
    card('Загрузки','Папка для загруженных файлов.','<button id="showDownloads">Открыть раздел загрузок</button>');
    body.querySelectorAll('[data-theme-choice]').forEach(b=>b.onclick=()=>setTheme(b.dataset.themeChoice));
    $('soundToggle').textContent=state.sound?'Звуки включены':'Звуки выключены';
    $('soundToggle').onclick=()=>{state.sound=!state.sound;localStorage.setItem('orion-sound',state.sound?'on':'off');$('soundToggle').textContent=state.sound?'Звуки включены':'Звуки выключены';tone();};
    $('proxyApply').onclick=async()=>{const r=await window.orion.setProxy({mode:'fixed_servers',proxyRules:$('proxyRules').value});$('proxyStatus').textContent=r.message;toast(r.message);};
    $('proxySystem').onclick=async()=>{const r=await window.orion.setProxy({mode:'system'});$('proxyStatus').textContent=r.message;};
    $('proxyDirect').onclick=async()=>{const r=await window.orion.setProxy({mode:'direct'});$('proxyStatus').textContent=r.message;};
    $('showDownloads').onclick=()=>showUtilityPage('downloads');
  } else if(page==='extensions'){
    title.textContent='Расширения';sub.textContent='Управление установленными дополнениями Chromium.';
    body.className='';
    const actions=document.createElement('div');actions.className='setting-card';actions.innerHTML='<h3>Добавить расширение</h3><p>Можно открыть Chrome Web Store, импортировать CRX-файл или выбрать распакованную папку. Прямая установка кнопкой магазина в Electron ограничена.</p><button id="openStore" class="primary">Chrome Web Store ↗</button><button id="installCrx">Установить CRX</button><button id="installFolder">Установить из папки</button>';body.appendChild(actions);
    $('openStore').onclick=()=>window.orion.openExternal('https://chromewebstore.google.com/');
    $('installCrx').onclick=async()=>{const r=await window.orion.installCrx();if(r.ok)toast('Установлено: '+r.extension.name);else if(!r.canceled)toast(r.error);renderExtensions();};
    $('installFolder').onclick=async()=>{const r=await window.orion.installExtensionFolder();if(r.ok)toast('Установлено: '+r.extension.name);else if(!r.canceled)toast(r.error);renderExtensions();};
    renderExtensions();
  } else if(page==='bookmarks'){
    title.textContent='Закладки';sub.textContent='Сохранённые страницы.';body.className='';
    if(!state.bookmarks.length)card('Пока пусто','Добавляй сайты кнопкой ☆ в адресной строке.','');
    state.bookmarks.forEach(x=>{const d=document.createElement('div');d.className='history-row';d.textContent=x.title+' — '+x.url;d.onclick=()=>{showUtility(false);navigate(x.url);};body.appendChild(d);});
  } else if(page==='history'){
    title.textContent='История';sub.textContent='Недавно посещённые страницы.';body.className='';
    state.history.slice(0,100).forEach(x=>{const d=document.createElement('div');d.className='history-row';d.textContent=x.title+' — '+x.url;d.onclick=()=>{showUtility(false);navigate(x.url);};body.appendChild(d);});
    const clear=document.createElement('button');clear.textContent='Очистить историю';clear.onclick=()=>{state.history=[];localStorage.setItem('orion-history','[]');showUtilityPage('history');};body.prepend(clear);
  } else if(page==='downloads'){
    title.textContent='Загрузки';sub.textContent='Файлы, загруженные через Orion.';body.className='';
    window.orion.getDownloadFolder().then(p=>{const d=document.createElement('div');d.className='setting-card';d.textContent='Папка: '+p;body.prepend(d);});
    const d=document.createElement('div');d.className='setting-card';d.textContent='Новые загрузки будут отображаться здесь и сохраняться в папку Orion Browser.';body.appendChild(d);
  } else {title.textContent='Orion';sub.textContent='';}
}
async function renderExtensions(){
  const list=await window.orion.listExtensions();const body=$('utilityContent');
  body.querySelectorAll('.extension-card').forEach(x=>x.remove());
  if(!list.length){const p=document.createElement('p');p.className='muted';p.textContent='Расширения пока не установлены.';body.appendChild(p);}
  list.forEach(ext=>{const d=document.createElement('div');d.className='extension-card';const info=document.createElement('div');const h=document.createElement('h3');h.textContent=ext.name;const small=document.createElement('small');small.textContent='Версия '+ext.version+' · '+ext.id;info.append(h,small);const remove=document.createElement('button');remove.textContent='Удалить';remove.onclick=async()=>{await window.orion.removeExtension(ext.id);renderExtensions();};d.append(info,remove);body.appendChild(d);});
}
function pushHistory(tab){
  if(!tab.url||!/^https?:/i.test(tab.url))return;
  const last=state.history[0];if(last&&last.url===tab.url)return;
  state.history.unshift({url:tab.url,title:tab.title,time:Date.now()});state.history=state.history.slice(0,500);
  localStorage.setItem('orion-history',JSON.stringify(state.history));
}
function setTheme(theme){state.theme=theme;document.body.dataset.theme=theme;localStorage.setItem('orion-theme',theme);tone(740);}
$('newTab').onclick=()=>createTab();
$('back').onclick=()=>{const t=activeTab();if(t&&t.webview.canGoBack())t.webview.goBack();};
$('forward').onclick=()=>{const t=activeTab();if(t&&t.webview.canGoForward())t.webview.goForward();};
$('reload').onclick=()=>{const t=activeTab();if(t)t.webview.reload();};
$('address').addEventListener('keydown',e=>{if(e.key==='Enter')submitSearchOrNavigate(e.target.value);});
$('startSearch').addEventListener('keydown',e=>{if(e.key==='Enter')navigate(e.target.value);});
$('searchGo').onclick=()=>submitSearchOrNavigate($('startSearch').value);
$('searchEngine').value=state.engine;
$('searchEngine').addEventListener('change',e=>{state.engine=e.target.value;localStorage.setItem('orion-engine',state.engine);toast('Поиск: '+(state.engine==='both'?'Google + Яндекс':state.engine==='yandex'?'Яндекс':'Google'));});
$('bookmark').onclick=()=>{const t=activeTab();if(!t||!t.url||!/^https?:/.test(t.url))return;state.bookmarks.unshift({url:t.url,title:t.title});localStorage.setItem('orion-bookmarks',JSON.stringify(state.bookmarks));toast('Добавлено в закладки');tone(800);};
$('extensionsShortcut').onclick=()=>showUtilityPage('extensions');
$('menu').onclick=()=>showUtilityPage('settings');
document.querySelectorAll('.rail-btn').forEach(b=>b.onclick=()=>{if(b.dataset.view==='browser'){showUtility(false);document.querySelectorAll('.rail-btn').forEach(x=>x.classList.toggle('selected',x===b));}else showUtilityPage(b.dataset.view);});
document.querySelectorAll('[data-url]').forEach(b=>b.onclick=()=>navigate(b.dataset.url));
window.orion.onDownloadStarted(d=>toast('Началась загрузка: '+d.name));
window.orion.onDownloadFinished(d=>{toast((d.state==='completed'?'Загрузка завершена: ':'Загрузка прервана: ')+d.name);tone(880);});
window.orion.onDownloadProgress(()=>{});
document.addEventListener('keydown',e=>{
  if((e.ctrlKey||e.metaKey)&&e.key.toLowerCase()==='l'){$('address').focus();$('address').select();e.preventDefault();}
  if((e.ctrlKey||e.metaKey)&&e.key.toLowerCase()==='t'){createTab();e.preventDefault();}
  if((e.ctrlKey||e.metaKey)&&e.key.toLowerCase()==='w'){if(state.active)closeTab(state.active);e.preventDefault();}
});
document.body.dataset.theme=state.theme;
createTab();