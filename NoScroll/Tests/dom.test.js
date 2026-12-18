const {test} = require('node:test');
const assert = require('node:assert/strict');
const {JSDOM} = require('jsdom');
const code = require('node:fs').readFileSync('App/filters.js','utf8');

function page(t, path, html, options = {}, host = 'www.instagram.com') {
  const {window:w} = new JSDOM('<main>'+html+'</main>', {
    url:'https://'+host+path, runScripts:'outside-only', pretendToBeVisual:true
  });
  t.after(async () => { await new Promise(r=>setImmediate(r)); w.close(); });
  w.prefs = {explore:'search', ads:true, stories:true, suggestions:true, short:true, ...options};
  w.eval(code);
  return w;
}
const hidden = (w,s) => w.getComputedStyle(w.document.querySelector(s)).display === 'none';
const grid = '<input type="search"><a href="/p/1">Photo</a><a href="/user/">User</a>';
const post = text => '<article><header><span>'+text+'</span></header></article>';
test('Busca preserva campo e perfis e volta ao feed',t=>{
  const w=page(t,'/explore/',grid);
  assert.ok(hidden(w,'a'));
  assert.ok(!hidden(w,'input') && !hidden(w,'a:last-child'));
  w.history.pushState({},'','/');
  assert.ok(!hidden(w,'a'));
});
test('Fotos e modo normal',t=>{
  for (const explore of ['photos','normal']) {
    const w=page(t,'/explore/',grid+'<a href="/p/2"><video></video></a>',{explore});
    assert.equal(hidden(w,'a:last-child'),explore==='photos');
    assert.ok(!hidden(w,'a'));
  }
});
test('Anúncio dinâmico e reciclagem do artigo',async t=>{
  const w=page(t,'/','');
  const main=w.document.querySelector('main');
  main.innerHTML=post('Sponsored');
  await new Promise(r=>w.setTimeout(r,60));
  assert.ok(hidden(w,'article'));
  main.querySelector('span').textContent='Amigo';
  await new Promise(r=>w.setTimeout(r,60));
  assert.ok(!hidden(w,'article'));
});
test('Direct e Stories',t=>{
  const w=page(t,'/direct/inbox/',post('Patrocinado')+'<a href="/stories/user">Story</a>');
  assert.ok(!hidden(w,'article')&&!hidden(w,'a'));
});
test('Preferências independentes',t=>{
  const w=page(t,'/',post('Publicidad')+post('Sugestões para você')+'<a href="/reels/">Reels</a>',{ads:false,short:false});
  assert.ok(!hidden(w,'article')&&hidden(w,'article:nth-child(2)')&&!hidden(w,'a'));
});
test('Anúncios do YouTube preservam vídeo',t=>{
  const w=page(t,'/watch','<ytm-ad-slot-renderer></ytm-ad-slot-renderer><video></video>',{},'m.youtube.com');
  assert.ok(hidden(w,'ytm-ad-slot-renderer')&&!hidden(w,'video'));
});
