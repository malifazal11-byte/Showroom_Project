/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ["./src/**/*.{js,ts,jsx,tsx,mdx}"],
  theme: {
    extend: {
      colors: {
        ink: "#101820", "ink-2": "#1a242d", "ink-3": "#2a363f",
        gold: "#d6a85c", "gold-deep": "#7a5720", ivory: "#e9e5dc", paper: "#f5f3ee",
        line: "#d3cdc0", slate: "#52636a", mist: "#a9b4b8", danger: "#a63a2b",
        "danger-soft": "#f6e3df", good: "#2f6b4a", "good-soft": "#dfece4",
        "warn-soft": "#f5e8cf", "chart-1": "#b07a24", "chart-2": "#1f6fa3",
      },
      fontFamily: { sans: ["system-ui", "-apple-system", "BlinkMacSystemFont", "Segoe UI", "sans-serif"] },
      borderRadius: { sm: "3px", md: "5px", lg: "8px" },
      transitionTimingFunction: { drive: "cubic-bezier(0.16, 1, 0.3, 1)" },
    },
  },
  plugins: [],
};
