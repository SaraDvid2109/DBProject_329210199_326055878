/** @type {import('tailwindcss').Config} */
export default {
  content: ["./index.html", "./src/**/*.{js,ts,tsx}"],
  theme: {
    extend: {
      fontFamily: {
        sans: ["Heebo", "Segoe UI", "Arial", "sans-serif"],
      },
      colors: {
        canvas: {
          DEFAULT: "#eceef2",
          light: "#f4f5f8",
        },
        glass: {
          border: "rgba(255, 255, 255, 0.45)",
          surface: "rgba(255, 255, 255, 0.32)",
          highlight: "rgba(255, 255, 255, 0.55)",
        },
      },
      boxShadow: {
        glass: "0 8px 32px rgba(31, 38, 135, 0.08), 0 2px 8px rgba(0, 0, 0, 0.04)",
        "glass-lg": "0 16px 48px rgba(31, 38, 135, 0.12), 0 4px 16px rgba(0, 0, 0, 0.06)",
        glow: "0 0 60px rgba(56, 189, 248, 0.25), 0 0 100px rgba(168, 85, 247, 0.15)",
      },
      backdropBlur: {
        glass: "16px",
      },
    },
  },
  plugins: [],
};
