$ErrorActionPreference = 'Stop'
$path = (Resolve-Path 'outputs/index.html').Path
$html = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)

$oldBrand = '<a class="brand" href="#home"><span class="brandmark">P</span>PolyCod</a>'
$newBrand = '<a class="brand" href="#home" aria-label="PolyCod home"><span class="brandlogo-wrap"><img class="brandlogo" src="polycod-logo.png" alt="PolyCod"></span></a>'
$html = $html.Replace($oldBrand, $newBrand)

$visual = @'
.brandlogo-wrap{display:inline-flex;align-items:center;justify-content:center;background:#fff;border-radius:12px;padding:5px 9px;box-shadow:0 3px 12px #14264b0b}.brandlogo{display:block;width:146px;height:auto;max-height:43px;object-fit:contain}.footer .brandlogo-wrap{padding:7px 10px;border-radius:10px}.footer .brandlogo{width:142px;max-height:42px}
'@
$html = $html.Replace('/* PolyCod visual refresh */', "/* PolyCod visual refresh */`n$visual")

$oldCard = 'const iconFor=tools; const card=(t)=>`<article class="toolcard" tabindex="0" data-tool="${t[0]}"><div class="tooltop"><span class="toolico">${t[2]}</span><span class="arrow">↗</span></div><h3>${t[0]}</h3><p>${t[3]}</p></article>`;'
$newCard = 'const iconFor=tools; const card=(t)=>`<article class="toolcard" tabindex="0" role="button" aria-label="Open ${t[0]}: ${t[3]}" data-tool="${t[0]}"><div class="tooltop"><span class="toolico">${t[2]}</span><span class="tooltag">${t[1]}</span></div><h3>${t[0]}</h3><p>${t[3]}</p><span class="cardaction">Open tool <b aria-hidden="true">↗</b></span></article>`;'
$html = $html.Replace($oldCard, $newCard)

$cardCss = @'
.tooltag{max-width:calc(100% - 58px);padding:5px 8px;background:var(--bg);border:1px solid var(--line);border-radius:99px;color:var(--muted);font-size:9px;line-height:1.3;font-weight:700}.cardaction{display:flex;align-items:center;justify-content:space-between;gap:9px;width:100%;margin-top:auto;padding-top:14px;color:var(--blue);font-size:12px;font-weight:700}.cardaction b{font-size:15px}.toolcard p:after{content:none!important}.toolcard:focus-visible,.cat:focus-visible{outline:3px solid #8aafff;outline-offset:3px}
'@
$html = $html.Replace('/* PolyCod visual refresh */', "/* PolyCod visual refresh */`n$visual")
$html = $html.Replace('@media(max-width:1000px)', "$cardCss`n@media(max-width:1000px)")

$html = $html.Replace("function val(id){return parseFloat(document.getElementById(id)?.value)||0}", "function val(id){const raw=document.getElementById(id)?.value?.trim();return raw===''||raw==null?NaN:Number(raw)}")

$wire = @'
wire=function(t){
 const calc=document.querySelector('#calc'),result=document.querySelector('#result'),reset=document.querySelector('#reset');
 if(reset)reset.onclick=()=>openTool(t[0]);if(!calc)return;
 const read=id=>{const el=document.getElementById(id);if(!el||el.value.trim()==='')return NaN;return Number(el.value)};
 const error=message=>{result.classList.add('error-result');result.textContent=message};
 const show=html=>{result.classList.remove('error-result');result.innerHTML=html};
 const bounded=(id,label,min,max)=>{const n=read(id);if(!Number.isFinite(n))return `${label} is required. Enter a valid number.`;if(n<min||n>max)return `${label} must be between ${min} and ${max}.`;return ''};
 const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
 const rounded=n=>Math.round((n+Number.EPSILON)*100)/100;
 calc.onclick=()=>{
  switch(t[4]){
   case'gst':{let e=bounded('amount','Amount',0,1e12)||bounded('rate','GST rate',0,100);if(e)return error(e);let amount=read('amount'),rate=read('rate')/100,inclusive=document.querySelector('#inclusive').value==='yes',base=rounded(inclusive?amount/(1+rate):amount),tax=rounded(inclusive?amount-base:base*rate),total=rounded(base+tax),intra=document.querySelector('#supply').value==='intra',cgst=rounded(tax/2),sgst=rounded(tax-cgst);show(`Taxable value: ${money(base)}<br>${intra?`CGST: ${money(cgst)} &nbsp;·&nbsp; SGST: ${money(sgst)}`:`IGST: ${money(tax)}`}<br><strong>Total: ${money(total)}</strong>`);break}
   case'profit':{let e=bounded('cost','Cost price',0,1e12)||bounded('sell','Selling price',0,1e12);if(e)return error(e);let cost=read('cost'),sell=read('sell'),profit=rounded(sell-cost),margin=sell?`${((profit/sell)*100).toFixed(2)}%`:'Not defined at zero selling price',markup=cost?`${((profit/cost)*100).toFixed(2)}%`:'Not defined at zero cost';show(`Profit / loss: <strong>${money(profit)}</strong><br>Gross margin: ${margin}<br>Markup on cost: ${markup}`);break}
   case'discount':{let e=bounded('price','Original price',0,1e12)||bounded('discount','Discount',0,100);if(e)return error(e);let price=read('price'),discount=rounded(price*read('discount')/100);show(`You save: <strong>${money(discount)}</strong><br>Discounted price: <strong>${money(price-discount)}</strong>`);break}
   case'emi':{let e=bounded('loan','Loan amount',0.01,1e12)||bounded('interest','Annual interest rate',0,100)||bounded('years','Tenure in years',0.01,100);if(e)return error(e);let principal=read('loan'),annual=read('interest')/100,months=Math.round(read('years')*12),monthly=annual/12,emi=monthly===0?principal/months:principal*monthly*Math.pow(1+monthly,months)/(Math.pow(1+monthly,months)-1),repayment=emi*months;show(`Monthly EMI: <strong>${money(emi)}</strong><br>Total interest: ${money(repayment-principal)}<br>Total repayment: ${money(repayment)}<br><small>Calculated with a fixed monthly rate and equal monthly instalments.</small>`);break}
   case'price':{let e=bounded('cost','Unit cost',0,1e12)||bounded('markup','Markup',0,10000);if(e)return error(e);let cost=read('cost'),price=rounded(cost*(1+read('markup')/100)),profit=price-cost,margin=price?`${(profit/price*100).toFixed(2)}%`:'Not defined at zero selling price';show(`Suggested selling price: <strong>${money(price)}</strong><br>Profit per unit: ${money(profit)}<br>Margin on selling price: ${margin}`);break}
   case'attendance':{let e=bounded('workdays','Working days',1,366)||bounded('present','Days present',0,366);if(e)return error(e);let days=read('workdays'),present=read('present');if(present>days)return error('Days present cannot exceed working days.');show(`Attendance rate: <strong>${(present/days*100).toFixed(2)}%</strong><br>${present} of ${days} working days present`);break}
   case'salary':{let e=bounded('gross','Gross monthly salary',0,1e12)||bounded('deduct','Monthly deductions',0,1e12);if(e)return error(e);let gross=read('gross'),deduct=read('deduct');if(deduct>gross)return error('Deductions cannot exceed gross salary.');let net=rounded(gross-deduct);show(`Estimated monthly take-home: <strong>${money(net)}</strong><br>Estimated annual take-home: ${money(net*12)}<br><small>Uses only the deductions you entered; it does not calculate statutory PF, ESI, tax or professional tax.</small>`);break}
   case'reminder':{let phone=document.querySelector('#phone').value.replace(/\D/g,'');let due=read('due');if(!document.querySelector('#customer').value.trim())return error('Enter the customer name.');if(!Number.isFinite(due)||due<0)return error('Enter a valid amount due.');if(!document.querySelector('#business').value.trim())return error('Enter your business name.');if(phone.length<8||phone.length>15)return error('Enter a phone number with country code (8 to 15 digits).');document.querySelector('#msg').value=`Hello ${document.querySelector('#customer').value.trim()}, a friendly reminder that ${money(due)} is due. Please let us know if you have any questions. Thank you — ${document.querySelector('#business').value.trim()}.`;show('Message ready. Review it below, then copy it or open WhatsApp.');break}
   case'description':{let name=document.querySelector('#pname').value.trim(),feature=document.querySelector('#feature').value.trim(),audience=document.querySelector('#audience').value.trim(),tone=document.querySelector('#tone').value.trim();if(!name||!feature||!audience||!tone)return error('Complete all four fields to create a description.');show(esc(`Meet ${name} — ${feature}. Designed for ${audience}, with a ${tone} feel. A thoughtful choice for everyday use.`));break}
   case'document':case'catalogue':{let qty=read('qty'),unit=read('unit'),rate=read('tax');let e=(!document.querySelector('#business').value.trim()?'Business name is required.':'')||(!document.querySelector('#customer').value.trim()?'Customer or document title is required.':'')||(!document.querySelector('#item').value.trim()?'Item or product is required.':'')||bounded('qty','Quantity',0.01,1e7)||bounded('unit','Unit price',0,1e12)||bounded('tax','GST rate',0,100);if(e)return error(e);let subtotal=rounded(qty*unit),tax=rounded(subtotal*rate/100),total=rounded(subtotal+tax);show(`<b>${esc(document.querySelector('#business').value)}</b><br>${esc(t[0])} · ${esc(document.querySelector('#customer').value)}<hr>${esc(document.querySelector('#item').value)} &nbsp; × ${qty} &nbsp; ${money(subtotal)}<br>GST (${rate}%): ${money(tax)}<br><strong>Total: ${money(total)}</strong>`);break}
   case'pdf':{let files=[...document.querySelector('#file').files];if(!files.length)return error('Choose a PDF file first.');if(files.some(f=>f.type!=='application/pdf'))return error('One or more selected files are not PDFs.');show(`${files.length} valid PDF file${files.length===1?'':'s'} selected. PDF merge, split and compression are not available in this draft.`);break}
   case'image':processImage();break;
   case'qr':case'barcode':error('This generator is not available in this draft yet.');break;
  }
 };
 if(document.querySelector('#copy'))document.querySelector('#copy').onclick=async()=>{let text=document.querySelector('#msg')?.value||result?.innerText||'';if(text)try{await navigator.clipboard.writeText(text);show('Copied to clipboard.')}catch{error('Clipboard access was blocked by this browser. Select and copy the text manually.')}};
 if(document.querySelector('#share'))document.querySelector('#share').onclick=()=>{let phone=document.querySelector('#phone').value.replace(/\D/g,'');let message=document.querySelector('#msg').value;if(!message)return error('Create and review the reminder message first.');if(phone.length<8||phone.length>15)return error('Enter a phone number with country code (8 to 15 digits).');location.href=`https://wa.me/${phone}?text=${encodeURIComponent(message)}`};
 if(document.querySelector('#print'))document.querySelector('#print').onclick=()=>{if(!result?.querySelector('strong'))return error('Preview the document before printing.');let printWindow=window.open('','_blank','noopener');if(!printWindow)return error('Allow the print preview window, then try again.');printWindow.document.write(`<!doctype html><html><head><meta charset="utf-8"><title>${esc(t[0])}</title><style>body{font:16px Arial,sans-serif;color:#14264b;max-width:760px;margin:50px auto;padding:30px}hr{border:0;border-top:1px solid #ddd;margin:24px 0}strong{font-size:22px}small{color:#667}</style></head><body>${result.innerHTML}<script>window.onload=()=>window.print()<\/script></body></html>`);printWindow.document.close()};
};
'@
$html = $html.Replace('function processImage(){', "$wire`nfunction processImage(){")

$cssError = '.error-result{background:#fff0f0;border:1px solid #ffd2d2;color:#9c2424}.dark .error-result{background:#3a202a;border-color:#683441;color:#ffc6ce}'
$html = $html.Replace('@media(max-width:1000px)', "$cssError`n@media(max-width:1000px)")

[System.IO.File]::WriteAllText($path, $html, [System.Text.UTF8Encoding]::new($false))
