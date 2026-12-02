// @ts-check
import { defineConfig } from "astro/config";

import cloudflare from "@astrojs/cloudflare";

import tailwindcss from "@tailwindcss/vite";

// https://astro.build/config
export default defineConfig({
  output: "server",
  adapter: cloudflare({
    // Avoids needing Cloudflare Paid Image Resizing; R2 already serves optimized WebP
    imageService: "passthrough",
  }),
  session: {
    // Prevents @astrojs/cloudflare from requiring a Cloudflare KV binding
    driver: "memory",
  },
  vite: {
    plugins: [tailwindcss()],
  },
});
