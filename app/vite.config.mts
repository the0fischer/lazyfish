import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'

export default defineConfig({
  base: './',
  plugins: [react()],
  build: { outDir: 'dist-ui', emptyOutDir: true },
  // fs.allow: the UI reads config/schema (field defaults) from the repo root.
  server: { port: 5173, strictPort: true, fs: { allow: ['..'] } },
})
