$ErrorActionPreference='Stop'
$path=(Resolve-Path 'outputs/index.html').Path
$html=[System.IO.File]::ReadAllText($path,[System.Text.Encoding]::UTF8)

$themePattern='<button class="iconbtn" id="theme"[^>]*>.*?</button>'
$themeMarkup='<button class="themebtn" id="theme" aria-label="Switch colour theme" title="Switch colour theme"><span class="theme-icon" aria-hidden="true">◐</span><span class="theme-label">Theme</span></button>'
$html=[regex]::Replace($html,$themePattern,[System.Text.RegularExpressions.MatchEvaluator]{param($m)$themeMarkup},[System.Text.RegularExpressions.RegexOptions]::Singleline)

$themeLogic="document.querySelector('#theme').onclick=()=>{document.body.classList.toggle('dark');localStorage.setItem('polycod-theme',document.body.classList.contains('dark')?'dark':'light');syncThemeButton()};function syncThemeButton(){let dark=document.body.classList.contains('dark');document.querySelector('.theme-icon').textContent=dark?'☀':'◐';document.querySelector('.theme-label').textContent=dark?'Light':'Theme';document.querySelector('#theme').setAttribute('aria-label',dark?'Switch to light theme':'Switch to dark theme')}if(localStorage.getItem('polycod-theme')==='dark')document.body.classList.add('dark');syncThemeButton();"
$oldTheme="document.querySelector('#theme').onclick=()=>{document.body.classList.toggle('dark');localStorage.setItem('polycod-theme',document.body.classList.contains('dark')?'dark':'light')};if(localStorage.getItem('polycod-theme')==='dark')document.body.classList.add('dark');"
$html=$html.Replace($oldTheme,$themeLogic)

$iconSvg=@'
const icons={
 'GST Calculator':'<rect x="4" y="2.5" width="16" height="19" rx="2"/><path d="M8 6h8M8 10h2m4 0h2M8 14h2m4 0h2M8 18h2m4 0h2"/>',
 'Profit Margin Calculator':'<path d="M4 19V5m0 14h16"/><path d="m7 15 4-4 3 2 5-6"/><path d="M16 7h3v3"/>',
 'Discount Calculator':'<path d="M20.5 13 13 20.5a2 2 0 0 1-2.8 0L3.5 13.8a2 2 0 0 1 0-2.8L11 3.5h7.5A2 2 0 0 1 20.5 5z"/><circle cx="16" cy="8" r="1"/><path d="m9 15 6-6"/>',
 'Business Loan EMI Calculator':'<rect x="3" y="5" width="18" height="15" rx="2"/><path d="M3 10h18M7 15h4"/><path d="M8 5V3h8v2"/>',
 'Wholesale & Retail Price Calculator':'<path d="m3 7 9-4 9 4-9 4z"/><path d="M3 7v10l9 4 9-4V7M12 11v10"/>',
 'GST Invoice Generator':'<path d="M6 2.5h8l5 5v14H6z"/><path d="M14 2.5v5h5M9 12h7M9 16h7"/>',
 'Quotation Generator':'<path d="M8 4H5v17h14V4h-3"/><rect x="8" y="2.5" width="8" height="4" rx="1"/><path d="m8 13 2 2 5-5"/>',
 'Purchase Order Generator':'<circle cx="9" cy="20" r="1"/><circle cx="18" cy="20" r="1"/><path d="M2.5 3h2l2.5 12h11l3-9H6"/><path d="M9 9h7"/>',
 'Payment Receipt Generator':'<path d="M6 3h12v18l-3-2-3 2-3-2-3 2z"/><path d="M9 8h6M9 12h6M9 16h3"/>',
 'Delivery Challan Generator':'<path d="M2 6h12v12H2zM14 10h4l4 4v4h-8z"/><circle cx="6" cy="19" r="2"/><circle cx="18" cy="19" r="2"/><path d="M16 10v4h6"/>',
 'Product Catalogue Creator':'<path d="M4 4.5A2.5 2.5 0 0 1 6.5 2H20v18H6.5A2.5 2.5 0 0 1 4 17.5z"/><path d="M4 5h13M8 9h8M8 13h6M4 17.5A2.5 2.5 0 0 1 6.5 15H20"/>',
 'Price List Generator':'<path d="M8 6h13M8 12h13M8 18h13"/><path d="M3 6h.01M3 12h.01M3 18h.01"/>',
 'QR Code Generator':'<path d="M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3z"/><path d="M14 14h3v3h-3zM20 14v3M17 20h4M20 20v1"/>',
 'Barcode Generator':'<path d="M3 5v14M6 5v14M9 5v14M13 5v14M15 5v14M19 5v14M21 5v14"/>',
 'WhatsApp Payment Reminder':'<path d="M20.5 11.5a8.5 8.5 0 0 1-12.6 7.4L3 20l1.2-4.6a8.5 8.5 0 1 1 16.3-3.9Z"/><path d="M8.5 9c.8 2.4 2.1 3.7 4.6 4.6l1.2-1.2 2.1 1c-.2 1.5-1.2 2.3-2.7 2.1-3.7-.6-6.4-3.3-7-7-.2-1.5.6-2.5 2.1-2.7l1 2.1z"/>',
 'Product Description Generator':'<path d="m14 4 6 6M4 20l4.5-1 10-10a2.1 2.1 0 0 0-3-3l-10 10z"/><path d="M4 4h6M4 8h4"/>',
 'Salary Calculator':'<rect x="2.5" y="5" width="19" height="14" rx="2"/><path d="M2.5 10h19M7 15h3"/><circle cx="16.5" cy="14.5" r="2"/>',
 'Attendance Calculator':'<rect x="3" y="4.5" width="18" height="17" rx="2"/><path d="M7 2.5v4M17 2.5v4M3 9h18"/><path d="m8 15 2 2 5-4"/>',
 'PDF Tools':'<path d="M6 2.5h8l5 5v14H6z"/><path d="M14 2.5v5h5M9 12h7M9 16h5"/><path d="M3 6v16h13"/>',
 'Image Tools':'<rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><path d="m21 15-5-5L5 21"/>'
};
function iconSvg(name){return `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${icons[name]||'<circle cx="12" cy="12" r="8"/>'}</svg>`}
'@
$newCard=@'
const iconFor=tools; ICON_SVG_CONTENT
const card=(t)=>`<article class="toolcard" tabindex="0" role="button" aria-label="Open ${t[0]}: ${t[3]}" data-tool="${t[0]}"><div class="tooltop"><span class="toolico">${iconSvg(t[0])}</span><span class="tooltag">${t[1]}</span></div><h3>${t[0]}</h3><p>${t[3]}</p><span class="cardaction">Open tool <b aria-hidden="true">↗</b></span></article>`;
'@
$newCard=$newCard.Replace('ICON_SVG_CONTENT',$iconSvg)
$html=[regex]::Replace($html,'const iconFor=tools; const card=.*?`;',[System.Text.RegularExpressions.MatchEvaluator]{param($m)$newCard},[System.Text.RegularExpressions.RegexOptions]::Singleline)

