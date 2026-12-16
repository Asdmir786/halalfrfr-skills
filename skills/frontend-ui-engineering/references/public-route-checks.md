# Public-route checks

Apply to new or changed public page templates intended for search. First confirm index intent for the environment and route. Preserve deliberate restrictions for account pages, staging, and pages intentionally excluded from search.

1. Open a representative changed URL directly for each affected template. Check the final status after redirects. Load a genuinely missing URL and verify the expected HTTP error status as well as the rendered error page.
2. Inspect the initial HTTP response and rendered page for the primary content. Check that discovery uses working internal links with destination URLs in `<a href>`. Confirm that important content and links are available on mobile, regardless of layout changes.
3. Verify a descriptive, distinct page title, the intended canonical URL and index directives, and consistency between the HTTP response, metadata, and sitemap where one exists. Validate structured data where used and match it to visible, accurate content.
4. Check meaningful text alternatives for informative images. Use [product copy quality](../../product-copy-quality/SKILL.md) to verify factual claims, including AI-assisted copy. Use [frontend performance](../../frontend-performance/SKILL.md) for Core Web Vitals and representative performance evidence.
5. Record URLs, observed failures, and environment limits. Use Search Console URL Inspection when relevant and available. Use the project's SEO workflow for sitemap submission or Google Business Profile work when applicable and authorized.

For privacy and commercial disclosures, use the [public-site launch checks](../../project-intake-and-docs/references/public-site-launch.md). See [Google's JavaScript SEO guidance](https://developers.google.com/search/docs/crawling-indexing/javascript/javascript-seo-basics) and [crawlable link guidance](https://developers.google.com/search/docs/crawling-indexing/links-crawlable).
