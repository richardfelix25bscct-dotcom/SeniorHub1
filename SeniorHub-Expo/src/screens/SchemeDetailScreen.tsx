import React, { useCallback, useEffect, useState } from 'react';
import {
  ActivityIndicator,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from 'react-native';

import { StatusBanner } from '../components/StatusBanner';
import { fetchSchemeDetail } from '../services/seniorHubApi';
import { AppLayout, type SeniorHubColors } from '../theme/appTheme';
import type { LanguageCode, SchemeDetail } from '../types/api';

interface SchemeDetailScreenProps {
  schemeId: string;
  colors: SeniorHubColors;
  lang: LanguageCode;
  onBack: () => void;
}

export function SchemeDetailScreen({
  schemeId,
  colors,
  lang,
  onBack,
}: SchemeDetailScreenProps) {
  const [detail, setDetail] = useState<SchemeDetail | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [offlineNotice, setOfflineNotice] = useState<string | null>(null);

  const load = useCallback(async (signal?: { cancelled: boolean }) => {
    setLoading(true);
    setError(null);
    try {
      const res = await fetchSchemeDetail(schemeId, lang);
      if (signal?.cancelled) return;
      setDetail(res.data);
      setOfflineNotice(res.source === 'live' ? null : (res.notice ?? 'Offline copy shown.'));
    } catch (err) {
      if (signal?.cancelled) return;
      setError(err instanceof Error ? err.message : 'Unable to load scheme details.');
      setDetail(null);
    } finally {
      if (!signal?.cancelled) setLoading(false);
    }
  }, [schemeId, lang]);

  useEffect(() => {
    const signal = { cancelled: false };
    void load(signal);
    return () => {
      signal.cancelled = true;
    };
  }, [load]);

  return (
    <ScrollView contentContainerStyle={styles.container}>
      <Pressable
        accessibilityRole="button"
        onPress={onBack}
        style={[styles.backButton, { borderColor: colors.border, backgroundColor: colors.card }]}
      >
        <Text style={[styles.backText, { color: colors.primary }]}>
          {lang === 'ta' ? '← பின் செல்க' : '← Back to Schemes'}
        </Text>
      </Pressable>

      {offlineNotice ? (
        <StatusBanner
          colors={colors}
          variant="offline"
          message={offlineNotice}
          onRetry={() => void load()}
        />
      ) : null}

      {loading ? (
        <View style={styles.centered}>
          <ActivityIndicator size="large" color={colors.primary} />
          <Text style={[styles.meta, { color: colors.textMuted }]}>
            {lang === 'ta' ? 'விவரங்களைப் பெறுகிறது...' : 'Loading scheme details...'}
          </Text>
        </View>
      ) : error || !detail ? (
        <StatusBanner
          colors={colors}
          variant="error"
          message={error ?? 'Scheme details could not be loaded.'}
          onRetry={() => void load()}
        />
      ) : (
        <>
          <Text style={[styles.title, { color: colors.text }]}>{detail.title}</Text>
          <Text style={[styles.meta, { color: colors.textMuted }]}>
            {lang === 'ta' ? 'துறை' : 'Department'}: {detail.provider}
          </Text>

          <View style={[styles.card, { backgroundColor: colors.card, borderColor: colors.border }]}>
            <Text style={[styles.sectionTitle, { color: colors.text }]}>
              {lang === 'ta' ? 'விளக்கம்' : 'Description'}
            </Text>
            <Text style={[styles.body, { color: colors.text }]}>{detail.summary}</Text>

            <Text style={[styles.sectionTitle, { color: colors.text }]}>
              {lang === 'ta' ? 'பலன்கள்' : 'Benefits'}
            </Text>
            <Text style={[styles.body, { color: colors.text }]}>{detail.benefits}</Text>

            <Text style={[styles.sectionTitle, { color: colors.text }]}>
              {lang === 'ta' ? 'தகுதி' : 'Eligibility'}
            </Text>
            <Text style={[styles.body, { color: colors.text }]}>{detail.eligibility_summary}</Text>
          </View>

          <View style={[styles.card, { backgroundColor: colors.card, borderColor: colors.border }]}>
            <Text style={[styles.sectionTitle, { color: colors.text }]}>
              {lang === 'ta' ? 'நிபந்தனைகள்' : 'Conditions'}
            </Text>
            {detail.conditions.map((item) => (
              <Text key={item} style={[styles.body, { color: colors.text }]}>
                • {item}
              </Text>
            ))}
          </View>

          <View style={[styles.card, { backgroundColor: colors.card, borderColor: colors.border }]}>
            <Text style={[styles.sectionTitle, { color: colors.text }]}>
              {lang === 'ta' ? 'தேவையான ஆவணங்கள்' : 'Required Documents'}
            </Text>
            {detail.required_documents.map((doc) => (
              <Text key={doc} style={[styles.body, { color: colors.text }]}>
                ✓ {doc}
              </Text>
            ))}
          </View>

          <View style={[styles.card, { backgroundColor: colors.card, borderColor: colors.border }]}>
            <Text style={[styles.sectionTitle, { color: colors.text }]}>
              {lang === 'ta' ? 'அதிகாரப்பூர்வ விண்ணப்ப இணைப்புகள்' : 'Official Application Links'}
            </Text>
            {detail.application_links.map((link) => (
              <View key={link.url} style={styles.linkBlock}>
                <Text style={[styles.linkLabel, { color: colors.text }]}>{link.label}</Text>
                <Text style={[styles.linkUrl, { color: colors.primary }]}>{link.url}</Text>
              </View>
            ))}
          </View>
        </>
      )}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    padding: AppLayout.screenPaddingH,
    gap: 14,
    paddingBottom: 32,
  },
  backButton: {
    alignSelf: 'flex-start',
    minHeight: AppLayout.minTouchTarget - 6,
    paddingHorizontal: 14,
    borderRadius: 12,
    borderWidth: 1.5,
    justifyContent: 'center',
  },
  backText: {
    fontSize: 15,
    fontWeight: '700',
  },
  centered: {
    paddingVertical: 40,
    alignItems: 'center',
    gap: 12,
  },
  title: {
    fontSize: 24,
    fontWeight: '800',
    lineHeight: 31,
  },
  meta: {
    fontSize: 16,
    lineHeight: 22,
  },
  card: {
    borderWidth: 1.5,
    borderRadius: AppLayout.cardRadius,
    padding: 16,
    gap: 8,
  },
  sectionTitle: {
    fontSize: 18,
    fontWeight: '800',
    marginTop: 4,
  },
  body: {
    fontSize: 16,
    lineHeight: 24,
  },
  linkBlock: {
    gap: 2,
    paddingVertical: 4,
  },
  linkLabel: {
    fontSize: 16,
    fontWeight: '700',
  },
  linkUrl: {
    fontSize: 14,
  },
});
