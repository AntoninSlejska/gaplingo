// Optional ephemeral, GET-only CORS proxy template for Cloudflare Workers.
// Privacy and security guarantees:
// - Zero logging of URLs, content, headers, or client IP addresses.
// - Zero caching on edge or client (Cache-Control: no-store, cf.cacheTtl: 0).
// - Strictly GET/OPTIONS with Origin allowlist, SSRF guard on every redirect hop,
//   stripped auth/cookie headers, MIME allowlist, 10 MB cap, and 10s timeout.

const DEFAULT_ALLOWED_ORIGINS = ['https://www.slejska.eu'];
const MAX_REDIRECTS = 3;
const MAX_RESPONSE_BYTES = 10 * 1024 * 1024;
const TIMEOUT_MS = 10000;

const BLOCKED_EXACT_HOSTS = new Set([
  'localhost',
  'ip6-localhost',
  'ip6-loopback',
  'metadata',
  'metadata.google.internal',
]);

const BLOCKED_SUFFIXES = [
  '.localhost',
  '.local',
  '.internal',
  '.home.arpa',
  '.lan',
  '.localdomain',
];

const AUTH_OR_PAYWALL_STATUSES = new Set([401, 402, 403, 407, 451]);
const ALLOWED_CONTENT_TYPES = new Set([
  'text/html',
  'application/xhtml+xml',
  'text/plain',
]);

function getAllowedOrigin(request, env) {
  const origin = request.headers.get('Origin');
  if (!origin) return null;
  const configured = (env && env.ALLOWED_ORIGINS)
    ? env.ALLOWED_ORIGINS.split(',').map((s) => s.trim()).filter(Boolean)
    : DEFAULT_ALLOWED_ORIGINS;
  return configured.includes(origin) ? origin : null;
}

function baseCorsHeaders(allowedOrigin) {
  const headers = new Headers({
    'Cache-Control': 'no-store, no-cache, must-revalidate',
    'Pragma': 'no-cache',
    'X-Content-Type-Options': 'nosniff',
    'Vary': 'Origin',
  });
  if (allowedOrigin) {
    headers.set('Access-Control-Allow-Origin', allowedOrigin);
    headers.set('Access-Control-Allow-Methods', 'GET, OPTIONS');
    headers.set('Access-Control-Allow-Headers', 'Accept');
    headers.set('Access-Control-Expose-Headers', 'X-GapLingo-Final-Url, X-GapLingo-Error-Kind');
    headers.set('Access-Control-Max-Age', '600');
  }
  return headers;
}

function errorResponse(status, message, allowedOrigin, errorKind = null) {
  const headers = baseCorsHeaders(allowedOrigin);
  headers.set('Content-Type', 'text/plain; charset=utf-8');
  if (errorKind) {
    headers.set('X-GapLingo-Error-Kind', errorKind);
  }
  return new Response(message, { status, headers });
}

function parseIpv4Part(part) {
  if (!part) return null;
  if (/^0x[0-9a-f]+$/.test(part)) return parseInt(part.slice(2), 16);
  if (/^0[0-7]+$/.test(part)) return parseInt(part.slice(1), 8);
  if (/^[0-9]+$/.test(part)) return parseInt(part, 10);
  return null;
}

function parseIpv4(host) {
  const parts = host.split('.');
  if (parts.length < 1 || parts.length > 4) return null;
  const values = [];
  for (const part of parts) {
    const val = parseIpv4Part(part);
    if (val === null || Number.isNaN(val)) return null;
    values.push(val);
  }
  for (let i = 0; i < values.length - 1; i++) {
    if (values[i] < 0 || values[i] > 255) return null;
  }
  const last = values[values.length - 1];
  if (values.length === 1) {
    if (last < 0 || last > 0xffffffff) return null;
    return [(last >>> 24) & 0xff, (last >>> 16) & 0xff, (last >>> 8) & 0xff, last & 0xff];
  }
  if (values.length === 2) {
    if (last < 0 || last > 0xffffff) return null;
    return [values[0], (last >>> 16) & 0xff, (last >>> 8) & 0xff, last & 0xff];
  }
  if (values.length === 3) {
    if (last < 0 || last > 0xffff) return null;
    return [values[0], values[1], (last >>> 8) & 0xff, last & 0xff];
  }
  if (last < 0 || last > 255) return null;
  return values;
}

