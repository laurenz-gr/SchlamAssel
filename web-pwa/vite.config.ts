import { defineConfig } from "vite";
import { VitePWA } from "vite-plugin-pwa";

// GitHub Pages Project-Site liegt unter /<repo>/. Im Dev-Server '/'.
// Override per VITE_BASE moeglich (z. B. fuer anderes Deployment-Ziel).
export default defineConfig(({ command }) => ({
  base: process.env.VITE_BASE ?? (command === "build" ? "/SchlamAssel/" : "/"),
  build: {
    target: "es2021",
    outDir: "dist",
    sourcemap: false
  },
  plugins: [
    VitePWA({
      registerType: "autoUpdate",
      includeAssets: ["icons/apple-touch-icon.png", "icons/favicon.svg"],
      manifest: {
        name: "SchlamAssel",
        short_name: "SchlamAssel",
        description: "Assel-Renn- und Wettspiel mit Roguelike-Elementen.",
        lang: "de",
        start_url: ".",
        scope: ".",
        display: "standalone",
        orientation: "portrait",
        background_color: "#10160f",
        theme_color: "#10160f",
        icons: [
          { src: "icons/icon-192.png", sizes: "192x192", type: "image/png" },
          { src: "icons/icon-512.png", sizes: "512x512", type: "image/png" },
          {
            src: "icons/icon-maskable-512.png",
            sizes: "512x512",
            type: "image/png",
            purpose: "maskable"
          }
        ]
      },
      workbox: {
        globPatterns: ["**/*.{js,css,html,svg,png,webmanifest,json,woff2}"],
        navigateFallback: "index.html",
        cleanupOutdatedCaches: true
      }
    })
  ]
}));
