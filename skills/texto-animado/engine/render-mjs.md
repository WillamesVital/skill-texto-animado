# render.mjs

Render das camadas de texto com Playwright (galeria, vídeo, quadro de conferência).

Copie o bloco abaixo, sem alterar nada, para `~/.texto-animado/render.mjs`.

~~~~javascript
// Render das camadas de texto (PNG com transparência) via Playwright.
//   node render.mjs gallery WORK            -> WORK/gallery.png (20 estilos sobre um quadro do vídeo)
//   node render.mjs video   WORK [--fast]   -> WORK/front.mov e WORK/back.mov (qtrle com alfa)
//   node render.mjs still   WORK t.png SEG  -> quadro do plano no segundo SEG (conferência rápida)
import { chromium } from 'playwright';
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const [mode, work, ...rest] = process.argv.slice(2);
if (!mode || !work) { console.error('uso: node render.mjs gallery|video|still WORK'); process.exit(1); }
const info = JSON.parse(fs.readFileSync(path.join(work, 'info.json'), 'utf8'));
const themeFile = path.join(HERE, 'theme.json');
const theme = fs.existsSync(themeFile) ? JSON.parse(fs.readFileSync(themeFile, 'utf8')) : {};
const stageH = Math.round(1080 * info.height / info.width);

// exemplos usados na galeria
const SAMPLE = {
  'palavra-gigante': { text: 'Gigante' },
  'texto-atras': { text: 'Atrás' },
  'texto-vazado': { text: 'Vazado' },
  'numero-atras': { text: '20' },
  'manchete': { text: 'Manchete', sub: 'Urgente' },
  'manuscrita': { text: 'do seu jeito' },
  'citacao': { text: 'Crie do seu jeito.', sub: 'você' },
  'texto-em-arco': { text: 'Texto em arco' },
  'texto-de-vidro': { text: 'Texto de vidro', sub: 'leve e moderno' },
  'intertitulo': { text: 'O que ninguém te conta', sub: 'Parte 2' },
  'seta-com-nota': { text: 'olha isso', x: 0.5, y: 0.36 },
  'etiqueta': { text: 'óculos', x: 0.52, y: 0.33 },
  'card': { text: 'Dica rápida', sub: 'um card com sombra dura', tag: 'Dica' },
  'titulo-no-topo': { text: 'Título no topo', sub: 'Série #01' },
  'carimbo': { text: 'Aprovado' },
  'terminal': { text: 'claude "anima esse texto"' },
  'marca-texto': { text: 'Destaca o que importa', highlight: 'importa' },
  'contador': { text: '1.000', sub: 'seguidores' },
  'tag': { text: 'Testei pra você', sub: '#01' },
  'legenda': { text: 'Legenda palavra por palavra' },
};

async function open(dsf) {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1080, height: stageH }, deviceScaleFactor: dsf });
  await page.goto('file://' + path.join(HERE, 'stage.html'));
  await page.evaluate(async () => { await document.fonts.ready; });
  await page.evaluate(async () => { for (const f of ['800 40px "Bricolage Grotesque"','400 40px "DM Sans"','500 40px "DM Mono"','700 40px Caveat','italic 40px "Instrument Serif"','40px "Instrument Serif"']) await document.fonts.load(f, 'Aá'); });
  return { browser, page };
}

async function gallery() {
  const { browser, page } = await open(0.5);
  const order = await page.evaluate(() => window.STYLE_ORDER);
  const names = await page.evaluate(() => Object.fromEntries(Object.entries(window.STYLES).map(([k, v]) => [k, v.name])));
  const toURL = (f) => 'data:image/png;base64,' + fs.readFileSync(f).toString('base64');
  const frame = path.join(work, 'frame.png'), cut = path.join(work, 'frame-cutout.png');
  await page.evaluate(([bg, cut]) => {
    const b = document.getElementById('bgimg'); b.src = bg; b.style.display = 'block';
    if (cut) { const c = document.getElementById('cutimg'); c.src = cut; c.style.display = 'block'; }
  }, [toURL(frame), fs.existsSync(cut) ? toURL(cut) : null]);
  await page.waitForTimeout(300);
  const tiles = path.join(work, 'gallery-tiles'); fs.mkdirSync(tiles, { recursive: true });
  for (let k = 0; k < order.length; k++) {
    const id = order[k];
    const d = 3, lt = id === 'legenda' ? 1.1 : id === 'intertitulo' ? 1.2 : 1.6;
    const cue = { style: id, start: 0, end: d, ...SAMPLE[id] };
    await page.evaluate(([cue, h, theme, lt, label]) => {
      window.setup({ cues: [cue] }, h, theme); window.renderAt(lt);
      document.getElementById('lbl').innerHTML = `<div class="label"><span class="mono" style="font-size:44px;color:var(--accent)">${label[0]}</span><span class="hero" style="font-size:54px;text-shadow:none">${label[1]}</span></div>`;
    }, [cue, stageH, theme, lt, [String(k + 1).padStart(2, '0'), names[id]]]);
    await page.locator('#stage').screenshot({ path: path.join(tiles, `${String(k + 1).padStart(2, '0')}.png`) });
  }
  await browser.close();
  const out = path.join(work, 'gallery.png');
  await run('ffmpeg', ['-nostdin', '-v', 'error', '-y', '-framerate', '1', '-i', path.join(tiles, '%02d.png'),
    '-vf', 'scale=360:-2,pad=iw+8:ih+8:4:4:color=0x0B0F1A,tile=5x4', '-frames:v', '1', out]);
  console.log('galeria:', out);
}