function isBlockedIpv4(b) {
  const [a, c, d] = b;
  if (a === 0 || a === 10 || a === 127 || a >= 224) return true;
  if (a === 100 && c >= 64 && c <= 127) return true;
  if (a === 169 && c === 254) return true;
  if (a === 172 && c >= 16 && c <= 31) return true;
  if (a === 192 && c === 0 && (d === 0 || d === 2)) return true;
  if (a === 192 && c === 168) return true;
  if (a === 198 && (c === 18 || c === 19)) return true;
  if (a === 198 && c === 51 && d === 100) return true;
  if (a === 203 && c === 0 && d === 113) return true;
  return false;
}

function parseIpv6(rawHost) {
  const zoneIdx = rawHost.indexOf('%');
  const host = zoneIdx >= 0 ? rawHost.slice(0, zoneIdx) : rawHost;
  const halves = host.split('::');
  if (halves.length > 2) return null;

  const parseGroups = (segment, allowV4) => {
    if (!segment) return [];
    const parts = segment.split(':');
    const groups = [];
    for (let i = 0; i < parts.length; i++) {
      const g = parts[i];
      if (allowV4 && i === parts.length - 1 && g.includes('.')) {
        const v4 = parseIpv4(g);
        if (!v4) return null;
        groups.push((v4[0] << 8) | v4[1], (v4[2] << 8) | v4[3]);
        continue;
      }
      if (!/^[0-9a-f]{1,4}$/.test(g)) return null;
      groups.push(parseInt(g, 16));
    }
    return groups;
  };

  let groups;
  if (halves.length === 2) {
    const head = parseGroups(halves[0], false);
    const tail = parseGroups(halves[1], true);
    if (!head || !tail) return null;
    const missing = 8 - head.length - tail.length;
    if (missing < 1) return null;
    groups = [...head, ...new Array(missing).fill(0), ...tail];
  } else {
    groups = parseGroups(host, true);
    if (!groups || groups.length !== 8) return null;
  }

  const bytes = [];
  for (const group of groups) {
    bytes.push((group >>> 8) & 0xff, group & 0xff);
  }
  return bytes;
}

function isBlockedIpv6(b) {
  if (b.every((x) => x === 0)) return true;
  if (b.slice(0, 15).every((x) => x === 0) && b[15] === 1) return true;
  if ((b[0] & 0xfe) === 0xfc) return true;
  if (b[0] === 0xfe && (b[1] & 0xc0) === 0x80) return true;
  if (b[0] === 0xff) return true;
  if (b[0] === 0x20 && b[1] === 0x01 && b[2] === 0x0d && b[3] === 0xb8) return true;
  if (b.slice(0, 10).every((x) => x === 0) && b[10] === 0xff && b[11] === 0xff) {
    return isBlockedIpv4(b.slice(12, 16));
  }
  if (b.slice(0, 12).every((x) => x === 0)) {
    return isBlockedIpv4(b.slice(12, 16));
  }
  if (
    b[0] === 0x00 &&
    b[1] === 0x64 &&
    b[2] === 0xff &&
    b[3] === 0x9b &&
    b.slice(4, 12).every((x) => x === 0)
  ) {
    return isBlockedIpv4(b.slice(12, 16));
  }
  return false;
}

function validatePublicUrl(rawUrl) {
  let parsed;
  try {
    parsed = new URL(rawUrl);
  } catch {
    return { ok: false, status: 400, message: 'Invalid URL.' };
  }
  if (parsed.protocol !== 'http:' && parsed.protocol !== 'https:') {
    return { ok: false, status: 400, message: 'Only HTTP(S) URLs are allowed.' };
  }
  if (parsed.username || parsed.password) {
    return { ok: false, status: 400, message: 'Embedded credentials are not allowed.' };
  }

  let host = parsed.hostname.toLowerCase();
  if (host.startsWith('[') && host.endsWith(']')) {
    host = host.slice(1, -1);
  }
  while (host.endsWith('.') && host.length > 1) {
    host = host.slice(0, -1);
  }
  if (!host || BLOCKED_EXACT_HOSTS.has(host)) {
    return { ok: false, status: 403, message: 'Private or local addresses are blocked.' };
  }
  for (const suffix of BLOCKED_SUFFIXES) {
    if (host.endsWith(suffix)) {
      return { ok: false, status: 403, message: 'Private or local addresses are blocked.' };
    }
  }
  if (host.includes(':')) {
    const v6 = parseIpv6(host);
    if (!v6 || isBlockedIpv6(v6)) {
      return { ok: false, status: 403, message: 'Private or local addresses are blocked.' };
    }
    return { ok: true, url: parsed };
  }
  const v4 = parseIpv4(host);
  if (v4) {
    if (isBlockedIpv4(v4)) {
      return { ok: false, status: 403, message: 'Private or local addresses are blocked.' };
    }
    return { ok: true, url: parsed };
  }
  if (!host.includes('.')) {
    return { ok: false, status: 403, message: 'Single-label hosts are blocked.' };
  }
  return { ok: true, url: parsed };
}

