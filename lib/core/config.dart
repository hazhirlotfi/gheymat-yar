const appVersion = '1.0.0';

/// Temporary support address, shown on the About page. Replace it here only.
const supportEmail = 'hazhilotfi@gmail.com';

const ratesUrl = String.fromEnvironment(
  'RATES_URL',
  defaultValue: 'http://localhost:8000/rates',
);
