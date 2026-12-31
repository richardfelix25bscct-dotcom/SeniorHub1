import React from 'react';
import { ActivityIndicator, Pressable, StyleSheet, Text, View } from 'react-native';

import { AppLayout, type SeniorHubColors } from '../theme/appTheme';

interface StatusBannerProps {
  colors: SeniorHubColors;
  variant: 'loading' | 'error' | 'offline';
  message: string;
  onRetry?: () => void;
  retryLabel?: string;
}

export function StatusBanner({
  colors,
  variant,
  message,
  onRetry,
  retryLabel = 'Try Again',
}: StatusBannerProps) {
  const accent =
    variant === 'error'
      ? colors.emergency
      : variant === 'offline'
        ? colors.warning
        : colors.primary;

  return (
    <View
      accessibilityRole={variant === 'error' ? 'alert' : 'status'}
      style={[
        styles.banner,
        {
          borderColor: accent,
          backgroundColor: `${accent}1A`,
        },
      ]}
    >
      <View style={styles.row}>
        {variant === 'loading' ? (
          <ActivityIndicator color={accent} size="small" />
        ) : (
          <View style={[styles.dot, { backgroundColor: accent }]} />
        )}
        <Text style={[styles.text, { color: colors.text }]}>{message}</Text>
      </View>

      {onRetry ? (
        <Pressable
          accessibilityRole="button"
          onPress={onRetry}
          style={[styles.retryButton, { borderColor: accent }]}
        >
          <Text style={[styles.retryText, { color: accent }]}>{retryLabel}</Text>
        </Pressable>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  banner: {
    borderWidth: 1.5,
    borderRadius: 16,
    padding: 14,
    gap: 10,
  },
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
  },
  dot: {
    width: 10,
    height: 10,
    borderRadius: 5,
  },
  text: {
    flex: 1,
    fontSize: 15,
    lineHeight: 22,
    fontWeight: '600',
  },
  retryButton: {
    alignSelf: 'flex-start',
    minHeight: AppLayout.minTouchTarget - 8,
    paddingHorizontal: 16,
    borderRadius: 12,
    borderWidth: 1.5,
    justifyContent: 'center',
  },
  retryText: {
    fontSize: 15,
    fontWeight: '700',
  },
});
