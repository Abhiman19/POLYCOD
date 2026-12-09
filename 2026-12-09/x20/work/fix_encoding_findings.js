const fs = require('node:fs');
const path = 'outputs/index.html';
let html = fs.readFileSync(path, 'utf8');
html = html.replace(/\u00e2\u20ac\u201d/g, '-');
html = html.replace(/(<span class="theme-icon"[^>]*>).*?(<\/span>)/, '$1&#9680;$2');
html = html.replace(/function syncThemeButton\(\)\{[^\n]*\}/, "function syncThemeButton(){let dark=document.body.classList.contains('dark');document.querySelector('.theme-icon').textContent=String.fromCharCode(dark?9728:9680);document.querySelector('.theme-label').textContent=dark?'Light':'Theme';document.querySelector('#theme').setAttribute('aria-label',dark?'Switch to light theme':'Switch to dark theme')}");
html = html.replace(/<span class="cardaction">Open tool <b aria-hidden="true">.*?<\/b>/, '<span class="cardaction">Open tool <b aria-hidden="true">&#8599;</b>');
fs.writeFileSync(path, html, 'utf8');
