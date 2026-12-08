# styles.js

Os 20 estilos de texto animado.

Copie o bloco abaixo, sem alterar nada, para `~/.texto-animado/styles.js`.

~~~~javascript
// 20 estilos de texto animado. Cada estilo desenha um "cue" num tempo local (lt, segundos desde o início do cue).
// Coordenadas: palco de 1080 px de largura; altura = 1080 * (altura/largura do vídeo).
// Determinístico: a mesma entrada sempre gera o mesmo quadro (necessário pro render quadro a quadro).
(function () {
  const clamp = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v));
  const lerp = (a, b, p) => a + (b - a) * p;
  const E = {
    out: (p) => 1 - Math.pow(1 - p, 3),
    inOut: (p) => (p < 0.5 ? 4 * p * p * p : 1 - Math.pow(-2 * p + 2, 3) / 2),
    back: (p) => { const c1 = 1.70158, c3 = c1 + 1; return 1 + c3 * Math.pow(p - 1, 3) + c1 * Math.pow(p - 1, 2); },
  };
  const esc = (s) => String(s ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  // entrada/saída padrão
  const io = (lt, d, tin = 0.35, tout = 0.25) => ({ i: clamp(lt / tin), o: clamp((d - lt) / tout) });
  const fit = (text, max, min, width = 940, k = 0.62) => Math.round(clamp(width / (Math.max(1, String(text).length) * k), min, max));
  const Y = (c, def) => (c.y ?? def) * H();
  const X = (c, def) => (c.x ?? def) * 1080;
  const H = () => window.STAGE_H || 1920;
  const box = (x, y, inner, extra = '') =>
    `<div style="position:absolute;left:${x}px;top:${y}px;transform:translate(-50%,-50%) ${extra};white-space:nowrap">${inner}</div>`;

  const S = {};

  // ───────── IMPACTO ─────────
  S['palavra-gigante'] = {
    name: 'Palavra gigante', group: 'Impacto', layer: 'front',
    render(c, lt, d) {
      const { i, o } = io(lt, d, 0.3);
      const t = String(c.text).toUpperCase();
      const fs = fit(t, 300, 110);
      const sc = lerp(1.45, 1, E.back(i));
      return box(540, Y(c, 0.6), `<div class="hero" style="font-size:${fs}px">${esc(t)}</div>`,
        `scale(${sc});opacity:${Math.min(i * 1.6, o)}`).replace('white-space:nowrap', `white-space:nowrap;opacity:${Math.min(i * 1.6, o)}`);
    },
  };

  S['texto-atras'] = {
    name: 'Texto atrás', group: 'Impacto', layer: 'back',
    render(c, lt, d) {
      const { i, o } = io(lt, d, 0.5, 0.3);
      const t = String(c.text).toUpperCase();
      const fs = fit(t, 400, 150, 1040, 0.6);
      const dy = lerp(140, 0, E.out(i));
      return `<div style="position:absolute;left:540px;top:${Y(c, 0.3) + dy}px;transform:translate(-50%,-50%);opacity:${Math.min(i * 1.5, o)};white-space:nowrap">
        <div class="hero" style="font-size:${fs}px;color:${c.color || 'var(--text)'};text-shadow:none">${esc(t)}</div></div>`;
    },
  };

  S['texto-vazado'] = {
    name: 'Texto vazado', group: 'Impacto', layer: 'front',
    render(c, lt, d) {
      const { i, o } = io(lt, d, 0.45);
      const t = String(c.text).toUpperCase();
      const fs = fit(t, 230, 90);
      const gap = lerp(0, fs * 0.92, E.out(i));
      const row = (dy, cls, op) => `<div class="hero ${cls}" style="position:absolute;left:0;right:0;text-align:center;top:${dy}px;font-size:${fs}px;opacity:${op}">${esc(t)}</div>`;
      return `<div style="position:absolute;left:0;width:1080px;top:${Y(c, 0.6) - fs / 2}px;opacity:${o}">
        ${row(-gap * 2, 'outline', 0.25 * i)}${row(-gap, 'outline', 0.55 * i)}${row(0, 'outline-fill', 1)}${row(gap, 'outline', 0.55 * i)}${row(gap * 2, 'outline', 0.25 * i)}</div>`;
    },
  };

  S['numero-atras'] = {
    name: 'Número atrás', group: 'Impacto', layer: 'back',
    render(c, lt, d) {
      const { i, o } = io(lt, d, 0.3, 0.3);
      const raw = String(c.value ?? c.text);
      const m = raw.match(/[\d.,]+/);
      let txt = raw;
      if (m) {
        const target = parseFloat(m[0].replace(/\./g, '').replace(',', '.'));
        const p = E.out(clamp(lt / Math.min(1.2, d * 0.6)));
        const v = Math.round(target * p);
        txt = raw.replace(m[0], v.toLocaleString('pt-BR'));
      }
      const fs = fit(txt, 760, 260, 1060, 0.58);
      return `<div style="position:absolute;left:540px;top:${Y(c, 0.3)}px;transform:translate(-50%,-50%) scale(${lerp(0.85, 1, E.out(i))});opacity:${Math.min(i, o)};white-space:nowrap">
        <div class="hero" style="font-size:${fs}px;color:${c.color || 'var(--accent)'};letter-spacing:-0.06em;text-shadow:none">${esc(txt)}</div></div>`;
    },
  };

  S['manchete'] = {
    name: 'Manchete correndo', group: 'Impacto', layer: 'front',
    render(c, lt, d) {
      const { i, o } = io(lt, d, 0.35);
      const t = String(c.text).toUpperCase();
      const unit = `${esc(t)}<span style="opacity:.55;margin:0 28px">•</span>`;
      const rep = unit.repeat(12);
      const sp = 260; // px/s
      const band = (bg, fg, dir, off, rot) => `<div style="position:absolute;left:-300px;width:1680px;top:${off}px;height:130px;background:${bg};transform:rotate(${rot}deg) scaleX(${E.out(i)});overflow:hidden;border-top:3px solid var(--bg);border-bottom:3px solid var(--bg)">
        <div class="hero" style="position:absolute;top:50%;transform:translate(${dir * (lt * sp) - 1200}px,-50%);font-size:84px;color:${fg};white-space:nowrap">${rep}</div></div>`;
      const sub = c.sub ? String(c.sub).toUpperCase() : t;
      const unit2 = `${esc(sub)}<span style="opacity:.55;margin:0 28px">•</span>`;
      const y = Y(c, 0.62);
      return `<div style="position:absolute;inset:0;opacity:${o}">${band('var(--accent)', 'var(--on-accent)', -1, y - 120, -5)}
        ${band('var(--bg)', 'var(--accent)', 1, y + 30, 4).replace(rep, unit2.repeat(12))}</div>`;
    },
  };

  // ───────── ELEGANTE ─────────
  S['manuscrita'] = {
    name: 'Manuscrita', group: 'Elegante', layer: 'front',
    render(c, lt, d) {
      const { o } = io(lt, d);
      const p = E.inOut(clamp(lt / 0.9));
      const fs = fit(c.text, 170, 90, 960, 0.42);
      const u = E.out(clamp((lt - 0.7) / 0.5));
      return `<div style="position:absolute;left:540px;top:${Y(c, 0.6)}px;transform:translate(-50%,-50%) rotate(-4deg);opacity:${o};white-space:nowrap;text-align:center">
        <div class="hand" style="font-size:${fs}px;clip-path:inset(-20% ${100 - p * 100}% -20% -5%)">${esc(c.text)}</div>
        <svg width="100%" height="40" viewBox="0 0 600 40" preserveAspectRatio="none" style="display:block;margin-top:-10px">
          <path d="M10 28 C 150 8, 300 8, 590 22" fill="none" stroke="var(--accent)" stroke-width="9" stroke-linecap="round"
            pathLength="1" stroke-dasharray="1" stroke-dashoffset="${1 - u}"/></svg></div>`;
    },
  };

  S['citacao'] = {
    name: 'Citação', group: 'Elegante', layer: 'front',
    render(c, lt, d) {
      const { i, o } = io(lt, d, 0.6);
      const q = E.back(clamp(lt / 0.35));
      const tx = E.out(clamp((lt - 0.15) / 0.5));
      const fs = fit(c.text, 104, 64, 1800, 0.5);
      return `<div style="position:absolute;left:90px;right:90px;top:${Y(c, 0.58)}px;transform:translateY(-50%);opacity:${o}">
        <div class="serif" style="font-size:300px;line-height:.6;color:var(--accent);transform:scale(${q});transform-origin:left bottom;height:120px">“</div>
        <div class="serif" style="font-style:italic;font-size:${fs}px;line-height:1.05;opacity:${tx};transform:translateY(${lerp(30, 0, tx)}px)">${esc(c.text)}</div>
        ${c.sub ? `<div class="mono" style="margin-top:28px;font-size:28px;color:var(--muted);letter-spacing:.12em;opacity:${E.out(clamp((lt - 0.5) / 0.4))}">— ${esc(String(c.sub).toUpperCase())}</div>` : ''}
      </div>`;
    },
  };

  S['texto-em-arco'] = {
    name: 'Texto em arco', group: 'Elegante', layer: 'front',
    render(c, lt, d) {
      const { i, o } = io(lt, d, 0.45);
      const t = String(c.text).toUpperCase() + ' • ';
      const r = 200;
      const circ = 2 * Math.PI * r;
      const reps = Math.max(1, Math.round(circ / (t.length * 24)));
      return `<div style="position:absolute;left:${X(c, 0.5)}px;top:${Y(c, 0.6)}px;transform:translate(-50%,-50%) scale(${lerp(0.6, 1, E.back(i))}) rotate(${lt * 35}deg);opacity:${Math.min(i * 1.5, o)}">
        <svg width="${r * 2 + 120}" height="${r * 2 + 120}" viewBox="${-r - 60} ${-r - 60} ${r * 2 + 120} ${r * 2 + 120}">
          <defs><path id="arc" d="M ${-r},0 a ${r},${r} 0 1,1 ${r * 2},0 a ${r},${r} 0 1,1 ${-r * 2},0"/></defs>
          <text class="mono" style="font-size:40px;letter-spacing:.14em;fill:var(--text)" textLength="${circ - 10}" lengthAdjust="spacing">
            <textPath href="#arc">${esc(t.repeat(reps))}</textPath></text>
          <circle r="16" fill="var(--accent)"/></svg></div>`;
    },
  };

  S['texto-de-vidro'] = {
    name: 'Texto de vidro', group: 'Elegante', layer: 'front',
    render(c, lt, d) {
      const { i, o } = io(lt, d, 0.45);
      const fs = fit(c.text, 96, 58, 1500, 0.55);
      return `<div style="position:absolute;left:540px;top:${Y(c, 0.62) + lerp(60, 0, E.out(i))}px;transform:translate(-50%,-50%);opacity:${Math.min(i, o)};width:860px">
        <div class="glass" style="padding:44px 52px">
          <div class="hero" style="font-size:${fs}px;line-height:1">${esc(c.text)}</div>
          ${c.sub ? `<div class="body" style="font-size:36px;margin-top:18px;color:rgba(244,247,251,.82)">${esc(c.sub)}</div>` : ''}
        </div></div>`;
    },
  };

  S['intertitulo'] = {
    name: 'Intertítulo', group: 'Elegante', layer: 'front',
    render(c, lt, d) {
      const pin = E.inOut(clamp(lt / 0.4));
      const pout = E.inOut(clamp((lt - (d - 0.35)) / 0.35));
      const top = (1 - pin) * 100, bot = pout * 100;
      const tx = E.out(clamp((lt - 0.25) / 0.4));
      const fs = fit(c.text, 140, 80, 1700, 0.55);
      return `<div style="position:absolute;inset:0;background:var(--bg);clip-path:inset(${top}% 0 ${bot}% 0)">
        <div style="position:absolute;left:90px;right:90px;top:50%;transform:translateY(calc(-50% + ${lerp(40, 0, tx)}px));opacity:${tx}">
          <div class="tag" style="display:inline-block;font-size:30px;margin-bottom:30px">${esc(String(c.sub || 'Parte 2').toUpperCase())}</div>
          <div class="hero" style="font-size:${fs}px;line-height:.98;white-space:normal">${esc(c.text)}</div>
          <div style="height:10px;background:var(--accent);margin-top:40px;width:${E.out(clamp((lt - 0.45) / 0.5)) * 240}px"></div>
        </div></div>`;
    },
  };

  // ───────── EXPLICAR ─────────
  S['seta-com-nota'] = {
    name: 'Seta com nota', group: 'Explicar', layer: 'front',
    render(c, lt, d) {
      const { o } = io(lt, d);
      const tx = X(c, 0.5), ty = Y(c, 0.42); // ponto alvo
      const nx = c.nx != null ? c.nx * 1080 : (tx < 540 ? tx + 300 : tx - 300);
      const ny = c.ny != null ? c.ny * H() : ty + 340;
      const p = E.inOut(clamp((lt - 0.25) / 0.55));
      const n = E.out(clamp(lt / 0.35));
      const mx = (nx + tx) / 2 + (ty - ny) * 0.35, my = (ny + ty) / 2 - (nx - tx) * 0.2;
      const ang = Math.atan2(ty - my, tx - mx);
      const hx = tx - Math.cos(ang) * 22, hy = ty - Math.sin(ang) * 22;
      const a1 = ang + 2.6, a2 = ang - 2.6;
      return `<svg style="position:absolute;left:0;top:0;opacity:${o}" width="1080" height="${H()}">
          <path d="M ${nx} ${ny - 60} Q ${mx} ${my} ${hx} ${hy}" fill="none" stroke="var(--accent)" stroke-width="9" stroke-linecap="round" pathLength="1" stroke-dasharray="1" stroke-dashoffset="${1 - p}"/>
          <path d="M ${hx + Math.cos(a1) * 46} ${hy + Math.sin(a1) * 46} L ${hx} ${hy} L ${hx + Math.cos(a2) * 46} ${hy + Math.sin(a2) * 46}" fill="none" stroke="var(--accent)" stroke-width="9" stroke-linecap="round" stroke-linejoin="round" opacity="${p > 0.95 ? 1 : 0}"/></svg>
        ${box(nx, ny, `<div class="hand" style="font-size:88px;color:var(--accent)">${esc(c.text)}</div>`, `rotate(-5deg) scale(${lerp(0.7, 1, n)})`).replace('white-space:nowrap', `white-space:nowrap;opacity:${Math.min(n, o)}`)}`;
    },
  };

  S['etiqueta'] = {
    name: 'Etiqueta', group: 'Explicar', layer: 'front',
    render(c, lt, d) {
      const { o } = io(lt, d);
      const tx = X(c, 0.5), ty = Y(c, 0.42);
      const lx = c.nx != null ? c.nx * 1080 : tx + 150, ly = c.ny != null ? c.ny * H() : ty + 150;
      const dot = E.back(clamp(lt / 0.25));
      const ln = E.out(clamp((lt - 0.15) / 0.3));
      const pill = E.back(clamp((lt - 0.35) / 0.3));
      const pulse = (lt * 1.2) % 1;
      return `<svg style="position:absolute;left:0;top:0;opacity:${o}" width="1080" height="${H()}">
          <circle cx="${tx}" cy="${ty}" r="${14 + pulse * 30}" fill="none" stroke="var(--text)" stroke-width="3" opacity="${1 - pulse}"/>
          <circle cx="${tx}" cy="${ty}" r="${13 * dot}" fill="var(--text)" stroke="var(--bg)" stroke-width="3"/>
          <line x1="${tx}" y1="${ty}" x2="${lerp(tx, lx, ln)}" y2="${lerp(ty, ly, ln)}" stroke="var(--text)" stroke-width="4"/></svg>
        <div style="position:absolute;left:${lx}px;top:${ly}px;transform:translate(-10%,-50%) scale(${pill});transform-origin:left center;opacity:${o}">
          <div class="pill">${esc(c.text)}</div></div>`;
    },
  };

  S['card'] = {
    name: 'Card', group: 'Explicar', layer: 'front',
    render(c, lt, d) {
      const { i, o } = io(lt, d, 0.4);
      const fs = fit(c.text, 72, 48, 1400, 0.55);
      return `<div style="position:absolute;left:540px;top:${Y(c, 0.64)}px;transform:translate(-50%,-50%) scale(${lerp(0.85, 1, E.back(i))}) rotate(${lerp(-3, 0, E.out(i))}deg);opacity:${Math.min(i * 1.4, o)};width:820px">
        <div class="card">
          ${c.tag ? `<div class="tag" style="display:inline-block;font-size:24px;margin-bottom:22px">${esc(String(c.tag).toUpperCase())}</div>` : ''}
          <div class="hero" style="font-size:${fs}px;line-height:1.02">${esc(c.text)}</div>
          ${c.sub ? `<div class="body" style="font-size:36px;margin-top:16px;color:var(--muted)">${esc(c.sub)}</div>` : ''}
        </div></div>`;
    },
  };

  S['titulo-no-topo'] = {
    name: 'Título no topo', group: 'Explicar', layer: 'front',
    render(c, lt, d) {
      const { i, o } = io(lt, d, 0.45);
      const fs = fit(c.text, 84, 52, 1700, 0.55);
      return `<div style="position:absolute;left:72px;right:72px;top:${Y(c, 0.075)}px;opacity:${Math.min(i * 1.5, o)};transform:translateY(${lerp(-40, 0, E.out(i))}px)">
        ${c.sub ? `<div class="mono" style="font-size:28px;color:${c.color ? '#007C8C' : 'var(--accent2)'};letter-spacing:.14em;margin-bottom:14px">${esc(String(c.sub).toUpperCase())}</div>` : ''}
        <div class="hero" style="font-size:${fs}px;line-height:1;color:${c.color || 'var(--text)'}${c.color ? ';text-shadow:none' : ''}">${esc(c.text)}</div>
        <div style="height:8px;background:var(--accent);margin-top:22px;width:${E.out(clamp((lt - 0.2) / 0.6)) * 100}%"></div></div>`;
    },
  };

  S['carimbo'] = {
    name: 'Carimbo', group: 'Explicar', layer: 'front',
    render(c, lt, d) {
      const { o } = io(lt, d);
      const p = clamp(lt / 0.18);
      const sc = lerp(2.4, 1, p * p);
      const shake = lt > 0.18 && lt < 0.4 ? Math.sin(lt * 120) * (0.4 - lt) * 25 : 0;
      const t = String(c.text).toUpperCase();
      const fs = fit(t, 130, 64, 760, 0.62);
      return `<div style="position:absolute;left:${X(c, 0.5) + shake}px;top:${Y(c, 0.6)}px;transform:translate(-50%,-50%) rotate(-11deg) scale(${sc});opacity:${Math.min(p * 2, o)};white-space:nowrap">
        <div class="stamp" style="font-size:${fs}px">${esc(t)}</div></div>`;
    },
  };

  // ───────── DA MARCA ─────────
  S['terminal'] = {
    name: 'Terminal', group: 'Da marca', layer: 'front',
    render(c, lt, d) {
      const { i, o } = io(lt, d, 0.3);
      const t = String(c.text);
      const cps = Math.max(18, t.length / Math.max(0.6, d * 0.55));
      const n = Math.floor(clamp((lt - 0.25) * cps, 0, t.length));
      const cur = Math.floor(lt * 2.2) % 2 === 0 || n < t.length;
      return `<div style="position:absolute;left:540px;top:${Y(c, 0.64)}px;transform:translate(-50%,-50%) scale(${lerp(0.9, 1, E.out(i))});opacity:${Math.min(i, o)};width:900px">
        <div class="term"><div class="term-bar"><i></i><i></i><i></i><span class="mono">${esc(c.sub || 'claude')}</span></div>
          <div class="mono term-body"><span style="color:var(--accent2)">$</span> ${esc(t.slice(0, n))}<span class="cursor" style="opacity:${cur ? 1 : 0}"></span></div></div></div>`;
    },
  };

  S['marca-texto'] = {
    name: 'Marca-texto', group: 'Da marca', layer: 'front',
    render(c, lt, d) {
      const { i, o } = io(lt, d, 0.3);
      const t = String(c.text);
      const hl = c.highlight ? String(c.highlight) : null;
      const p = E.inOut(clamp((lt - 0.2) / 0.45));
      const fs = fit(t, 104, 64, 1800, 0.55);
      const mark = (s) => `<span class="hl" style="background-size:${p * 100}% 100%;color:${p > 0.5 ? 'var(--on-accent)' : 'var(--text)'}">${esc(s)}</span>`;
      let html;
      if (hl && t.toLowerCase().includes(hl.toLowerCase())) {
        const k = t.toLowerCase().indexOf(hl.toLowerCase());
        html = esc(t.slice(0, k)) + mark(t.slice(k, k + hl.length)) + esc(t.slice(k + hl.length));
      } else html = mark(t);
      return `<div style="position:absolute;left:80px;right:80px;top:${Y(c, 0.62)}px;transform:translateY(-50%);text-align:center;opacity:${Math.min(i * 1.5, o)}">
        <div class="hero" style="font-size:${fs}px;line-height:1.18">${html}</div></div>`;
    },
  };

  S['contador'] = {
    name: 'Contador', group: 'Da marca', layer: 'front',
    render(c, lt, d) {
      const { i, o } = io(lt, d, 0.25);
      const raw = String(c.value ?? c.text);
      const m = raw.match(/[\d.,]+/);
      let txt = raw;
      if (m) {
        const target = parseFloat(m[0].replace(/\./g, '').replace(',', '.'));
        const p = E.out(clamp(lt / Math.min(1.4, d * 0.7)));
        txt = raw.replace(m[0], Math.round(target * p).toLocaleString('pt-BR'));
      }
      const fs = fit(txt, 260, 120, 960, 0.6);
      return `<div style="position:absolute;left:540px;top:${Y(c, 0.6)}px;transform:translate(-50%,-50%);opacity:${Math.min(i, o)};text-align:center;white-space:nowrap">
        <div class="hero" style="font-size:${fs}px;color:var(--accent);font-variant-numeric:tabular-nums">${esc(txt)}</div>
        ${c.sub ? `<div class="mono" style="font-size:34px;letter-spacing:.12em;margin-top:6px">${esc(String(c.sub).toUpperCase())}</div>` : ''}</div>`;
    },
  };

  S['tag'] = {
    name: 'Tag', group: 'Da marca', layer: 'front',
    render(c, lt, d) {
      const { i, o } = io(lt, d, 0.35);
      const t = String(c.text).toUpperCase();
      const n = Math.floor(clamp((lt - 0.15) * 40, 0, t.length));
      return `<div style="position:absolute;left:${lerp(-200, 72, E.out(i))}px;top:${Y(c, 0.15)}px;opacity:${o};display:flex;gap:12px;align-items:center">
        ${c.sub ? `<div class="tag tag-dark" style="font-size:30px">${esc(String(c.sub).toUpperCase())}</div>` : ''}
        <div class="tag" style="font-size:30px">${esc(t.slice(0, n))}${n < t.length ? '▌' : ''}</div></div>`;
    },
  };

  S['legenda'] = {
    name: 'Legenda palavra por palavra', group: 'Da marca', layer: 'front',
    render(c, lt, d, t) {
      const words = c.words && c.words.length ? c.words : String(c.text).split(/\s+/).map((w, k, a) => ({ w, s: c.start + (k * d) / a.length, e: c.start + ((k + 1) * d) / a.length }));
      // agrupa em blocos de até 3 palavras / 16 letras
      const chunks = []; let cur = [];
      for (const w of words) {
        const len = cur.reduce((s, x) => s + x.w.length + 1, 0);
        if (cur.length && (cur.length >= 3 || len + w.w.length > 16)) { chunks.push(cur); cur = []; }
        cur.push(w);
      }
      if (cur.length) chunks.push(cur);
      let ch = chunks.find((k) => t >= k[0].s - 0.05 && t <= k[k.length - 1].e + 0.15);
      if (!ch) ch = [...chunks].reverse().find((k) => t >= k[0].s) || chunks[0];
      const pop = E.back(clamp((t - ch[0].s + 0.05) / 0.18));
      const html = ch.map((w) => {
        const on = t >= w.s - 0.03;
        const act = t >= w.s - 0.03 && t <= w.e + 0.05;
        return `<span style="display:inline-block;margin:0 .14em;color:${act ? 'var(--on-accent)' : 'var(--text)'};background:${act ? 'var(--accent)' : 'transparent'};padding:0 .12em;border-radius:12px;opacity:${on ? 1 : 0.35}">${esc(w.w.replace(/[.,!?;:]+$/, ''))}</span>`;
      }).join('');
      return `<div style="position:absolute;left:40px;right:40px;top:${Y(c, 0.72)}px;transform:translateY(-50%) scale(${lerp(0.85, 1, pop)});text-align:center">
        <div class="hero cap" style="font-size:84px;line-height:1.15;text-transform:uppercase">${html}</div></div>`;
    },
  };

  window.STYLES = S;
  window.STYLE_ORDER = ['palavra-gigante', 'texto-atras', 'texto-vazado', 'numero-atras', 'manchete',
    'manuscrita', 'citacao', 'texto-em-arco', 'texto-de-vidro', 'intertitulo',
    'seta-com-nota', 'etiqueta', 'card', 'titulo-no-topo', 'carimbo',
    'terminal', 'marca-texto', 'contador', 'tag', 'legenda'];

  // Desenha todos os cues ativos no tempo t (segundos do vídeo). Retorna quais camadas têm conteúdo.
  window.renderAt = function (t) {
    const plan = window.PLAN;
    const front = [], back = [];
    for (const c of plan.cues) {
      if (t < c.start || t > c.end) continue;
      const st = S[c.style];
      if (!st) continue;
      const html = st.render(c, t - c.start, c.end - c.start, t);
      (st.layer === 'back' ? back : front).push(html);
    }
    document.getElementById('front').innerHTML = front.join('');
    document.getElementById('back').innerHTML = back.join('');
    return { front: front.length > 0, back: back.length > 0 };
  };
})();
~~~~
