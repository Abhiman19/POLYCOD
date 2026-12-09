# PolyCod

Static website for PolyCod, a free business utilities platform by Axuore Technologies.

## Publish on GitHub

Upload the contents of this folder to the root of a new GitHub repository. Keep the `tools/` and `categories/` folders in place.

The site uses plain HTML, CSS and JavaScript. It has no package install, build step, environment variables, database or server.

## Deploy with Vercel

1. In Vercel, choose **Add New → Project** and import the GitHub repository.
2. Set the Framework Preset to **Other** and the Root Directory to `.`.
3. Leave Build Command and Install Command blank. Use `.` as the Output Directory.
4. Deploy. Vercel will provide a `vercel.app` URL and can automatically redeploy on pushes to the connected production branch.

`vercel.json` enables clean URLs, trailing slashes and basic security headers.

## Domain and SEO follow-up

Canonical URLs and `sitemap.xml` need the final domain, so they are not included yet. Once the domain is selected and connected in Vercel, add absolute canonical URLs to the homepage and indexable landing pages, create a sitemap using those URLs, add its URL to `robots.txt`, then submit the sitemap in Google Search Console.

## Current tool scope

Calculators, one-item printable document drafts, message templates, salary and attendance estimates, and local image resizing/compression are implemented. QR and barcode generation, plus PDF merge/split/compression, are listed but not implemented in this draft. The salary estimate subtracts only user-entered deductions; it does not calculate statutory payroll deductions.