$polish=@'
.brandlogo-wrap{background:transparent!important;box-shadow:none!important;padding:0!important;border-radius:0!important}.brandlogo{width:142px;max-height:45px}.footer .brandlogo{width:138px;filter:brightness(1.75) saturate(1.08)}.dark .brandlogo{filter:brightness(1.75) saturate(1.08)}
.themebtn{height:40px;display:inline-flex;align-items:center;justify-content:center;gap:8px;padding:0 12px;border:1px solid var(--line);border-radius:12px;background:var(--paper);color:var(--text);font-size:12px;font-weight:700;transition:.2s}.themebtn:hover{border-color:#b6c9ef;background:var(--soft)}.theme-icon{font-size:17px;line-height:1;color:var(--blue)}
.toolico{display:grid;place-items:center;color:#315fc0;background:linear-gradient(145deg,#eef4ff,#e9eaff);border:1px solid #dce6fb;box-shadow:inset 0 1px 0 #fff,0 5px 13px #254b8d0b}.dark .toolico{color:#a9c1ff;background:linear-gradient(145deg,#243b61,#282b57);border-color:#394c70;box-shadow:inset 0 1px 0 #ffffff0c}.toolico svg{width:23px;height:23px;display:block}.toolcard{position:relative;isolation:isolate;overflow:hidden;background:linear-gradient(150deg,var(--paper),color-mix(in srgb,var(--paper) 91%,var(--soft)));border-color:color-mix(in srgb,var(--line) 70%,#b8caf0);box-shadow:0 8px 22px #1838660a, inset 0 1px 0 #ffffffb5}.toolcard:before{content:"";position:absolute;z-index:-1;right:-35px;top:-48px;width:125px;height:125px;border-radius:50%;background:radial-gradient(circle,#dce8ff8a,transparent 70%)}.dark .toolcard:before{background:radial-gradient(circle,#37558b55,transparent 70%)}.toolcard:hover{border-color:#adc3f4;box-shadow:0 20px 42px #18386616,0 0 0 1px #dbe6ff}.toolcard .tooltop{position:relative}.toolcard .toolico{width:52px;height:52px;border-radius:17px}.toolcard .tooltag{background:color-mix(in srgb,var(--paper) 75%,var(--soft));border-color:color-mix(in srgb,var(--line) 75%,#d6e2f7);font-size:9px;letter-spacing:.1px}.toolcard h3{max-width:95%;font-size:15px;letter-spacing:-.2px}.toolcard p{max-width:95%;font-size:12px;line-height:1.65}.theme-label{white-space:nowrap}
@media(max-width:650px){.themebtn{width:40px;padding:0}.theme-label{display:none}.brandlogo{width:121px;max-height:39px}.toolcard .toolico{width:46px;height:46px;border-radius:15px}}
'@
$html=$html.Replace('@media(max-width:1000px)',"$polish`n@media(max-width:1000px)")
[System.IO.File]::WriteAllText($path,$html,[System.Text.UTF8Encoding]::new($false))
