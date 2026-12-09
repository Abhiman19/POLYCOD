const h = require('node:fs').readFileSync('outputs/index.html', 'utf8');
for (const key of ['id="theme"', 'function syncThemeButton', 'const card=(t)=>']) {
  const i = h.indexOf(key);
  console.log(key, JSON.stringify(h.slice(i, i + 300)));
}
for (const match of h.matchAll(/â.{1,4}/g)) console.log('Possible mojibake', JSON.stringify(h.slice(Math.max(0, match.index - 55), match.index + 75)));
