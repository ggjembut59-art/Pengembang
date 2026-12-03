<!DOCTYPE html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>Panel Pengembang</title>
<style>
:root{--bg:#0b0e13;--win:#141922;--bar:#1c232f;--line:#262f3d;--text:#e8edf4;--muted:#7f8b9c;--accent:#ff6a00;--ok:#38d27a;--warn:#f5c542;--err:#ff5d5d;color-scheme:dark;box-sizing:border-box;padding-top:env(safe-area-inset-top,0px);padding-bottom:env(safe-area-inset-bottom,0px)}
@media (prefers-color-scheme:light){:root:not([data-theme="dark"]){--bg:#e9edf3;--win:#ffffff;--bar:#eef1f6;--line:#d8dee8;--text:#151a22;--muted:#5f6b7b;--ok:#17a559;--warn:#b98a00;--err:#d63a3a;color-scheme:light}}
:root[data-theme="dark"]{--bg:#0b0e13;--win:#141922;--bar:#1c232f;--line:#262f3d;--text:#e8edf4;--muted:#7f8b9c}
*{box-sizing:border-box}
html{scroll-padding-top:env(safe-area-inset-top,0px)}
body{margin:0;background:var(--bg);color:var(--text);font-family:system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;min-height:100vh;padding:14px}
.win{max-width:760px;margin:0 auto;background:var(--win);border:1px solid var(--line);border-radius:14px;overflow:hidden;display:flex;flex-direction:column;height:calc(100vh - 28px);min-height:480px}
.title{display:flex;align-items:center;gap:8px;padding:10px 12px;background:var(--bar);border-bottom:1px solid var(--line);font-size:13px}
.title b{flex:1}
.dot{width:10px;height:10px;border-radius:50%;background:var(--ok)}
.body{flex:1;display:flex;min-height:0}
.apps{width:170px;flex:none;border-right:1px solid var(--line);overflow-y:auto;padding:8px}
.app{display:flex;align-items:center;gap:8px;width:100%;text-align:left;background:none;border:0;color:var(--text);padding:9px 8px;border-radius:9px;font-size:13px;cursor:pointer}
.app:hover{background:var(--bar)}
.app.on{background:var(--bar);outline:1px solid var(--accent)}
.ic{width:24px;height:24px;border-radius:7px;display:grid;place-items:center;font-size:12px;font-weight:700;color:#fff;flex:none}
.app small{display:block;color:var(--muted);font-size:10px}
.main{flex:1;display:flex;flex-direction:column;min-width:0}
.tabs{display:flex;gap:2px;padding:6px 8px 0;border-bottom:1px solid var(--line);overflow-x:auto}
.tab{background:none;border:0;color:var(--muted);padding:8px 12px;font-size:13px;cursor:pointer;border-bottom:2px solid transparent;white-space:nowrap}
.tab.on{color:var(--text);border-color:var(--accent)}
.view{flex:1;overflow:auto;padding:10px 12px;font-family:ui-monospace,Menlo,Consolas,monospace;font-size:12px;line-height:1.6}
.ln{white-space:pre-wrap;word-break:break-word}
.i{color:var(--muted)}.o{color:var(--ok)}.w{color:var(--warn)}.e{color:var(--err)}.a{color:var(--accent)}
table{width:100%;border-collapse:collapse}
td,th{text-align:left;padding:5px 6px;border-bottom:1px solid var(--line);font-weight:400}
th{color:var(--muted)}
.bar{height:6px;background:var(--bar);border-radius:3px;overflow:hidden;margin:4px 0 10px}
.bar i{display:block;height:100%;background:var(--accent);transition:width .6s}
.cmd{display:flex;gap:8px;padding:8px;border-top:1px solid var(--line);background:var(--bar)}
.cmd span{color:var(--accent);font-family:ui-monospace,monospace;align-self:center}
.cmd input{flex:1;min-width:0;background:none;border:0;outline:0;color:var(--text);font:13px ui-monospace,Menlo,Consolas,monospace}
.cmd button{background:var(--accent);border:0;color:#fff;border-radius:8px;padding:6px 12px;cursor:pointer;font-size:12px}
.aiwrap{font-family:system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;font-size:13px;line-height:1.5}
.aiwrap p{margin:0 0 10px}
.aibtns{display:flex;gap:6px;margin-bottom:10px;flex-wrap:wrap}
.aib{background:var(--bar);color:var(--text);border:1px solid var(--line);border-radius:8px;padding:6px 10px;font-size:12px;cursor:pointer}
.aiin{width:100%;background:var(--bar);color:var(--text);border:1px solid var(--line);border-radius:8px;padding:8px 10px;font-size:13px;margin-bottom:8px}
.msg{margin:6px 0;padding:8px 10px;border-radius:10px;white-space:pre-wrap;word-break:break-word}
.msg.u{background:var(--bar);margin-left:24px}
.msg.b{border:1px solid var(--line);margin-right:24px}
@media (max-width:560px){
  .body{flex-direction:column}
  .apps{width:100%;display:flex;gap:6px;border-right:0;border-bottom:1px solid var(--line);overflow-x:auto;overflow-y:hidden}
  .app{width:auto;flex:none}
  .app small{display:none}
}
</style>
</head>
<body>
<div class="win">
  <div class="title"><span class="dot"></span><b id="ttl">Panel Pengembang</b><span class="i" id="clk"></span></div>
  <div class="body">
    <div class="apps" id="apps"></div>
    <div class="main">
      <div class="tabs" id="tabs">
        <button class="tab on" data-v="console">Konsol</button>
        <button class="tab" data-v="elemen">Elemen</button>
        <button class="tab" data-v="jaringan">Jaringan</button>
        <button class="tab" data-v="performa">Performa</button>
        <button class="tab" data-v="ai">AI</button>
      </div>
      <div class="view" id="view"></div>
      <div class="cmd"><span>&gt;</span><input id="in" placeholder="ketik perintah, contoh: help" autocomplete="off" autocapitalize="off"><button id="go">Jalankan</button></div>
    </div>
  </div>
</div>

<script>
(function(){
  var APPS=[
    {n:'Peta Kota',p:'com.demo.maps',c:'#3b82f6',cpu:34,mem:212},
    {n:'Chat Cepat',p:'com.demo.chat',c:'#22c55e',cpu:12,mem:148},
    {n:'Toko Online',p:'com.demo.shop',c:'#f97316',cpu:51,mem:304},
    {n:'Game Aksi',p:'com.demo.action',c:'#a855f7',cpu:78,mem:512}
  ];
  var MODELS=[['claude-haiku-5-5','Haiku 5.5 (hemat)'],['claude-sonnet-5-5','Sonnet 5.5 (lebih pintar)']];
  var cur=0,tab='console',logs={};
  var ai={msgs:[],busy:false,err:''};
  APPS.forEach(function(a,i){logs[i]=[['i','Sesi dimulai untuk '+a.p],['o','Layanan siap']]});
  var view=document.getElementById('view'),inp=document.getElementById('in'),goBtn=document.getElementById('go');

  function lsGet(k){try{return localStorage.getItem(k)||''}catch(e){return ''}}
  function lsSet(k,v){try{localStorage.setItem(k,v)}catch(e){}}
  function lsDel(k){try{localStorage.removeItem(k)}catch(e){}}
  function esc(s){return String(s).replace(/[&<>]/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;'}[c]})}

  function drawApps(){
    document.getElementById('apps').innerHTML=APPS.map(function(a,i){return '<button class="app'+(i===cur?' on':'')+'" data-i="'+i+'"><span class="ic" style="background:'+a.c+'">'+a.n[0]+'</span><span>'+a.n+'<small>'+a.p+'</small></span></button>'}).join('');
  }

  function aiHtml(){
    var key=lsGet('ai_key');
    if(!key){
      return '<div class="aiwrap"><p>Masukkan kunci API Anthropic untuk memakai AI. Kunci hanya disimpan di ponsel ini.</p><input id="keyIn" class="aiin" type="password" placeholder="sk-ant-..." autocomplete="off" autocapitalize="off"><div class="aibtns"><button class="aib" data-act="savekey">Simpan kunci</button></div><p class="i">Dapatkan kunci di console.anthropic.com. Pemakaian dikenai biaya per permintaan.</p></div>';
    }
    var model=lsGet('ai_model')||MODELS[0][0];
    var label=MODELS[0][0]===model?MODELS[0][1]:MODELS[1][1];
    var msgs=ai.msgs.map(function(m){return '<div class="msg '+(m.role==='user'?'u':'b')+'">'+esc(m.content)+'</div>'}).join('');
    if(ai.busy)msgs+='<div class="msg b i">Sedang berpikir...</div>';
    if(ai.err)msgs+='<div class="msg b e">'+esc(ai.err)+'</div>';
    if(!ai.msgs.length&&!ai.busy&&!ai.err)msgs='<div class="i">Ketik pertanyaan di kolom bawah, lalu tekan Kirim.</div>';
    return '<div class="aiwrap"><div class="aibtns"><button class="aib" data-act="model">Model: '+label+'</button><button class="aib" data-act="clear">Bersihkan</button><button class="aib" data-act="delkey">Hapus kunci</button></div>'+msgs+'</div>';
  }

  function draw(){
    var a=APPS[cur];
    document.getElementById('ttl').textContent=a.n+' · '+a.p;
    if(tab==='console'){
      view.innerHTML=logs[cur].map(function(l){return '<div class="ln '+l[0]+'">'+esc(l[1])+'</div>'}).join('');
      view.scrollTop=view.scrollHeight;
    }else if(tab==='elemen'){
      view.innerHTML='<div class="ln"><span class="a">&lt;Window&gt;</span>\n  <span class="a">&lt;Toolbar</span> id="top"<span class="a">/&gt;</span>\n  <span class="a">&lt;List</span> id="isi" items="24"<span class="a">&gt;</span>\n    <span class="a">&lt;Card</span> class="item"<span class="a">/&gt;</span> <span class="i">x24</span>\n  <span class="a">&lt;/List&gt;</span>\n  <span class="a">&lt;Button</span> id="aksi" text="Mulai"<span class="a">/&gt;</span>\n<span class="a">&lt;/Window&gt;</span></div>';
    }else if(tab==='jaringan'){
      view.innerHTML='<table><tr><th>Metode</th><th>Alamat</th><th>Status</th><th>Waktu</th></tr>'+
      [['GET','/api/data','200','84 ms','o'],['POST','/api/login','200','121 ms','o'],['GET','/api/gambar/7','404','46 ms','e'],['GET','/api/notif','200','63 ms','o'],['PUT','/api/profil','500','210 ms','e']].map(function(r){return '<tr><td>'+r[0]+'</td><td>'+r[1]+'</td><td class="'+r[4]+'">'+r[2]+'</td><td>'+r[3]+'</td></tr>'}).join('')+'</table>';
    }else if(tab==='performa'){
      view.innerHTML='<div>CPU <span class="a">'+a.cpu+'%</span></div><div class="bar"><i style="width:'+a.cpu+'%"></i></div><div>Memori <span class="a">'+a.mem+' MB</span></div><div class="bar"><i style="width:'+Math.min(100,a.mem/6)+'%"></i></div><div>Thread aktif <span class="a">'+(4+cur*2)+'</span></div>';
    }else{
      view.innerHTML=aiHtml();
      view.scrollTop=view.scrollHeight;
    }
  }

  function ask(text){
    var key=lsGet('ai_key');
    if(!key){ai.err='Simpan kunci API dulu.';draw();return}
    if(ai.busy)return;
    ai.err='';
    ai.msgs.push({role:'user',content:text});
    ai.busy=true;
    draw();
    var hist=ai.msgs.slice(-12);
    while(hist.length&&hist[0].role!=='user')hist.shift();
    fetch('https://api.anthropic.com/v1/messages',{
      method:'POST',
      headers:{
        'content-type':'application/json',
        'x-api-key':key,
        'anthropic-version':'2023-06-01',
        'anthropic-dangerous-direct-browser-access':'true'
      },
      body:JSON.stringify({
        model:lsGet('ai_model')||MODELS[0][0],
        max_tokens:1024,
        system:'Kamu asisten di dalam panel pengembang melayang di ponsel. Jawab singkat dan jelas dalam bahasa Indonesia, kecuali diminta lain.',
        messages:hist
      })
    }).then(function(r){
      return r.json().then(function(d){return {ok:r.ok,d:d}});
    }).then(function(x){
      ai.busy=false;
      if(!x.ok){
        ai.err=(x.d&&x.d.error&&x.d.error.message)||'Permintaan gagal';
        ai.msgs.pop();
      }else{
        var t=(x.d.content||[]).map(function(c){return c.text||''}).join('');
        ai.msgs.push({role:'assistant',content:t||'(kosong)'});
      }
      draw();
    }).catch(function(e){
      ai.busy=false;
      ai.err='Gagal terhubung: '+e.message;
      ai.msgs.pop();
      draw();
    });
  }

  view.addEventListener('click',function(e){
    var b=e.target.closest('[data-act]');
    if(!b)return;
    var act=b.getAttribute('data-act');
    if(act==='savekey'){
      var el=document.getElementById('keyIn');
      var v=el?el.value.trim():'';
      if(v){lsSet('ai_key',v);ai.err=''}
    }else if(act==='delkey'){
      lsDel('ai_key');ai.msgs=[];ai.err='';
    }else if(act==='clear'){
      ai.msgs=[];ai.err='';
    }else if(act==='model'){
      var cm=lsGet('ai_model')||MODELS[0][0];
      lsSet('ai_model',cm===MODELS[0][0]?MODELS[1][0]:MODELS[0][0]);
    }
    draw();
  });

  function say(k,t){logs[cur].push([k,t]);if(tab==='console')draw()}

  function run(c){
    c=c.trim();if(!c)return;
    if(tab==='ai'){ask(c);return}
    say('a','> '+c);
    var a=APPS[cur],p=c.split(/\s+/),k=p[0].toLowerCase();
    if(k==='help')say('i','perintah: help, info, ping, mem, clear, restart, tab <nama> (konsol, elemen, jaringan, performa, ai)');
    else if(k==='info')say('o',a.n+' | '+a.p+' | CPU '+a.cpu+'% | RAM '+a.mem+' MB');
    else if(k==='ping')say('o','balasan dari server: '+(20+Math.floor(Math.random()*40))+' ms');
    else if(k==='mem')say('w','memori terpakai '+a.mem+' MB dari 2048 MB');
    else if(k==='clear'){logs[cur]=[];draw()}
    else if(k==='restart'){say('w','memulai ulang '+a.n+'...');setTimeout(function(){say('o','aplikasi berjalan kembali')},700)}
    else if(k==='tab'&&p[1]){var m={konsol:'console',console:'console',elemen:'elemen',jaringan:'jaringan',performa:'performa',ai:'ai'}[p[1].toLowerCase()];if(m){setTab(m)}else say('e','tab tidak dikenal')}
    else say('e','perintah tidak dikenal: '+k+' (ketik help)');
  }

  function setTab(t){
    tab=t;
    document.querySelectorAll('.tab').forEach(function(b){b.classList.toggle('on',b.dataset.v===t)});
    inp.placeholder=t==='ai'?'tanya AI...':'ketik perintah, contoh: help';
    goBtn.textContent=t==='ai'?'Kirim':'Jalankan';
    draw();
  }

  document.getElementById('apps').onclick=function(e){var b=e.target.closest('.app');if(!b)return;cur=+b.dataset.i;drawApps();draw()};
  document.getElementById('tabs').onclick=function(e){var b=e.target.closest('.tab');if(b)setTab(b.dataset.v)};
  goBtn.onclick=function(){run(inp.value);inp.value=''};
  inp.onkeydown=function(e){if(e.key==='Enter'){run(inp.value);inp.value=''}};

  setInterval(function(){
    var a=APPS[cur];a.cpu=Math.max(5,Math.min(95,a.cpu+Math.round((Math.random()-.5)*8)));
    document.getElementById('clk').textContent=new Date().toLocaleTimeString('id-ID',{hour:'2-digit',minute:'2-digit',second:'2-digit'});
    if(tab==='performa')draw();
  },1500);

  drawApps();draw();
})();
</script>
</body>
</html>
