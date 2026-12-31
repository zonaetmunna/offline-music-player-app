import { LATEST_JSON_URL, PAGE_URL } from './release.js';

const $ = (id) => document.getElementById(id);

function formatSize(bytes) {
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
}

function formatDate(iso) {
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return '';
  return date.toLocaleDateString(undefined, { year: 'numeric', month: 'long', day: 'numeric' });
}

function isRelease(data) {
  return (
    data &&
    typeof data.version === 'string' &&
    typeof data.url === 'string' &&
    /^https:\/\//.test(data.url) &&
    typeof data.size === 'number' &&
    typeof data.sha256 === 'string'
  );
}

async function loadRelease() {
  if (LATEST_JSON_URL.includes('REPLACE_')) throw new Error('not configured');
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 8000);
  try {
    const response = await fetch(LATEST_JSON_URL, { cache: 'no-cache', signal: controller.signal });
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    const data = await response.json();
    if (!isRelease(data)) throw new Error('unexpected latest.json');
    return data;
  } finally {
    clearTimeout(timer);
  }
}

function showRelease(release) {
  const fileName = release.url.split('/').pop() || `ondule-${release.version}.apk`;
  const box = document.querySelector('.download');
  box.dataset.state = 'ready';

  const link = $('download');
  link.href = release.url;
  link.setAttribute('download', fileName);
  $('download-label').textContent = `Download APK ${release.version}`;

  const minAndroid = release.minAndroid || '7.0';
  $('release-meta').innerHTML = '';
  const parts = [
    ['Version', release.version],
    ['Size', formatSize(release.size)],
    ['Needs Android', `${minAndroid}+`],
  ];
  parts.forEach(([label, value], i) => {
    if (i) $('release-meta').append(', ');
    $('release-meta').append(`${label} `);
    const strong = document.createElement('strong');
    strong.textContent = value;
    $('release-meta').append(strong);
  });

  document.querySelectorAll('[data-field="sizeShort"]').forEach((el) => {
    el.textContent = formatSize(release.size);
  });
  document.querySelectorAll('[data-field="minAndroid"]').forEach((el) => {
    el.textContent = minAndroid;
  });

  $('sha256').textContent = release.sha256;
  document.querySelector('[data-copy="sha256"]').disabled = false;
  $('cmd-unix').textContent = `shasum -a 256 ${fileName}`;
  $('cmd-win').textContent = `certutil -hashfile ${fileName} SHA256`;
  const date = formatDate(release.publishedAt);
  $('published').textContent = date ? `Published ${date}.` : '';
}

function showMissing() {
  const box = document.querySelector('.download');
  box.dataset.state = 'missing';
  const link = $('download');
  link.href = '#install';
  link.removeAttribute('download');
  $('download-label').textContent = 'Download coming soon';
  $('release-meta').textContent = 'The first release is being prepared. Check back shortly.';
}

function wireCopyButtons() {
  document.querySelectorAll('.copy').forEach((button) => {
    button.addEventListener('click', async () => {
      const text = $(button.dataset.copy)?.textContent?.trim();
      if (!text) return;
      try {
        await navigator.clipboard.writeText(text);
        button.textContent = 'Copied';
        button.dataset.done = '';
      } catch {
        button.textContent = 'Select and copy';
      }
      setTimeout(() => {
        button.textContent = 'Copy';
        delete button.dataset.done;
      }, 1800);
    });
  });
}

function wireScreenshots() {
  // Screenshots are added later; until then each frame shows its name.
  document.querySelectorAll('.phone img').forEach((img) => {
    const markMissing = () => img.closest('.phone').classList.add('is-missing');
    if (img.complete && img.naturalWidth === 0) markMissing();
    img.addEventListener('error', markMissing);
  });
}

function wireQr() {
  const qr = $('qr');
  if (PAGE_URL.includes('REPLACE_')) return;
  const img = qr.querySelector('img');
  img.addEventListener('load', () => { qr.hidden = false; });
  if (img.complete && img.naturalWidth > 0) qr.hidden = false;
}

wireCopyButtons();
wireScreenshots();
wireQr();
loadRelease().then(showRelease, showMissing);
