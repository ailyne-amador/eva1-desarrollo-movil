module.exports = ({ config }) => ({
  ...config,
  plugins: [
    ...(config.plugins ?? []),
    ...(process.env.APP_VARIANT === "test"
      ? [["expo-build-properties", { android: { usesCleartextTraffic: true } }]]
      : []),
  ],
});
