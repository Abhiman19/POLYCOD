$ErrorActionPreference='Stop'
$path=(Resolve-Path 'outputs/index.html').Path
$html=[System.IO.File]::ReadAllText($path,[System.Text.Encoding]::UTF8)
$newMoney="function money(n){const value=Number(n||0),rounded=Math.round((value+Math.sign(value)*Number.EPSILON)*100)/100;return (rounded<0?'-':'')+String.fromCharCode(8377)+Math.abs(rounded).toLocaleString('en-IN',{minimumFractionDigits:2,maximumFractionDigits:2})}"
$moneyPattern='function money\(n\)\{[^\r\n]*?(?=\r?\nfunction openTool)'
$html=[regex]::Replace($html,$moneyPattern,[System.Text.RegularExpressions.MatchEvaluator]{param($m)$newMoney},1)
$html=$html.Replace("bounded('years','Tenure in years',0.01,100)","bounded('years','Tenure in years',1,100)")
$html=$html.Replace("let days=read('workdays'),present=read('present');if(present>days)","let days=read('workdays'),present=read('present');if(!Number.isInteger(days)||!Number.isInteger(present))return error('Enter whole numbers for working days and days present.');if(present>days)")
$new=@'
function processImage(){const f=document.querySelector('#file').files[0],result=document.querySelector('#result');if(!f){result.textContent='Choose an image first.';result.classList.add('error-result');return}const img=new Image(),url=URL.createObjectURL(f);img.onerror=()=>{result.textContent='This image format could not be opened by the browser.';result.classList.add('error-result');URL.revokeObjectURL(url)};img.onload=()=>{let width=val('width'),quality=val('quality');if(!Number.isFinite(width)||width<1){result.textContent='Enter a maximum width of at least 1 pixel.';result.classList.add('error-result');URL.revokeObjectURL(url);return}if(!Number.isFinite(quality)||quality<.1||quality>1){result.textContent='JPEG quality must be between 0.1 and 1.';result.classList.add('error-result');URL.revokeObjectURL(url);return}const w=Math.min(Math.floor(width),img.width),h=Math.max(1,Math.round(img.height*w/img.width)),c=document.createElement('canvas');c.width=w;c.height=h;c.getContext('2d').drawImage(img,0,0,w,h);c.toBlob(blob=>{if(!blob){result.textContent='The browser could not encode this image.';result.classList.add('error-result');URL.revokeObjectURL(url);return}const out=URL.createObjectURL(blob),a=document.createElement('a');a.href=out;a.download='polycod-image.jpg';a.click();result.classList.remove('error-result');result.textContent=`Processed locally: ${c.width} × ${c.height}px · ${(blob.size/1024).toFixed(1)} KB`;setTimeout(()=>URL.revokeObjectURL(out),1000);URL.revokeObjectURL(url)},'image/jpeg',quality)};img.src=url}
'@
$imagePattern='function processImage\(\)\{[^\r\n]*\}'
if(-not [regex]::IsMatch($html,$imagePattern)){throw 'Image processor source not found; left the file unchanged.'}
$html=[regex]::Replace($html,$imagePattern,[System.Text.RegularExpressions.MatchEvaluator]{param($m)$new},1)
[System.IO.File]::WriteAllText($path,$html,[System.Text.UTF8Encoding]::new($false))
