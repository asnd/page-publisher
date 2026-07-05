// @ts-check
import { defineConfig } from 'astro/config';
import tailwindcss from '@tailwindcss/vite';

// https://astro.build/config
export default defineConfig({
  output: 'static',
  // For GitHub Pages project sites (https://<user>.github.io/<repo>/) set
  // ASTRO_BASE=/<repo> at build time; all other providers serve from /.
  base: process.env.ASTRO_BASE || '/',
  vite: {
    plugins: [tailwindcss()],
  },
});