function run(cmd, args) {
  return new Promise((res, rej) => { const p = spawn(cmd, args, { stdio: 'inherit' }); p.on('close', (c) => (c ? rej(new Error(cmd + ' ' + c)) : res())); });
}

function encoder(file, fps) {
  const p = spawn('ffmpeg', ['-nostdin', '-v', 'error', '-y', '-f', 'image2pipe', '-framerate', String(fps), '-c:v', 'png', '-i', '-',
    '-vf', `scale=${info.width}:${info.height}`, '-c:v', 'qtrle', file], { stdio: ['pipe', 'inherit', 'inherit'] });
  const done = new Promise((res, rej) => p.on('close', (c) => (c ? rej(new Error('ffmpeg ' + c)) : res())));
  return { write: (buf) => new Promise((r) => (p.stdin.write(buf) ? r() : p.stdin.once('drain', r))), end: () => { p.stdin.end(); return done; } };
}

async function video(fast) {
  const plan = JSON.parse(fs.readFileSync(path.join(work, 'plan.json'), 'utf8'));
  const dsf = fast ? 1 : Math.max(1, info.width / 1080);
  const { browser, page } = await open(dsf);
  await page.evaluate(([plan, h, theme]) => window.setup(plan, h, theme), [plan, stageH, theme]);
  const layers = await page.evaluate(() => {
    const s = new Set(window.PLAN.cues.map((c) => (window.STYLES[c.style] || {}).layer)); return [...s];
  });
  const fps = info.fps, N = Math.ceil(info.duration * fps);
  const stage = page.locator('#stage');
  const blank = await stage.screenshot({ omitBackground: true });
  const enc = {};
  for (const L of ['front', 'back']) if (layers.includes(L)) enc[L] = encoder(path.join(work, L + '.mov'), fps);
  const t0 = Date.now();
  for (let f = 0; f < N; f++) {
    const t = f / fps;
    const has = await page.evaluate((t) => window.renderAt(t), t);
    for (const L of Object.keys(enc)) {
      let buf = blank;
      if (has[L]) {
        await page.evaluate((L) => { document.getElementById('front').style.visibility = L === 'front' ? 'visible' : 'hidden'; document.getElementById('back').style.visibility = L === 'back' ? 'visible' : 'hidden'; }, L);
        buf = await stage.screenshot({ omitBackground: true });
      }
      await enc[L].write(buf);
    }
    if (f % 90 === 0) console.log(`quadro ${f}/${N} (${((Date.now() - t0) / 1000).toFixed(0)} s)`);
  }
  for (const L of Object.keys(enc)) await enc[L].end();
  await browser.close();
  console.log('camadas prontas:', Object.keys(enc).join(', '));
}

async function still(out, t) {
  const plan = JSON.parse(fs.readFileSync(path.join(work, 'plan.json'), 'utf8'));
  const { browser, page } = await open(0.5);
  const toURL = (f) => 'data:image/png;base64,' + fs.readFileSync(f).toString('base64');
  const cut = path.join(work, 'frame-cutout.png');
  await page.evaluate(([plan, h, theme, bg, cut]) => {
    window.setup(plan, h, theme);
    const b = document.getElementById('bgimg'); b.src = bg; b.style.display = 'block';
    if (cut) { const c = document.getElementById('cutimg'); c.src = cut; c.style.display = 'block'; }
  }, [plan, stageH, theme, toURL(path.join(work, 'frame.png')), fs.existsSync(cut) ? toURL(cut) : null]);
  await page.waitForTimeout(200);
  await page.evaluate((t) => window.renderAt(t), t);
  await page.locator('#stage').screenshot({ path: out });
  await browser.close();
}

if (mode === 'gallery') await gallery();
else if (mode === 'video') await video(rest.includes('--fast'));
else if (mode === 'still') await still(rest[0], parseFloat(rest[1]));
~~~~
