import React, { useCallback, useEffect, useState } from 'react';
import {
  ActivityIndicator,
  Pressable,
  RefreshControl,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
} from 'react-native';

import { SchemeCard } from '../components/SchemeCard';
import { StatusBanner } from '../components/StatusBanner';
import { getCategoryLabel } from '../data/offlineFallback';
import { fetchSchemes } from '../services/seniorHubApi';
import { AppLayout, type SeniorHubColors } from '../theme/appTheme';
import type { LanguageCode, SchemeCategory, SchemeSummary } from '../types/api';

interface SchemesScreenProps {
  colors: SeniorHubColors;
  lang: LanguageCode;
  onOpenScheme: (schemeId: string) => void;
}

const CATEGORIES: (SchemeCategory | undefined)[] = [
  undefined,
  'pension',
  'healthcare',
  'travel',
  'other',
];

export function SchemesScreen({ colors, lang, onOpenScheme }: SchemesScreenProps) {
  const [category, setCategory] = useState<SchemeCategory | undefined>(undefined);
  const [query, setQuery] = useState('');
  const [items, setItems] = useState<SchemeSummary[]>([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [offlineNotice, setOfflineNotice] = useState<string | null>(null);

  const load = useCallback(
    async (isRefresh = false, signal?: { cancelled: boolean }) => {
      if (isRefresh) setRefreshing(true);
      else setLoading(true);
      setError(null);
      try {
        const res = await fetchSchemes({ category, q: query, lang });
        if (signal?.cancelled) return;
        setItems(res.data.items);
        setOfflineNotice(res.source === 'live' ? null : (res.notice ?? 'Offline mode active.'));
      } catch (err) {
        if (signal?.cancelled) return;
        setError(err instanceof Error ? err.message : 'Unable to load schemes.');
      } finally {
        if (!signal?.cancelled) {
          setLoading(false);
          setRefreshing(false);
        }
      }
    },
    [category, query, lang],
  );

  useEffect(() => {
    const signal = { cancelled: false };
    const timer = setTimeout(() => {
      void load(false, signal);
    }, query.trim().length > 0 ? 220 : 0);
    return () => {
      signal.cancelled = true;
      clearTimeout(timer);
    };
  }, [load, query]);

  return (
    <ScrollView
      contentContainerStyle={styles.container}
      refreshControl={
        <RefreshControl refreshing={refreshing} onRefresh={() => void load(true)} />
      }
    >
      <Text style={[styles.heading, { color: colors.text }]}>
        {lang === 'ta' ? 'அரசுத் திட்டங்கள்' : 'Government Schemes'}
      </Text>

      <TextInput
        value={query}
        onChangeText={setQuery}
        placeholder={
          lang === 'ta'
            ? 'பெயர் அல்லது முக்கிய சொல் மூலம் தேடுக...'
            : 'Search by name, keyword, or category'
        }
        placeholderTextColor={colors.textMuted}
        style={[
          styles.input,
          { color: colors.text, backgroundColor: colors.card, borderColor: colors.border },
        ]}
      />

      <View style={styles.chipRow}>
        {CATEGORIES.map((cat) => {
          const selected = category === cat;
          const label = cat
            ? getCategoryLabel(cat, lang)
            : lang === 'ta'
              ? 'அனைத்தும்'
              : 'All';
          return (
            <Pressable
              key={label}
              accessibilityRole="button"
              accessibilityState={{ selected }}
              onPress={() => setCategory(cat)}
              style={[
                styles.chip,
                {
                  borderColor: selected ? colors.primary : colors.border,
                  backgroundColor: selected ? colors.primarySoft : colors.card,
                },
              ]}
            >
              <Text style={[styles.chipText, { color: selected ? colors.primary : colors.text }]}>
                {label}
              </Text>
            </Pressable>
          );
        })}
      </View>

      {offlineNotice ? (
        <StatusBanner
          colors={colors}
          variant="offline"
          message={offlineNotice}
          onRetry={() => void load(true)}
          retryLabel={lang === 'ta' ? 'மீண்டும் முயற்சி' : 'Retry'}
        />
      ) : null}

      {error ? (
        <StatusBanner
          colors={colors}
          variant="error"
          message={error}
          onRetry={() => void load(false)}
        />
      ) : null}

      {loading ? (
        <View style={styles.centered}>
          <ActivityIndicator size="large" color={colors.primary} />
          <Text style={[styles.loadingText, { color: colors.textMuted }]}>
            {lang === 'ta' ? 'திட்டங்களைப் பெறுகிறது...' : 'Loading schemes...'}
          </Text>
        </View>
      ) : items.length === 0 ? (
        <View
          style={[
            styles.emptyCard,
            { backgroundColor: colors.card, borderColor: colors.border },
          ]}
        >
          <Text style={[styles.emptyTitle, { color: colors.text }]}>
            {lang === 'ta' ? 'பொருந்தும் திட்டங்கள் இல்லை' : 'No matching schemes'}
          </Text>
          <Text style={[styles.emptyBody, { color: colors.textMuted }]}>
            {lang === 'ta'
              ? 'வேறு தேடல் சொல் அல்லது வகையைத் தேர்ந்தெடுக்கவும்.'
              : 'Try another keyword or clear your selected category.'}
          </Text>
        </View>
      ) : (
        items.map((scheme) => (
          <SchemeCard
            key={scheme.id}
            scheme={scheme}
            colors={colors}
            onPress={() => onOpenScheme(scheme.id)}
          />
        ))
      )}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    padding: AppLayout.screenPaddingH,
    gap: 14,
    paddingBottom: 28,
  },
  heading: {
    fontSize: 26,
    fontWeight: '800',
  },
  input: {
    minHeight: AppLayout.minTouchTarget,
    borderWidth: 1.5,
    borderRadius: 14,
    paddingHorizontal: 16,
    fontSize: 16,
  },
  chipRow: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 8,
  },
  chip: {
    minHeight: 44,
    paddingHorizontal: 14,
    borderRadius: 12,
    borderWidth: 1.5,
    justifyContent: 'center',
  },
  chipText: {
    fontSize: 15,
    fontWeight: '700',
  },
  centered: {
    paddingVertical: 36,
    alignItems: 'center',
    gap: 12,
  },
  loadingText: {
    fontSize: 16,
    fontWeight: '600',
  },
  emptyCard: {
    borderWidth: 1.5,
    borderRadius: AppLayout.cardRadius,
    padding: 20,
    gap: 6,
  },
  emptyTitle: {
    fontSize: 18,
    fontWeight: '700',
  },
  emptyBody: {
    fontSize: 15,
    lineHeight: 22,
  },
});
