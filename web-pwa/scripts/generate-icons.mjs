// Erzeugt PWA-Icons (PNG) aus einer eigenen SVG via sharp.
// Output: public/icons/{icon-192,icon-512,icon-maskable-512,apple-touch-icon}.png + favicon.svg
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import sharp from "sharp";

const __dirname = dirname(fileURLToPath(import.meta.url));
const OUT = resolve(__dirname, "..", "public", "icons");
mkdirSync(OUT, { recursive: true });

// Stilisierte Renn-Assel auf dunklem Terrarium-Gruen.
function svg(safeInset) {
  const pad = safeInset ? 96 : 24; // maskable braucht Sicherheitsrand
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">
  <defs>
    <radialGradient id="bg" cx="50%" cy="38%" r="75%">
      <stop offset="0%" stop-color="#1c3a22"/>
      <stop offset="100%" stop-color="#0c130c"/>
    </radialGradient>
  </defs>
  <rect width="512" height="512" rx="${safeInset ? 0 : 96}" fill="url(#bg)"/>
  <g transform="translate(${pad},0)">
    <!-- Speed-Linien -->
    <g stroke="#6fae5a" stroke-width="14" stroke-linecap="round" opacity="0.55">
      <line x1="40" y1="190" x2="150" y2="190"/>
      <line x1="20" y1="256" x2="140" y2="256"/>
      <line x1="40" y1="322" x2="150" y2="322"/>
    </g>
    <!-- Koerpersegmente der Assel -->
    <g>
      <ellipse cx="300" cy="256" rx="120" ry="86" fill="#9bd17a"/>
      <ellipse cx="300" cy="256" rx="120" ry="86" fill="none" stroke="#3f6b34" stroke-width="10"/>
      <line x1="240" y1="178" x2="240" y2="334" stroke="#3f6b34" stroke-width="9"/>
      <line x1="290" y1="172" x2="290" y2="340" stroke="#3f6b34" stroke-width="9"/>
      <line x1="340" y1="178" x2="340" y2="334" stroke="#3f6b34" stroke-width="9"/>
      <!-- Kopf + Auge -->
      <circle cx="392" cy="232" r="20" fill="#0c130c"/>
      <circle cx="398" cy="226" r="6" fill="#dff5cf"/>
      <!-- Fuehler -->
      <path d="M408 222 q34 -34 60 -18" fill="none" stroke="#3f6b34" stroke-width="9" stroke-linecap="round"/>
    </g>
  </g>
</svg>`;
}

writeFileSync(join(OUT, "favicon.svg"), svg(false), "utf8");

async function render(svgStr, size, file) {
  await sharp(Buffer.from(svgStr)).resize(size, size).png().toFile(join(OUT, file));
}

await render(svg(false), 192, "icon-192.png");
await render(svg(false), 512, "icon-512.png");
await render(svg(true), 512, "icon-maskable-512.png");
await render(svg(false), 180, "apple-touch-icon.png");

console.log("icons: favicon.svg + 192/512/maskable/apple-touch erzeugt.");
