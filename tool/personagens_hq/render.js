const { chromium } = require('playwright');
const fs = require('fs');
(async () => {
  const b = await chromium.launch();
  const files = fs.readdirSync('svgs').filter(f => f.endsWith('.svg'));
  for (const f of files) {
    const svg = fs.readFileSync('svgs/' + f, 'utf8');
    const m = svg.match(/width="(\d+)" height="(\d+)"/);
    const w = +m[1], h = +m[2];
    const p = await b.newPage({ viewport: { width: w, height: h }, deviceScaleFactor: 1.5 });
    await p.setContent(`<html><body style="margin:0;background:transparent">${svg}</body></html>`);
    await p.screenshot({ path: 'png/' + f.replace('.svg', '.png'), omitBackground: true });
    await p.close();
  }
  await b.close();
})();
