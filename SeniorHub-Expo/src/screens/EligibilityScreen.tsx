import React, { useState } from 'react';
import {
  ActivityIndicator,
  Pressable,
  ScrollView,
  StyleSheet,
  Switch,
  Text,
  TextInput,
  View,
} from 'react-native';

import { SchemeCard } from '../components/SchemeCard';
import { StatusBanner } from '../components/StatusBanner';
import { checkEligibility } from '../services/seniorHubApi';
import { AppLayout, type SeniorHubColors } from '../theme/appTheme';
import type { EligibilityResponse, IncomeBracket, LanguageCode } from '../types/api';

interface EligibilityScreenProps {
  colors: SeniorHubColors;
  lang: LanguageCode;
  onOpenScheme: (schemeId: string) => void;
}

export function EligibilityScreen({
  colors,
  lang,
  onOpenScheme,
}: EligibilityScreenProps) {
  const [ageText, setAgeText] = useState('');
  const [incomeBracket, setIncomeBracket] = useState<IncomeBracket>('below_limit');
  const [hasGovId, setHasGovId] = useState(true);
  const [hasBankAccount, setHasBankAccount] = useState(true);
  const [isLocalResident, setIsLocalResident] = useState(true);
  const [hasPrescription, setHasPrescription] = useState(false);
  const [hasUtilityInName, setHasUtilityInName] = useState(false);

  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [offlineNotice, setOfflineNotice] = useState<string | null>(null);
  const [result, setResult] = useState<EligibilityResponse | null>(null);

  const handleSubmit = async () => {
    const parsedAge = Number.parseInt(ageText.trim(), 10);
    if (!Number.isFinite(parsedAge) || parsedAge < 0 || parsedAge > 120) {
      setError(
        lang === 'ta'
          ? 'சரியான வயதை உள்ளிடவும் (0 - 120).'
          : 'Please enter a valid age between 0 and 120.',
      );
      return;
    }

    setLoading(true);
    setError(null);
    setOfflineNotice(null);
    try {
      const res = await checkEligibility({
        age: parsedAge,
        income_bracket: incomeBracket,
        has_gov_id: hasGovId,
        has_bank_account: hasBankAccount,
        is_local_resident: isLocalResident,
        has_prescription: hasPrescription,
        has_utility_in_name: hasUtilityInName,
        lang,
      });
      setResult(res.data);
      setOfflineNotice(res.source === 'live' ? null : (res.notice ?? 'Evaluated offline.'));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Unable to check eligibility.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <ScrollView contentContainerStyle={styles.container}>
      <Text style={[styles.heading, { color: colors.text }]}>
        {lang === 'ta' ? 'தகுதிச் சரிபார்ப்பு' : 'Eligibility Checker'}
      </Text>

      <View style={[styles.card, { backgroundColor: colors.card, borderColor: colors.border }]}>
        <Text style={[styles.label, { color: colors.text }]}>
          {lang === 'ta' ? 'உங்கள் வயது (ஆண்டுகள்)' : 'Your age (years)'}
        </Text>
        <TextInput
          value={ageText}
          onChangeText={setAgeText}
          keyboardType="number-pad"
          placeholder="65"
          placeholderTextColor={colors.textMuted}
          style={[
            styles.input,
            { color: colors.text, backgroundColor: colors.background, borderColor: colors.border },
          ]}
        />

        <Text style={[styles.label, { color: colors.text }]}>
          {lang === 'ta' ? 'வருமான நிலை' : 'Income level'}
        </Text>
        <View style={styles.chipRow}>
          {(
            [
              ['below_limit', lang === 'ta' ? 'வரம்பிற்குள்' : 'Within limit'],
              ['above_limit', lang === 'ta' ? 'வரம்பிற்கு மேல்' : 'Above limit'],
              ['unsure', lang === 'ta' ? 'தெரியாது' : 'Not sure'],
            ] as const
          ).map(([value, label]) => {
            const selected = incomeBracket === value;
            return (
              <Pressable
                key={value}
                accessibilityRole="button"
                accessibilityState={{ selected }}
                onPress={() => setIncomeBracket(value)}
                style={[
                  styles.chip,
                  {
                    borderColor: selected ? colors.primary : colors.border,
                    backgroundColor: selected ? colors.primarySoft : colors.background,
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

        <ToggleRow
          label={lang === 'ta' ? 'அரசு அடையாள & வயதுச் சான்று' : 'Valid government ID & age proof'}
          value={hasGovId}
          onValueChange={setHasGovId}
          colors={colors}
        />
        <ToggleRow
          label={lang === 'ta' ? 'செயல்பாட்டில் உள்ள வங்கி கணக்கு' : 'Active bank account'}
          value={hasBankAccount}
          onValueChange={setHasBankAccount}
          colors={colors}
        />
        <ToggleRow
          label={lang === 'ta' ? 'உள்ளூர் குடியிருப்பாளர்' : 'Local resident'}
          value={isLocalResident}
          onValueChange={setIsLocalResident}
          colors={colors}
        />
        <ToggleRow
          label={lang === 'ta' ? 'மருத்துவர் மருந்துச் சீட்டு' : 'Valid doctor prescription'}
          value={hasPrescription}
          onValueChange={setHasPrescription}
          colors={colors}
        />
        <ToggleRow
          label={lang === 'ta' ? 'பெயரில் மின்/நீர் இணைப்பு' : 'Utility bill in applicant/spouse name'}
          value={hasUtilityInName}
          onValueChange={setHasUtilityInName}
          colors={colors}
        />

        <Pressable
          accessibilityRole="button"
          disabled={loading}
          onPress={() => void handleSubmit()}
          style={[styles.primaryButton, { backgroundColor: colors.primary }]}
        >
          {loading ? (
            <ActivityIndicator color="#FFFFFF" />
          ) : (
            <Text style={styles.primaryButtonText}>
              {lang === 'ta' ? 'தகுதியைச் சரிபார்க்க' : 'Check Eligibility'}
            </Text>
          )}
        </Pressable>
      </View>

      {error ? (
        <StatusBanner
          colors={colors}
          variant="error"
          message={error}
          onRetry={() => void handleSubmit()}
        />
      ) : null}

      {offlineNotice ? (
        <StatusBanner
          colors={colors}
          variant="offline"
          message={offlineNotice}
          onRetry={() => void handleSubmit()}
        />
      ) : null}

      {result ? (
        <View style={styles.results}>
          <View
            style={[
              styles.summaryBox,
              {
                borderColor: result.suitable_count > 0 ? colors.success : colors.warning,
                backgroundColor: `${
                  result.suitable_count > 0 ? colors.success : colors.warning
                }1A`,
              },
            ]}
          >
            <Text style={[styles.summaryTitle, { color: colors.text }]}>
              {lang === 'ta'
                ? `${result.total_evaluated} திட்டங்களில் ${result.suitable_count} பொருந்தலாம்`
                : `${result.suitable_count} of ${result.total_evaluated} schemes may suit you`}
            </Text>
            <Text style={[styles.summaryNote, { color: colors.textMuted }]}>
              {result.disclaimer}
            </Text>
          </View>

          {result.suitable_schemes.map((item) => (
            <SchemeCard
              key={item.scheme.id}
              scheme={item.scheme}
              colors={colors}
              onPress={() => onOpenScheme(item.scheme.id)}
            />
          ))}

          {result.other_schemes.length > 0 ? (
            <>
              <Text style={[styles.subheading, { color: colors.text }]}>
                {lang === 'ta' ? 'கூடுதல் தகுதி தேவைப்படும் திட்டங்கள்' : 'May Need Extra Criteria'}
              </Text>
              {result.other_schemes.map((item) => (
                <Pressable
                  key={item.scheme.id}
                  onPress={() => onOpenScheme(item.scheme.id)}
                  style={[
                    styles.partialCard,
                    { backgroundColor: colors.card, borderColor: colors.border },
                  ]}
                >
                  <Text style={[styles.partialTitle, { color: colors.text }]}>
                    {item.scheme.title}
                  </Text>
                  <Text style={[styles.partialReason, { color: colors.warning }]}>
                    {lang === 'ta' ? 'தேவை: ' : 'Needs: '}
                    {item.unmet_criteria.map((c) => c.label).join(', ')}
                  </Text>
                </Pressable>
              ))}
            </>
          ) : null}
        </View>
      ) : null}
    </ScrollView>
  );
}

function ToggleRow({
  label,
  value,
  onValueChange,
  colors,
}: {
  label: string;
  value: boolean;
  onValueChange: (next: boolean) => void;
  colors: SeniorHubColors;
}) {
  return (
    <View style={styles.toggleRow}>
      <Text style={[styles.toggleLabel, { color: colors.text }]}>{label}</Text>
      <Switch
        accessibilityRole="switch"
        accessibilityLabel={label}
        accessibilityState={{ checked: value }}
        value={value}
        onValueChange={onValueChange}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    padding: AppLayout.screenPaddingH,
    gap: 14,
    paddingBottom: 32,
  },
  heading: {
    fontSize: 26,
    fontWeight: '800',
  },
  subheading: {
    fontSize: 19,
    fontWeight: '800',
    marginTop: 8,
  },
  card: {
    borderWidth: 1.5,
    borderRadius: AppLayout.cardRadius,
    padding: 16,
    gap: 12,
  },
  label: {
    fontSize: 16,
    fontWeight: '700',
  },
  input: {
    minHeight: AppLayout.minTouchTarget,
    borderWidth: 1.5,
    borderRadius: 14,
    paddingHorizontal: 16,
    fontSize: 18,
    fontWeight: '600',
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
    fontSize: 14,
    fontWeight: '700',
  },
  toggleRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    minHeight: 48,
    gap: 12,
  },
  toggleLabel: {
    flex: 1,
    fontSize: 16,
  },
  primaryButton: {
    minHeight: AppLayout.minTouchTarget,
    borderRadius: 14,
    alignItems: 'center',
    justifyContent: 'center',
    marginTop: 6,
  },
  primaryButtonText: {
    color: '#FFFFFF',
    fontSize: 17,
    fontWeight: '800',
  },
  results: {
    gap: 12,
  },
  summaryBox: {
    borderWidth: 1.5,
    borderRadius: 16,
    padding: 14,
    gap: 4,
  },
  summaryTitle: {
    fontSize: 18,
    fontWeight: '800',
  },
  summaryNote: {
    fontSize: 14,
    lineHeight: 20,
  },
  partialCard: {
    borderWidth: 1.5,
    borderRadius: 16,
    padding: 14,
    gap: 4,
  },
  partialTitle: {
    fontSize: 16,
    fontWeight: '700',
  },
  partialReason: {
    fontSize: 14,
    fontWeight: '600',
    lineHeight: 20,
  },
});
