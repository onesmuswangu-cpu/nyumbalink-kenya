const SUPABASE_URL = 'https://kpprdsdurtsvdcwrlesi.supabase.co';
const SUPABASE_PUBLISHABLE_KEY = 'sb_publishable_81_v0z8LAY0Gw3w6glfiZQ_eyiQeemk';
const CONSENT_KEY = 'kaanami_analytics_consent_v1';
const SESSION_KEY = 'kaanami_analytics_session_v1';
const privacySignal = navigator.doNotTrack === '1' || navigator.globalPrivacyControl === true;

function addMeta(name, content) {
  let node = document.querySelector('meta[name="'+name+'"]');
  if (!node) { node = document.createElement('meta'); node.name = name; document.head.appendChild(node); }
  node.content = content;
}

const isPreview = location.hostname.endsWith('.pages.dev') || location.hostname === 'localhost';
if (isPreview) {
  addMeta('robots', 'noindex,nofollow');
} else {
  let canonical = document.querySelector('link[rel="canonical"]');
  if (!canonical) { canonical = document.createElement('link'); canonical.rel = 'canonical'; document.head.appendChild(canonical); }
  canonical.href = location.origin + location.pathname;
  let ogUrl = document.querySelector('meta[property="og:url"]');
  if (!ogUrl) { ogUrl = document.createElement('meta'); ogUrl.setAttribute('property','og:url'); document.head.appendChild(ogUrl); }
  ogUrl.content = canonical.href;
}

function makeUuid() {
  if (crypto.randomUUID) return crypto.randomUUID();
  const bytes = new Uint8Array(16);
  crypto.getRandomValues(bytes);
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  const hex = [...bytes].map(x => x.toString(16).padStart(2,'0')).join('');
  return hex.slice(0,8)+'-'+hex.slice(8,12)+'-'+hex.slice(12,16)+'-'+hex.slice(16,20)+'-'+hex.slice(20);
}
function sessionId() {
  try {
    let id = sessionStorage.getItem(SESSION_KEY);
    if (!id) { id = makeUuid(); sessionStorage.setItem(SESSION_KEY, id); }
    return id;
  } catch { return makeUuid(); }
}
function referralSource() {
  if (!document.referrer) return 'direct';
  try {
    const host = new URL(document.referrer).hostname.toLowerCase();
    if (host === location.hostname) return 'internal';
    return host.replace(/^www\./,'').slice(0,100) || 'referral';
  } catch { return 'referral'; }
}
async function startTracking() {
  if (privacySignal) return;
  try {
    await fetch(SUPABASE_URL + '/rest/v1/rpc/track_site_view', {
      method: 'POST',
      headers: {
        'apikey': SUPABASE_PUBLISHABLE_KEY,
        'Authorization': 'Bearer ' + SUPABASE_PUBLISHABLE_KEY,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        p_session_id: sessionId(),
        p_page_path: location.pathname.slice(0,300) || '/',
        p_source: referralSource()
      }),
      keepalive: true
    });
  } catch {
    // Analytics is optional and must never block the website.
  }
}

function closePanel() {
  document.getElementById('kaanamiAnalyticsConsent')?.remove();
}
function showConsent() {
  if (document.getElementById('kaanamiAnalyticsConsent')) return;
  const panel = document.createElement('section');
  panel.id = 'kaanamiAnalyticsConsent';
  panel.setAttribute('aria-label','Anonymous analytics choice');
  panel.style.cssText = 'position:fixed;z-index:2147483000;left:14px;right:14px;bottom:14px;max-width:620px;margin:auto;background:#102a43;color:#fff;padding:16px;border-radius:16px;box-shadow:0 12px 36px rgba(0,0,0,.3);font:14px/1.5 system-ui,sans-serif';
  if (privacySignal) {
    panel.innerHTML = '<strong style="display:block;font-size:15px;margin-bottom:5px">Your privacy comes first</strong><p style="margin:0 0 12px;color:#dbe8f4">Your browser sends a Do Not Track or Global Privacy Control signal. Anonymous analytics are switched off for this visit.</p><button type="button" data-close style="border:0;border-radius:9px;padding:10px 13px;background:#a3e635;color:#18320b;font-weight:800">Close</button>';
  } else {
    panel.innerHTML = '<strong style="display:block;font-size:15px;margin-bottom:5px">Help us improve KAA NAMI</strong><p style="margin:0 0 12px;color:#dbe8f4">May we count anonymous page views? We do not store your IP address or personal contact details.</p><div style="display:flex;gap:8px;flex-wrap:wrap"><button type="button" data-choice="yes" style="border:0;border-radius:9px;padding:10px 13px;background:#a3e635;color:#18320b;font-weight:800">Allow anonymous analytics</button><button type="button" data-choice="no" style="border:1px solid #8ca3b5;border-radius:9px;padding:10px 13px;background:transparent;color:#fff;font-weight:700">Not now</button></div>';
  }
  document.body.appendChild(panel);
  panel.addEventListener('click', event => {
    if (event.target.closest('[data-close]')) { closePanel(); return; }
    const choice = event.target.closest('[data-choice]')?.dataset.choice;
    if (!choice) return;
    try { localStorage.setItem(CONSENT_KEY, choice); } catch {}
    closePanel();
    if (choice === 'yes') startTracking();
  });
}
function addPrivacyControl() {
  const footer = document.querySelector('footer,[role="contentinfo"]');
  if (!footer || document.getElementById('kaanamiPrivacyControl')) return;
  const control = document.createElement('button');
  control.id = 'kaanamiPrivacyControl';
  control.type = 'button';
  control.textContent = 'Privacy choices';
  control.style.cssText = 'margin-top:12px;border:0;background:transparent;color:inherit;text-decoration:underline;font:inherit;font-size:12px;cursor:pointer';
  control.addEventListener('click', showConsent);
  footer.appendChild(control);
}
function initialiseAnalytics() {
  addPrivacyControl();
  if (privacySignal) return;
  let existing = null;
  try { existing = localStorage.getItem(CONSENT_KEY); } catch {}
  if (existing === 'yes') startTracking();
  else if (existing !== 'no') showConsent();
}
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initialiseAnalytics, {once:true});
} else {
  initialiseAnalytics();
}
