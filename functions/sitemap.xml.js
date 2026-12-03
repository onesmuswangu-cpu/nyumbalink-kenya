export async function onRequest({ request }) {
  const url = new URL(request.url);
  const host = url.hostname.toLowerCase();
  if (host.endsWith('.pages.dev') || host === 'localhost') {
    return new Response('Preview sitemap is disabled.', { status: 404, headers: { 'X-Robots-Tag': 'noindex, nofollow' } });
  }
  const base = url.origin;
  const entries = [
    { path: '/', changefreq: 'weekly', priority: '1.0' },
    { path: '/move-me-home.html', changefreq: 'weekly', priority: '0.8' }
  ];
  const xml = '<?xml version="1.0" encoding="UTF-8"?>' +
    '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">' +
    entries.map(entry => '<url><loc>' + base + entry.path + '</loc><changefreq>' + entry.changefreq + '</changefreq><priority>' + entry.priority + '</priority></url>').join('') +
    '</urlset>';
  return new Response(xml, { headers: { 'Content-Type': 'application/xml; charset=utf-8', 'Cache-Control': 'public, max-age=3600' } });
}
