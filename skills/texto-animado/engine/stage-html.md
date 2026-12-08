# stage.html

Palco HTML onde os estilos são desenhados.

Copie o bloco abaixo, sem alterar nada, para `~/.texto-animado/stage.html`.

~~~~html
<!doctype html>
<html><head><meta charset="utf-8">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:wght@500;800&family=DM+Sans:wght@400;700&family=DM+Mono:wght@500&family=Caveat:wght@700&family=Instrument+Serif:ital@0;1&display=block">
<style>
:root{
  /* tema padrão @willames.ia (paleta Noite). Troque em theme.json */
  --bg:#0B0F1A; --card:#111827; --card2:#182134; --edge:#2E3A52;
  --text:#F4F7FB; --muted:#97A1B5; --accent:#C6FF00; --accent2:#00E5FF; --on-accent:#0B0F1A;
}
html,body{margin:0;padding:0;background:transparent;overflow:hidden}
#stage{position:relative;width:1080px;overflow:hidden}
#stage>*{position:absolute;inset:0}
#bgimg,#cutimg{width:100%;height:100%;object-fit:cover;display:none}
.hero{font-family:'Bricolage Grotesque',sans-serif;font-weight:800;letter-spacing:-0.035em;line-height:.95;color:var(--text);
  text-shadow:0 6px 30px rgba(0,0,0,.35)}
.body{font-family:'DM Sans',sans-serif;color:var(--text)}
.mono{font-family:'DM Mono',monospace;font-weight:500;color:var(--text)}
.hand{font-family:'Caveat',cursive;font-weight:700;color:var(--text);text-shadow:0 4px 20px rgba(0,0,0,.4)}
.serif{font-family:'Instrument Serif',serif;color:var(--text);text-shadow:0 4px 24px rgba(0,0,0,.4)}
.outline{color:transparent;-webkit-text-stroke:3px var(--text);text-shadow:none}
.outline-fill{color:var(--accent);text-shadow:0 6px 30px rgba(0,0,0,.35)}
.glass{background:linear-gradient(135deg,rgba(255,255,255,.22),rgba(255,255,255,.07));border:2px solid rgba(255,255,255,.38);
  border-radius:32px;box-shadow:inset 0 1px 0 rgba(255,255,255,.5),0 20px 60px rgba(0,0,0,.25)}
.card{background:var(--card);border:2px solid var(--edge);border-radius:24px;box-shadow:8px 8px 0 var(--edge);padding:44px 48px}
.tag{font-family:'DM Mono',monospace;font-weight:500;background:var(--accent2);color:var(--on-accent);padding:8px 16px;border-radius:8px;letter-spacing:.08em;text-transform:uppercase}
.tag-dark{background:var(--bg);color:var(--accent);border:2px solid var(--edge)}
.pill{font-family:'DM Sans',sans-serif;font-weight:700;font-size:40px;background:var(--text);color:var(--bg);padding:12px 26px;border-radius:14px;
  border:2px solid var(--bg);box-shadow:4px 4px 0 var(--bg)}
.stamp{font-family:'Bricolage Grotesque',sans-serif;font-weight:800;color:var(--accent);border:10px solid var(--accent);border-radius:18px;padding:6px 34px;letter-spacing:-0.02em;
  text-shadow:none;box-shadow:0 0 0 4px rgba(11,15,26,.25)}
.term{background:var(--bg);border:2px solid var(--edge);border-radius:20px;box-shadow:8px 8px 0 var(--edge);overflow:hidden}
.term-bar{display:flex;gap:12px;align-items:center;padding:18px 22px;background:var(--card2);border-bottom:2px solid var(--edge)}
.term-bar i{width:18px;height:18px;border-radius:50%;background:var(--edge);display:block}
.term-bar i:first-child{background:var(--accent)}
.term-bar span{margin-left:auto;font-size:24px;color:var(--muted)}
.term-body{font-size:44px;line-height:1.35;padding:30px 34px 36px;white-space:pre-wrap;word-break:break-word}
.cursor{display:inline-block;width:.55em;height:1em;background:var(--accent);vertical-align:-0.12em;margin-left:4px}
.hl{background-image:linear-gradient(var(--accent),var(--accent));background-repeat:no-repeat;background-position:0 60%;
  padding:0 .12em;border-radius:6px;-webkit-box-decoration-break:clone;box-decoration-break:clone;text-shadow:none}
.cap{text-shadow:0 4px 0 rgba(11,15,26,.9),0 8px 30px rgba(0,0,0,.4)}
.label{position:absolute;left:0;right:0;bottom:0;padding:26px 30px;background:var(--bg);display:flex;gap:18px;align-items:baseline;border-top:3px solid var(--accent)}
</style></head>
<body>
<div id="stage">
  <img id="bgimg"><div id="back"></div><img id="cutimg"><div id="front"></div><div id="lbl"></div>
</div>
<script src="styles.js"></script>
<script>
window.setup = function (plan, stageH, theme) {
  window.PLAN = plan; window.STAGE_H = stageH;
  document.getElementById('stage').style.height = stageH + 'px';
  for (const [k, v] of Object.entries(theme || {})) document.documentElement.style.setProperty('--' + k, v);
};
</script>
</body></html>
~~~~