async function readWithLimit(body, maxBytes) {
  if (!body) return new Uint8Array(0);
  const reader = body.getReader();
  const chunks = [];
  let total = 0;
  while (true) {
    const { done, value } = await reader.read();
    if (done) break;
    total += value.byteLength;
    if (total > maxBytes) {
      await reader.cancel();
      return null;
    }
    chunks.push(value);
  }
  const merged = new Uint8Array(total);
  let offset = 0;
  for (const chunk of chunks) {
    merged.set(chunk, offset);
    offset += chunk.byteLength;
  }
  return merged;
}

export default {
  async fetch(request, env) {
    const allowedOrigin = getAllowedOrigin(request, env);
    if (!allowedOrigin) {
      return errorResponse(403, 'Origin not allowed.', null, 'origin_denied');
    }

    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: baseCorsHeaders(allowedOrigin) });
    }
    if (request.method !== 'GET') {
      return errorResponse(405, 'Only GET requests are allowed.', allowedOrigin);
    }

    const reqUrl = new URL(request.url);
    const targetParam = reqUrl.searchParams.get('url');
    if (!targetParam) {
      return errorResponse(400, 'Missing url query parameter.', allowedOrigin);
    }

    let currentCheck = validatePublicUrl(targetParam);
    if (!currentCheck.ok) {
      return errorResponse(
        currentCheck.status,
        currentCheck.message,
        allowedOrigin,
        currentCheck.status === 403 ? 'private_url' : null,
      );
    }

    let currentUrl = currentCheck.url;
    let upstream;

    try {
      for (let hop = 0; hop <= MAX_REDIRECTS; hop++) {
        upstream = await fetch(currentUrl.toString(), {
          method: 'GET',
          redirect: 'manual',
          headers: {
            'Accept': 'text/html,application/xhtml+xml,text/plain;q=0.9',
          },
          cf: {
            cacheTtl: 0,
            cacheEverything: false,
          },
          signal: AbortSignal.timeout(TIMEOUT_MS),
        });

        if (upstream.status >= 300 && upstream.status < 400) {
          const location = upstream.headers.get('Location');
          if (!location || hop === MAX_REDIRECTS) {
            return errorResponse(502, 'Too many or invalid redirects.', allowedOrigin);
          }
          let nextUrl;
          try {
            nextUrl = new URL(location, currentUrl);
          } catch {
            return errorResponse(400, 'Invalid redirect URL.', allowedOrigin);
          }
          const nextCheck = validatePublicUrl(nextUrl.toString());
          if (!nextCheck.ok) {
            return errorResponse(
              nextCheck.status,
              nextCheck.message,
              allowedOrigin,
              nextCheck.status === 403 ? 'private_url' : null,
            );
          }
          currentUrl = nextCheck.url;
          continue;
        }
        break;
      }
    } catch {
      return errorResponse(502, 'Upstream request failed or timed out.', allowedOrigin);
    }

    if (!upstream) {
      return errorResponse(502, 'Upstream request failed.', allowedOrigin);
    }

    if (AUTH_OR_PAYWALL_STATUSES.has(upstream.status)) {
      return errorResponse(upstream.status, 'Page requires login or subscription.', allowedOrigin, 'paywall');
    }
    if (!upstream.ok) {
      return errorResponse(502, `Upstream returned HTTP ${upstream.status}.`, allowedOrigin);
    }

    const rawType = upstream.headers.get('Content-Type') || '';
    const mime = rawType.split(';')[0].trim().toLowerCase();
    if (!ALLOWED_CONTENT_TYPES.has(mime)) {
      return errorResponse(415, 'Unsupported content type.', allowedOrigin);
    }

    const contentLength = parseInt(upstream.headers.get('Content-Length') || '', 10);
    if (!Number.isNaN(contentLength) && contentLength > MAX_RESPONSE_BYTES) {
      return errorResponse(413, 'Response exceeds 10 MB limit.', allowedOrigin);
    }

    const payload = await readWithLimit(upstream.body, MAX_RESPONSE_BYTES);
    if (payload === null) {
      return errorResponse(413, 'Response exceeds 10 MB limit.', allowedOrigin);
    }

    const headers = baseCorsHeaders(allowedOrigin);
    headers.set('Content-Type', rawType || 'text/html; charset=utf-8');
    headers.set('X-GapLingo-Final-Url', currentUrl.toString());
    return new Response(payload, { status: 200, headers });
  },
};
