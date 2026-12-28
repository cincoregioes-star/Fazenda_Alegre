/* Botão "Baixar app": instala o jogo no celular direto pelo navegador, sem loja. */
(function () {
  var ONDE = "#intro", ATE = "", POS = 'top:8px;left:8px';
  if ('serviceWorker' in navigator && /^https?:/.test(location.protocol)) addEventListener('load', function () { navigator.serviceWorker.register('sw.js').catch(function () {}); });
  if (matchMedia('(display-mode: standalone), (display-mode: fullscreen)').matches && !document.fullscreenElement || navigator.standalone) return;
  var pedido = null, usado = false, instalado = false;
  addEventListener('beforeinstallprompt', function (e) { e.preventDefault(); pedido = e; });
  addEventListener('appinstalled', function () { instalado = true; });
  function pronto() {
    var b = document.createElement('button'); b.id = 'btBaixarApp'; b.type = 'button'; b.textContent = '⬇️ Baixar app';
    b.style.cssText = 'position:fixed;' + POS + ';z-index:99999;width:auto;min-height:40px;margin:0;padding:8px 14px;border:2px solid #7a4a00;border-radius:999px;background:#ffd35a;color:#2b1800;font:700 14px/1.2 system-ui,sans-serif;box-shadow:0 3px 8px #0006;cursor:pointer;touch-action:manipulation';
    ['pointerdown', 'touchstart', 'mousedown', 'keydown'].forEach(function (t) { b.addEventListener(t, function (e) { e.stopPropagation(); }, { passive: true }); });
    b.onclick = function (e) {
      e.stopPropagation();
      if (pedido) { pedido.prompt(); pedido = null; return; }
      var ios = /iphone|ipad|ipod/i.test(navigator.userAgent) || (/Macintosh/.test(navigator.userAgent) && navigator.maxTouchPoints > 1);
      var d = document.createElement('div');
      d.style.cssText = 'position:fixed;inset:0;z-index:100000;background:#000b;display:flex;align-items:center;justify-content:center;padding:20px';
      d.innerHTML = '<div style="background:#fff;color:#222;border-radius:16px;padding:20px;max-width:340px;max-height:90vh;overflow:auto;text-align:left;font:16px/1.5 system-ui,sans-serif"><b style="font-size:18px">Baixar o app</b><p style="margin:10px 0">' +
        (ios ? 'No iPhone ou iPad (Safari):<br>1. Toque em <b>Compartilhar</b> ⬆️<br>2. Escolha <b>Adicionar à Tela de Início</b><br>3. Toque em <b>Adicionar</b>'
             : 'No celular (Chrome):<br>1. Toque no menu <b>⋮</b><br>2. Escolha <b>Instalar app</b> ou <b>Adicionar à tela inicial</b><br>3. Confirme em <b>Instalar</b>') +
        '</p><p style="margin:0 0 12px;font-size:13px;color:#555">Se abriu pelo Instagram ou WhatsApp, abra primeiro no navegador (menu ⋮ → Abrir no navegador).</p><button type="button" style="width:100%;padding:11px;border:0;border-radius:10px;background:#ffd35a;color:#2b1800;font:700 16px system-ui">Entendi</button></div>';
      d.querySelector('button').onclick = function () { d.remove(); };
      ['pointerdown', 'touchstart', 'mousedown', 'keydown', 'click'].forEach(function (t) { d.addEventListener(t, function (e) { e.stopPropagation(); }, { passive: true }); });
      document.body.appendChild(d);
    };
    document.body.appendChild(b);
    if (ATE) document.addEventListener('pointerdown', function (e) { if (e.target.closest && e.target.closest(ATE)) usado = true; }, true);
    function ver() {
      var ok = !usado && !instalado;
      if (ok && ONDE) { var el = document.querySelector(ONDE); ok = !!el && el.getClientRects().length > 0 && getComputedStyle(el).visibility !== 'hidden'; }
      b.style.display = ok ? 'block' : 'none';
    }
    ver(); setInterval(ver, 500);
  }
  if (document.body) pronto(); else addEventListener('DOMContentLoaded', pronto);
})();
