const fs = require('node:fs');
const path = 'outputs/index.html';
let html = fs.readFileSync(path, 'utf8');
const replacement = `const icons={
 'GST Calculator':'<rect x="4" y="2" width="16" height="20" rx="2"/><path d="M8 6h8M8 10h.01M12 10h.01M16 10h.01M8 14h.01M12 14h.01M16 14h.01M8 18h.01M12 18h.01M16 18h.01"/>',
 'Profit Margin Calculator':'<path d="M3 3v18h18"/><path d="m7 14 4-4 4 4 6-7"/><path d="M16 7h5v5"/>',
 'Discount Calculator':'<path d="M20.6 13.4 13.4 20.6a2 2 0 0 1-2.8 0l-7.2-7.2a2 2 0 0 1 0-2.8L10.6 3.4H18a2 2 0 0 1 2 2z"/><circle cx="15.5" cy="8" r="1"/><path d="m9 15 6-6"/>',
 'Business Loan EMI Calculator':'<path d="M3 10h18M5 10v8m5-8v8m4-8v8m5-8v8M2 21h20"/><path d="m12 3-10 5h20z"/>',
 'Wholesale & Retail Price Calculator':'<path d="m20.6 13.4-7.2 7.2a2 2 0 0 1-2.8 0l-7.2-7.2a2 2 0 0 1 0-2.8l7.2-7.2h7.4a2 2 0 0 1 2 2z"/><circle cx="15.5" cy="8" r="1"/><path d="M3.5 12.5h8"/>',
 'GST Invoice Generator':'<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6M8 13h8M8 17h8"/>',
 'Quotation Generator':'<rect x="5" y="4" width="14" height="18" rx="2"/><path d="M9 4.5V3h6v1.5M8.5 12l2 2 5-5M8.5 18H16"/>',
 'Purchase Order Generator':'<path d="M3 3h2l2.5 12h11L21 7H6"/><circle cx="9" cy="20" r="1"/><circle cx="18" cy="20" r="1"/><path d="M9 11h7"/>',
 'Payment Receipt Generator':'<path d="M6 3h12v18l-3-2-3 2-3-2-3 2z"/><path d="M9 8h6M9 12h6M9 16h3"/>',
 'Delivery Challan Generator':'<path d="M2 6h12v12H2zM14 10h4l4 4v4h-8z"/><circle cx="6" cy="19" r="2"/><circle cx="18" cy="19" r="2"/><path d="M16 10v4h6"/>',
 'Product Catalogue Creator':'<path d="M4 5.5A2.5 2.5 0 0 1 6.5 3H20v18H6.5A2.5 2.5 0 0 1 4 18.5z"/><path d="M4 6h13M8 10h8M8 14h8M4 18.5A2.5 2.5 0 0 1 6.5 16H20"/>',
 'Price List Generator':'<path d="M9 6h12M9 12h12M9 18h12"/><path d="M3.5 6h.01M3.5 12h.01M3.5 18h.01"/>',
 'QR Code Generator':'<path d="M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3z"/><path d="M6 6h1v1H6zM17 6h1v1h-1zM6 17h1v1H6zM14 14h3v3h-3zM20 14v2M17 20h4M20 19v2"/>',
 'Barcode Generator':'<path d="M3 5v14M6 5v14M9 5v14M12 5v14M15 5v14M18 5v14M21 5v14"/>',
 'WhatsApp Payment Reminder':'<path d="M21 11.5a8.4 8.4 0 0 1-12.4 7.4L3 20l1.2-5.4A8.5 8.5 0 1 1 21 11.5Z"/><path d="M8.5 8.5c.7 2.5 2.5 4.3 5 5l1.2-1.2 2 1c-.2 1.5-1.2 2.2-2.7 2-3.8-.6-6.7-3.5-7.3-7.3-.2-1.5.5-2.5 2-2.7l1 2z"/>',
 'Product Description Generator':'<path d="M12 20h9"/><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L8 18l-4 1 1-4z"/><path d="M4 4h6M4 8h4"/>',
 'Salary Calculator':'<rect x="2.5" y="5" width="19" height="14" rx="2"/><path d="M2.5 10h19M7 15h3"/><circle cx="16.5" cy="14.5" r="2"/>',
 'Attendance Calculator':'<rect x="3" y="4.5" width="18" height="17" rx="2"/><path d="M7 2.5v4M17 2.5v4M3 9h18"/><path d="m8 15 2 2 5-4"/>',
 'PDF Tools':'<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6M8 13h2a1.5 1.5 0 0 1 0 3H8v3M14 19v-6h1a3 3 0 0 1 0 6z"/>',
 'Image Tools':'<rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><path d="m21 15-5-5L5 21"/>'
};
function iconSvg(name){return \`<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">\${icons[name]||'<circle cx="12" cy="12" r="8"/>'}</svg>\`}`;
html = html.replace(/const icons=\{[\s\S]*?\nfunction iconSvg\(name\)\{[\s\S]*?\nconst card=/, replacement + '\nconst card=');
html = html.replace('data-tool="${t[0]}"><div class="tooltop"><span class="toolico">', 'data-tool="${t[0]}" data-category="${t[1]}"><div class="tooltop"><span class="toolico">');
const categoryStyles = `.toolcard[data-category="Invoice & Document Generators"] .toolico{color:#7046bf;background:linear-gradient(145deg,#f5f0ff,#ece5ff);border-color:#e6dbff}.toolcard[data-category="Product & Inventory Tools"] .toolico{color:#087f72;background:linear-gradient(145deg,#eaf9f5,#dbf3eb);border-color:#d2eee4}.toolcard[data-category="Communication Tools"] .toolico{color:#b96808;background:linear-gradient(145deg,#fff7e8,#ffeed0);border-color:#f7e4bd}.toolcard[data-category="HR Tools"] .toolico{color:#c4426d;background:linear-gradient(145deg,#fff0f5,#fce2eb);border-color:#f7d8e4}.toolcard[data-category="PDF & Image Utilities"] .toolico{color:#0c8396;background:linear-gradient(145deg,#eaf9fc,#d9f1f6);border-color:#d3edf2}.dark .toolcard[data-category] .toolico{background:linear-gradient(145deg,#243b61,#282b57);border-color:#394c70;color:#b5c8ff}`;
html = html.replace('/* PolyCod visual refresh */', `/* PolyCod visual refresh */\n${categoryStyles}`);
fs.writeFileSync(path, html, 'utf8');
