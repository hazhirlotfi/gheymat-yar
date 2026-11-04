const appVersion = '1.0.0';

const ratesUrl = String.fromEnvironment(
  'RATES_URL',
  defaultValue: 'http://localhost:8000/rates',
);
