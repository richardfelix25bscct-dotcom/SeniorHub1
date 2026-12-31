import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';

import { AppLayout, type SeniorHubColors } from '../theme/appTheme';
import type { SchemeSummary } from '../types/api';

interface SchemeCardProps {
  scheme: SchemeSummary;
  colors: SeniorHubColors;
  onPress: () => void;
}

export function SchemeCard({ scheme, colors, onPress }: SchemeCardProps) {
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={`${scheme.title}. ${scheme.category_label}. Age ${scheme.min_age}+`}
      onPress={onPress}
      style={[
        styles.card,
        { backgroundColor: colors.card, borderColor: colors.border },
      ]}
    >
      <Text style={[styles.title, { color: colors.text }]}>{scheme.title}</Text>
      <Text style={[styles.provider, { color: colors.textMuted }]}>{scheme.provider}</Text>

      <View style={styles.badgeRow}>
        <View style={[styles.badge, { backgroundColor: colors.primarySoft }]}>
          <Text style={[styles.badgeText, { color: colors.primary }]}>
            {scheme.category_label}
          </Text>
        </View>
        <View style={[styles.badge, { borderColor: colors.border, borderWidth: 1 }]}>
          <Text style={[styles.badgeText, { color: colors.textMuted }]}>
            Age {scheme.min_age}+
          </Text>
        </View>
      </View>

      <Text style={[styles.summary, { color: colors.text }]}>{scheme.summary}</Text>
      <Text style={[styles.benefit, { color: colors.primary }]}>
        Benefit: {scheme.benefits}
      </Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  card: {
    borderRadius: AppLayout.cardRadius,
    borderWidth: 1.5,
    padding: 16,
    gap: 8,
  },
  title: {
    fontSize: 18,
    fontWeight: '800',
    lineHeight: 24,
  },
  provider: {
    fontSize: 15,
    lineHeight: 20,
  },
  badgeRow: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 8,
    marginTop: 2,
  },
  badge: {
    paddingHorizontal: 10,
    paddingVertical: 5,
    borderRadius: 10,
  },
  badgeText: {
    fontSize: 13,
    fontWeight: '700',
  },
  summary: {
    fontSize: 16,
    lineHeight: 23,
  },
  benefit: {
    fontSize: 15,
    fontWeight: '700',
    lineHeight: 21,
  },
});
