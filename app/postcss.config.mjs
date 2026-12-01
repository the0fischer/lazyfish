// Tailwind v4 runs as a PostCSS plugin. autoprefixer and preset-env add vendor prefixes and
// modern-CSS fallbacks; cssnano minifies only in production builds.
const isProd = process.env.NODE_ENV === 'production'

export default {
  plugins: {
    '@tailwindcss/postcss': {},
    'postcss-preset-env': { stage: 2, features: { 'nesting-rules': true } },
    autoprefixer: {},
    ...(isProd ? { cssnano: { preset: 'default' } } : {}),
  },
}
