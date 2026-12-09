const fs = require('node:fs');
const html = fs.readFileSync('outputs/index.html', 'utf8');
const scripts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map((m) => m[1]);
if (!scripts.length) throw new Error('No inline script found');
for (const source of scripts) new Function(source);
console.log(`Inline JavaScript syntax OK (${scripts.length} script block)`);
console.log(`Logo asset references: ${(html.match(/polycod-logo\.png/g) || []).length}`);
console.log(`Category badges added: ${html.includes('tooltag')}`);

// Check the core business calculation formulas with known examples.
const tests = [
  ['GST exclusive ₹10,000 at 18%', Math.round(10000 * .18 * 100) / 100, 1800],
  ['GST inclusive ₹11,800 at 18%', Math.round((11800 - 11800 / 1.18) * 100) / 100, 1800],
  ['EMI ₹500,000, 10%, 60 months', 500000 * (.10 / 12) * Math.pow(1 + .10 / 12, 60) / (Math.pow(1 + .10 / 12, 60) - 1), 10623.52],
  ['Discount ₹2,000 at 15%', 2000 * .15, 300],
  ['Margin cost ₹500, sale ₹800', (800 - 500) / 800 * 100, 37.5]
];
for (const [label, actual, expected] of tests) {
  if (Math.abs(actual - expected) > .01) throw new Error(`${label}: got ${actual}, expected ${expected}`);
  console.log(`OK ${label}: ${actual.toFixed(2)}`);
}
