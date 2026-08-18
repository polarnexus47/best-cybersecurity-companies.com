// Local dev server. Serves the repository root — exactly what GitHub Pages
// does — so relative paths behave identically locally and after deploy.
//
// Port 3211: the sibling satellite project holds 3210.
import http from 'http';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const PORT = process.env.PORT || 3211;

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.svg': 'image/svg+xml; charset=utf-8',
  '.xml': 'application/xml; charset=utf-8',
  '.txt': 'text/plain; charset=utf-8',
  '.webmanifest': 'application/manifest+json; charset=utf-8',
  '.woff2': 'font/woff2',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.webp': 'image/webp',
  '.ico': 'image/x-icon',
};

function send(res, code, type, body) {
  res.writeHead(code, {
    'Content-Type': type,
    'Cache-Control': 'no-store',
    'X-Content-Type-Options': 'nosniff',
  });
  res.end(body);
}

http
  .createServer((req, res) => {
    let urlPath;
    try {
      urlPath = decodeURIComponent(req.url.split('?')[0].split('#')[0]);
    } catch {
      return send(res, 400, 'text/plain; charset=utf-8', 'Bad Request');
    }

    if (urlPath.endsWith('/')) urlPath += 'index.html';

    const filePath = path.join(__dirname, urlPath);
    // Directory-traversal guard
    if (!filePath.startsWith(__dirname)) {
      return send(res, 403, 'text/plain; charset=utf-8', 'Forbidden');
    }

    const serve = (p, fallback) =>
      fs.readFile(p, (err, data) => {
        if (err) {
          if (fallback) return fallback();
          return send(
            res,
            404,
            'text/html; charset=utf-8',
            '<!DOCTYPE html><html lang="en"><meta charset="utf-8">' +
              '<title>404</title><h1>404 - page not found</h1>'
          );
        }
        const type = MIME[path.extname(p).toLowerCase()] || 'application/octet-stream';
        send(res, 200, type, data);
      });

    // /how-we-rank -> /how-we-rank/index.html
    serve(filePath, () => serve(path.join(filePath, 'index.html'), null));
  })
  .listen(PORT, () => console.log(`http://localhost:${PORT}`));
