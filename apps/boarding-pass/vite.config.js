import { defineConfig } from 'vite';

export default defineConfig({
  plugins: [
    {
      // Cloudflare Rocket Loader rewrites module scripts, and the app never starts if its loader fails
      name: 'cfasync',
      transformIndexHtml: {
        order: 'post',
        handler: (html) => html.replaceAll('<script type="module"', '<script data-cfasync="false" type="module"'),
      },
    },
  ],
  worker: { format: 'es' },
});
