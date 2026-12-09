const fs = require('node:fs');
const vm = require('node:vm');
const html = fs.readFileSync('outputs/index.html', 'utf8');
const script = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)][0][1];
const wireAt = script.indexOf('wire=function(t){');
const processAt = script.indexOf('\nfunction processImage(){', wireAt);
if (wireAt < 0 || processAt < 0) throw new Error('Active tool-handler block not found');
const wireSource = script.slice(wireAt, processAt);
const moneySource = script.match(/function money\(n\)\{[\s\S]*?(?=\nfunction openTool)/)?.[0];
if (!moneySource) throw new Error('Actual currency formatter not found');

function runTool(toolId, values, select = {}) {
  const fields = Object.fromEntries(Object.entries(values).map(([k, v]) => [k, { value: String(v) }]));
  if (Array.isArray(values.file)) fields.file = { files: values.file };
  const calc = { onclick: null }, reset = { onclick: null };
  const result = {
    innerHTML: '', textContent: '', classes: new Set(),
    classList: { add(x) { result.classes.add(x); }, remove(x) { result.classes.delete(x); } }
  };
  const document = {
    getElementById: id => fields[id] || null,
    querySelector: selector => ({
      '#calc': calc, '#reset': reset, '#result': result,
      '#inclusive': { value: select.inclusive || 'no' },
      '#supply': { value: select.supply || 'intra' },
      '#msg': fields.msg || { value: '' },
      '#copy': null, '#share': null, '#print': null
    }[selector] || fields[selector.replace(/^#/, '')] || null)
  };
  const context = {
    document, money: undefined, openTool() {}, processImage() {},
    navigator: {}, location: {}, window: {}, URL: {}, setTimeout() {}
  };
  vm.createContext(context);
  vm.runInContext(`${moneySource};${wireSource};this.wire=wire;`, context);
  context.wire(['', '', '', '', toolId]);
  calc.onclick();
  return { result, output: result.innerHTML || result.textContent };
}
function expectContains(name, result, parts) {
  for (const part of parts) if (!result.output.includes(part)) throw new Error(`${name} missing “${part}”; got: ${result.output}`);
  console.log(`PASS ${name}`);
}
function expectError(name, result) {
  if (!result.result.classes.has('error-result')) throw new Error(`${name} did not report a validation error`);
  console.log(`PASS ${name}`);
}

expectContains('GST add tax with state split', runTool('gst', { amount: 10000, rate: 18 }, { supply: 'intra' }), ['₹10,000.00', 'CGST: ₹900.00', 'SGST: ₹900.00', '₹11,800.00']);
expectContains('GST inclusive price with interstate tax', runTool('gst', { amount: 11800, rate: 18 }, { inclusive: 'yes', supply: 'inter' }), ['₹10,000.00', 'IGST: ₹1,800.00', '₹11,800.00']);
expectContains('GST zero rate', runTool('gst', { amount: 100, rate: 0 }), ['₹0.00', '₹100.00']);
expectError('GST rejects blank amount', runTool('gst', { amount: '', rate: 18 }));
expectContains('Profit margin and markup', runTool('profit', { cost: 500, sell: 800 }), ['₹300.00', '37.50%', '60.00%']);
expectContains('Loss remains a valid result', runTool('profit', { cost: 800, sell: 500 }), ['-₹300.00', '-60.00%', '-37.50%']);
expectContains('Discount amount and final price', runTool('discount', { price: 2000, discount: 15 }), ['₹300.00', '₹1,700.00']);
expectError('Discount above 100% rejected', runTool('discount', { price: 2000, discount: 101 }));
expectContains('EMI at positive interest', runTool('emi', { loan: 500000, interest: 10, years: 5 }), ['₹10,623.52']);
expectContains('EMI at zero interest', runTool('emi', { loan: 500000, interest: 0, years: 5 }), ['₹8,333.33', '₹0.00']);
expectError('Sub-year EMI tenure cannot round to zero months', runTool('emi', { loan: 500000, interest: 10, years: .5 }));
expectContains('Markup price and realized margin', runTool('price', { cost: 500, markup: 30 }), ['₹650.00', '₹150.00', '23.08%']);
expectContains('Attendance percentage', runTool('attendance', { workdays: 26, present: 24 }), ['92.31%']);
expectError('Attendance rejects more present days than workdays', runTool('attendance', { workdays: 24, present: 25 }));
expectError('Attendance rejects fractional days', runTool('attendance', { workdays: 25.5, present: 24 }));
expectContains('Salary take-home estimate', runTool('salary', { gross: 50000, deduct: 2500 }), ['₹47,500.00', '₹5,70,000.00']);
expectError('Salary rejects deductions over gross', runTool('salary', { gross: 1000, deduct: 1001 }));
expectContains('Document preview escapes user HTML', runTool('document', { business: '<img src=x>', customer: 'Client', item: 'Service', qty: 1, unit: 1000, tax: 18 }), ['&lt;img src=x&gt;', '₹1,180.00']);
expectContains('Product description template', runTool('description', { pname: 'Cotton tote', feature: 'reusable cotton', audience: 'daily shoppers', tone: 'friendly' }), ['Cotton tote', 'reusable cotton', 'daily shoppers']);
expectContains('WhatsApp reminder message creation', runTool('reminder', { customer: 'Asha', due: 2500, business: 'Poly Store', phone: '919876543210', msg: '' }), ['Message ready']);
expectContains('PDF file type check', runTool('pdf', { file: [{ type: 'application/pdf' }] }), ['1 valid PDF file', 'not available']);
expectError('PDF rejects non-PDF files', runTool('pdf', { file: [{ type: 'image/png' }] }));
console.log('All active calculator and document logic checks passed.');
