const fs = require('node:fs');
const vm = require('node:vm');
const html = fs.readFileSync('outputs/index.html', 'utf8');
const script = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)][0][1];
const toolsSource = script.match(/const tools=(\[[\s\S]*?\n\]);/)?.[1];
if (!toolsSource) throw new Error('Tool catalog was not found');
const tools = vm.runInNewContext(toolsSource);
if (tools.length !== 20) throw new Error(`Expected 20 tools, found ${tools.length}`);
const expected = {
  'Business Calculators': 5,
  'Invoice & Document Generators': 5,
  'Product & Inventory Tools': 4,
  'Communication Tools': 2,
  'HR Tools': 2,
  'PDF & Image Utilities': 2
};
for (const [category, count] of Object.entries(expected)) {
  const actual = tools.filter(t => t[1] === category).length;
  if (actual !== count) throw new Error(`${category}: expected ${count}, got ${actual}`);
  console.log(`PASS catalog ${category}: ${actual}`);
}
const iconNames = [...script.matchAll(/^ '([^']+)':'<[^\n]+',?$/gm)].map(m => m[1]);
for (const [name] of tools) {
  if (!iconNames.includes(name)) throw new Error(`Missing dedicated SVG icon for ${name}`);
}
console.log(`PASS every catalog tool has a dedicated SVG icon (${iconNames.length})`);
const staticHtml = html.split('<script>')[0];
const ids = [...staticHtml.matchAll(/\bid="([^"]+)"/g)].map(m => m[1]);
const repeated = ids.filter((id, i) => ids.indexOf(id) !== i);
if (repeated.length) throw new Error(`Duplicate static IDs: ${[...new Set(repeated)].join(', ')}`);
console.log(`PASS no duplicate IDs in static page markup (${ids.length} IDs)`);
const targets = new Set([...staticHtml.matchAll(/\bid="([^"]+)"/g)].map(m => m[1]));
for (const [, href] of staticHtml.matchAll(/href="#([^"]+)"/g)) {
  if (!targets.has(href)) throw new Error(`Broken in-page link #${href}`);
}
console.log('PASS all in-page navigation targets exist');
if (!html.includes('src="polycod-logo.png"')) throw new Error('Logo reference is missing');
if (!fs.existsSync('outputs/polycod-logo.png')) throw new Error('Local logo asset is missing');
console.log('PASS local logo file is present and referenced');
for (const feature of ['<meta name="description"', '<title>', 'id="theme"', 'id="language"', '@media(max-width:650px)']) {
  if (!html.includes(feature)) throw new Error(`Missing page feature: ${feature}`);
}
console.log('PASS metadata, theme/language controls, and mobile breakpoint exist');
