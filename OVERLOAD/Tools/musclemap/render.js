#!/usr/bin/env node
// Renders preview.html with geometry.json to a PNG (2x device scale factor).
// Usage: node render.js [out.png] [scale]
const fs = require('fs'), path = require('path');
const { chromium } = require('playwright');
(async () => {
  const out = process.argv[2] || path.resolve(__dirname, '../../docs/assets/muscle-map-preview.png');
  const scale = Number(process.argv[3] || 1.6);
  const geo = JSON.parse(fs.readFileSync(path.join(__dirname, 'geometry.json'), 'utf8'));
  const browser = await chromium.launch();
  const page = await browser.newPage({ deviceScaleFactor: 2, viewport: { width: 1200, height: 900 } });
  await page.addInitScript(([g, s]) => { window.GEOMETRY = g; window.SCALE = s; }, [geo, scale]);
  await page.goto('file://' + path.join(__dirname, 'preview.html'));
  await page.waitForSelector('body[data-ready="1"]');
  fs.mkdirSync(path.dirname(out), { recursive: true });
  await page.locator('#stage').screenshot({ path: out });
  await browser.close();
  console.log('wrote', out);
})();
