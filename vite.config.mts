import { defineConfig } from 'vite'
// import RubyPlugin from 'vite-plugin-ruby'
import ViteRails from "vite-plugin-rails";
import tailwindcss from "@tailwindcss/vite";
export default defineConfig({
  plugins: [
    // RubyPlugin(),
    tailwindcss(),
    ViteRails({
      envVars: { RAILS_ENV: "development" },
      envOptions: { defineOn: "import.meta.env" },
      fullReload: {
        additionalPaths: ["config/routes.rb", "app/views/**/*"],
        delay: 300,
      },
    }),
  ],
  build: { sourcemap: false },
})
