import React, { useState } from 'react';
import {
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  useColorScheme,
  View,
} from 'react-native';
import { StatusBar } from 'expo-status-bar';
import { SafeAreaProvider, SafeAreaView } from 'react-native-safe-area-context';

import { API_CONFIG } from './src/config/apiConfig';
import { EligibilityScreen } from './src/screens/EligibilityScreen';
import { SchemeDetailScreen } from './src/screens/SchemeDetailScreen';
import { SchemesScreen } from './src/screens/SchemesScreen';
import { AppLayout, getThemeColors } from './src/theme/appTheme';
import type { LanguageCode } from './src/types/api';

type TabKey = 'home' | 'schemes' | 'eligibility' | 'settings';

export default function App() {
  const scheme = useColorScheme();
  const colors = getThemeColors(scheme);
  const [selectedTab, setSelectedTab] = useState<TabKey>('home');
  const [selectedSchemeId, setSelectedSchemeId] = useState<string | null>(null);
  const [lang, setLang] = useState<LanguageCode>('en');

  const openScheme = (schemeId: string) => {
    setSelectedSchemeId(schemeId);
  };

  const tabs: { key: TabKey; label: string }[] = [
    { key: 'home', label: lang === 'ta' ? 'முகப்பு' : 'Home' },
    { key: 'schemes', label: lang === 'ta' ? 'திட்டங்கள்' : 'Schemes' },
    { key: 'eligibility', label: lang === 'ta' ? 'தகுதி' : 'Eligibility' },
    { key: 'settings', label: lang === 'ta' ? 'அமைப்புகள்' : 'Settings' },
  ];

  const renderContent = () => {
    if (selectedSchemeId) {
      return (
        <SchemeDetailScreen
          schemeId={selectedSchemeId}
          colors={colors}
          lang={lang}
          onBack={() => setSelectedSchemeId(null)}
        />
      );
    }

    switch (selectedTab) {
      case 'schemes':
        return <SchemesScreen colors={colors} lang={lang} onOpenScheme={openScheme} />;
      case 'eligibility':
        return <EligibilityScreen colors={colors} lang={lang} onOpenScheme={openScheme} />;
      case 'settings':
        return (
          <ScrollView contentContainerStyle={styles.content}>
            <Text style={[styles.title, { color: colors.text }]}>
              {lang === 'ta' ? 'அமைப்புகள்' : 'Settings'}
            </Text>
            <View style={[styles.card, { backgroundColor: colors.card, borderColor: colors.border }]}>
              <Text style={[styles.cardTitle, { color: colors.text }]}>
                {lang === 'ta' ? 'மொழி / Language' : 'Language'}
              </Text>
              <View style={styles.row}>
                {(['en', 'ta'] as const).map((code) => {
                  const selected = lang === code;
                  return (
                    <Pressable
                      key={code}
                      onPress={() => setLang(code)}
                      style={[
                        styles.langButton,
                        {
                          borderColor: selected ? colors.primary : colors.border,
                          backgroundColor: selected ? colors.primarySoft : colors.background,
                        },
                      ]}
                    >
                      <Text
                        style={[
                          styles.langText,
                          { color: selected ? colors.primary : colors.text },
                        ]}
                      >
                        {code === 'en' ? 'English' : 'தமிழ்'}
                      </Text>
                    </Pressable>
                  );
                })}
              </View>
            </View>
            <View style={[styles.card, { backgroundColor: colors.card, borderColor: colors.border }]}>
              <Text style={[styles.cardTitle, { color: colors.text }]}>API Endpoint</Text>
              <Text style={[styles.body, { color: colors.textMuted }]}>
                {API_CONFIG.baseUrl}
                {API_CONFIG.apiPrefix}
              </Text>
            </View>
          </ScrollView>
        );
      case 'home':
      default:
        return (
          <ScrollView contentContainerStyle={styles.content}>
            <Text style={[styles.title, { color: colors.text }]}>
              {lang === 'ta' ? 'சீனியர்ஹப்' : 'SeniorHub'}
            </Text>
            <Text style={[styles.body, { color: colors.textMuted }]}>
              {lang === 'ta'
                ? 'அரசுத் திட்டங்களைப் பார்க்கவும், உங்கள் தகுதியைச் சரிபார்க்கவும் — ஆஃப்லைன் ஆதரவுடன்.'
                : 'Browse government schemes and check eligibility with automatic offline fallback.'}
            </Text>

            <Pressable
              accessibilityRole="button"
              onPress={() => setSelectedTab('schemes')}
              style={[styles.card, { backgroundColor: colors.card, borderColor: colors.border }]}
            >
              <Text style={[styles.cardTitle, { color: colors.text }]}>
                {lang === 'ta' ? 'அரசுத் திட்டங்கள்' : 'Government Schemes'}
              </Text>
              <Text style={[styles.body, { color: colors.textMuted }]}>
                {lang === 'ta'
                  ? 'FastAPI வழியாக திட்டங்களைப் பெற்று, ஆஃப்லைனிலும் சேமிக்கப்பட்ட தகவலைக் காணுங்கள்.'
                  : 'Fetches live schemes from FastAPI and falls back to saved offline data.'}
              </Text>
            </Pressable>

            <Pressable
              accessibilityRole="button"
              onPress={() => setSelectedTab('eligibility')}
              style={[styles.card, { backgroundColor: colors.card, borderColor: colors.border }]}
            >
              <Text style={[styles.cardTitle, { color: colors.text }]}>
                {lang === 'ta' ? 'தகுதிச் சரிபார்ப்பு' : 'Eligibility Checker'}
              </Text>
              <Text style={[styles.body, { color: colors.textMuted }]}>
                {lang === 'ta'
                  ? 'உங்கள் வயது மற்றும் பதில்களுக்குப் பொருந்தும் திட்டங்களைக் கண்டறியுங்கள்.'
                  : 'Checks your age and criteria against the FastAPI eligibility endpoint.'}
              </Text>
            </Pressable>
          </ScrollView>
        );
    }
  };

  return (
    <SafeAreaProvider>
      <SafeAreaView style={[styles.container, { backgroundColor: colors.background }]}>
        <StatusBar style={scheme === 'dark' ? 'light' : 'dark'} />
        <View style={styles.main}>{renderContent()}</View>

        <View
          style={[
            styles.navBar,
            { backgroundColor: colors.navBackground, borderTopColor: colors.border },
          ]}
        >
          {tabs.map((tab) => {
            const isSelected = !selectedSchemeId && tab.key === selectedTab;
            return (
              <Pressable
                key={tab.key}
                accessibilityRole="tab"
                accessibilityState={{ selected: isSelected }}
                onPress={() => {
                  setSelectedSchemeId(null);
                  setSelectedTab(tab.key);
                }}
                style={[
                  styles.navItem,
                  isSelected && { backgroundColor: colors.primarySoft },
                ]}
              >
                <Text
                  style={[
                    styles.navLabel,
                    { color: isSelected ? colors.primary : colors.textMuted },
                  ]}
                >
                  {tab.label}
                </Text>
              </Pressable>
            );
          })}
        </View>
      </SafeAreaView>
    </SafeAreaProvider>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  main: { flex: 1 },
  content: {
    padding: AppLayout.screenPaddingH,
    gap: 14,
  },
  title: {
    fontSize: 28,
    fontWeight: '800',
  },
  card: {
    padding: 18,
    borderRadius: AppLayout.cardRadius,
    borderWidth: 1.5,
    gap: 6,
  },
  cardTitle: {
    fontSize: 18,
    fontWeight: '800',
  },
  body: {
    fontSize: 16,
    lineHeight: 23,
  },
  row: {
    flexDirection: 'row',
    gap: 10,
    marginTop: 6,
  },
  langButton: {
    flex: 1,
    minHeight: AppLayout.minTouchTarget,
    borderRadius: 12,
    borderWidth: 1.5,
    alignItems: 'center',
    justifyContent: 'center',
  },
  langText: {
    fontSize: 16,
    fontWeight: '700',
  },
  navBar: {
    flexDirection: 'row',
    borderTopWidth: 1,
    paddingHorizontal: 10,
    paddingVertical: 10,
    gap: 6,
  },
  navItem: {
    flex: 1,
    minHeight: AppLayout.minTouchTarget,
    borderRadius: 14,
    alignItems: 'center',
    justifyContent: 'center',
  },
  navLabel: {
    fontSize: 13,
    fontWeight: '700',
  },
});
