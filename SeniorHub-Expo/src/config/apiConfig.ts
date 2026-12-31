import { Platform } from 'react-native';

function defaultApiBaseUrl(): string {
  if (Platform.OS === 'android') {
    return 'http://10.0.2.2:8000';
  }
  return 'http://localhost:8000';
}

const configuredUrl = process.env.EXPO_PUBLIC_API_URL?.trim();

export const API_CONFIG = {
  baseUrl: (configuredUrl && configuredUrl.length > 0 ? configuredUrl : defaultApiBaseUrl()).replace(
    /\/+$/,
    '',
  ),
  apiPrefix: '/api/v1',
  timeoutMs: 8000,
} as const;
