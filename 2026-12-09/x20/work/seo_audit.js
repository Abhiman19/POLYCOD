const fs=require('node:fs'),path=require('node:path');
const root=path.resolve('outputs');
const files=[];
function walk(dir){for(const entry of fs.readdirSync(dir,{withFileTypes:true})){const p=path.join(dir,entry.name);if(entry.isDirectory())walk(p);else if(entry.name==='index.html')files.push(p)}}
walk(root);
const titles=new Map(),problems=[];let schemas=0,descriptions=0,canonical=0;
for(const file of files){const h=fs.readFileSync(file,'utf8'),rel=path.relative(root,file);const title=h.match(/<title>(.*?)<\/title>/)?.[1]||'';const desc=h.match(/<meta name="description" content="([^"]*)"/i)?.[1]||'';
 if(!title)problems.push(`${rel}: missing title`);else if(titles.has(title))problems.push(`${rel}: duplicate title with ${titles.get(title)}`);else titles.set(title,rel);
 if(!desc)problems.push(`${rel}: missing meta description`);else descriptions++;
 const ld=[...h.matchAll(/<script type="application\/ld\+json">([\s\S]*?)<\/script>/g)];for(const m of ld){try{JSON.parse(m[1]);schemas++}catch{problems.push(`${rel}: invalid JSON-LD`)}}
 if(/<link rel="canonical"/i.test(h))canonical++;
 const h1=(h.match(/<h1\b/g)||[]).length;if(h1!==1)problems.push(`${rel}: expected one H1, found ${h1}`);
}
const conf=JSON.parse(fs.readFileSync(path.join(root,'vercel.json'),'utf8'));
if(!conf.cleanUrls||!conf.trailingSlash)problems.push('vercel.json: clean URLs or trailing slash config missing');
if(!fs.readFileSync(path.join(root,'robots.txt'),'utf8').includes('Allow: /'))problems.push('robots.txt: crawl access not open');
console.log(`HTML pages: ${files.length}; unique titles: ${titles.size}; descriptions: ${descriptions}; valid JSON-LD blocks: ${schemas}; canonical links: ${canonical}`);
if(problems.length){console.error(problems.join('\n'));process.exitCode=1}else console.log('SEO page structure checks passed. Canonical URLs and sitemap remain domain dependent.');
