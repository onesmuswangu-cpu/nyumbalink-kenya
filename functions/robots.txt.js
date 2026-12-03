export async function onRequest({ request }) {
  const url = new URL(request.url);
  const host = url.hostname.toLowerCase();
  const body = host.endsWith('.pages.dev') || host === 'localhost'
    ? 'User-agent: *\\nDisallow: /\\n'
    : 'User-agent: *\\nAllow: /\\nDisallow: /admin-app/\\nSitemap: ' + url.origin + '/sitemap.xml\\n';
  return new Response(body, { headers: { 'Content-Type': 'text/plain; charset=utf-8', 'Cache-Control': 'public, max-age=3600' } });
}
