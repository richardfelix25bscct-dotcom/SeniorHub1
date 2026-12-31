export interface SeniorHubColors {
  primary: string;
  emergency: string;
  success: string;
  warning: string;
  background: string;
  card: string;
  text: string;
  textMuted: string;
  border: string;
  navBackground: string;
  primarySoft: string;
}

export const AppLayout = {
  minTouchTarget: 52,
  cardRadius: 20,
  heroRadius: 24,
  screenPaddingH: 20,
} as const;

export const lightColors: SeniorHubColors = {
  primary: '#0F766E',
  emergency: '#B42318',
  success: '#157347',
  warning: '#B45309',
  background: '#F4F8F7',
  card: '#FFFFFF',
  text: '#102020',
  textMuted: '#4A6161',
  border: '#CBD8D6',
  navBackground: '#FFFFFF',
  primarySoft: '#CCFBF1',
};

export const darkColors: SeniorHubColors = {
  primary: '#2DD4BF',
  emergency: '#F87171',
  success: '#6EE7B7',
  warning: '#FCD34D',
  background: '#0E1515',
  card: '#172222',
  text: '#ECFDF5',
  textMuted: '#9FB5B3',
  border: '#2A3A3A',
  navBackground: '#131D1D',
  primarySoft: '#134E4A',
};

export function getThemeColors(scheme: 'light' | 'dark' | null | undefined): SeniorHubColors {
  return scheme === 'dark' ? darkColors : lightColors;
}
