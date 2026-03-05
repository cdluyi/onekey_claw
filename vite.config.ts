import { defineConfig, loadEnv } from 'vite';
import react from '@vitejs/plugin-react';
import electron from 'vite-plugin-electron';
import renderer from 'vite-plugin-electron-renderer';
import { resolve } from 'path';

// https://vitejs.dev/config/
export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd());

  return {
    plugins: [
      react(),
      electron([
        {
          // Main process entry file
          entry: 'electron/main/index.ts',
          onstart(options) {
            options.startup();
          },
          vite: {
            define: {
              'import.meta.env.VITE_BRAND_NAME': JSON.stringify(env.VITE_BRAND_NAME),
              'import.meta.env.VITE_BRAND_FULL': JSON.stringify(env.VITE_BRAND_FULL),
              'import.meta.env.VITE_CDN_URL': JSON.stringify(env.VITE_CDN_URL),
              'import.meta.env.VITE_FEEDBACK_URL': JSON.stringify(env.VITE_FEEDBACK_URL),
            },
            build: {
              outDir: 'dist-electron/main',
              rollupOptions: {
                external: ['electron', 'electron-store', 'electron-updater', 'ws'],
              },
            },
          },
        },
        {
          // Preload scripts entry file
          entry: 'electron/preload/index.ts',
          onstart(options) {
            options.reload();
          },
          vite: {
            build: {
              outDir: 'dist-electron/preload',
              rollupOptions: {
                external: ['electron'],
              },
            },
          },
        },
      ]),
      renderer(),
    ],
    resolve: {
      alias: {
        '@': resolve(__dirname, 'src'),
        '@electron': resolve(__dirname, 'electron'),
      },
    },
    server: {
      port: 5173,
    },
    build: {
      outDir: 'dist',
      emptyOutDir: true,
    },
  };
});
