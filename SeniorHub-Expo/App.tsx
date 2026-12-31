import React, { useState } from 'react';
import {
  Pressable,
  StyleSheet,
  Text,
  useColorScheme,
  View,
} from 'react-native';
import { StatusBar } from 'expo-status-bar';
import { SafeAreaProvider, SafeAreaView } from 'react-native-safe-area-context';

import { AppLayout, getThemeColors } from './src/theme/appTheme';

type TabKey = 'home' | 'meds' | 'care' | 'help';

const TABS: { key: TabKey; label: string; title: string; description: string }[] = [
  {
    key: 'home',
    label: 'Home',
    title: 'SeniorHub',
    description: 'Today dashboard, Emergency & Medical ID access, and daily progress.',
  },
  {
    key: 'meds',
    label: 'Meds',
    title: 'Medications',
    description: 'Daily dose checklist, refill tracking, and adherence history.',
  },
  {
    key: 'care',
    label: 'Care',
    title: 'Care Schedule',
    description: 'Upcoming appointments, daily mood check-ins, and optional vitals.',
  },
  {
    key: 'help',
    label: 'Help',
    title: 'Help & Contacts',
    description: 'Trusted emergency contacts, Medical ID card, and offline care guides.',
  },
];

export default function App() {
  const scheme = useColorScheme();
  const colors = getThemeColors(scheme);
  const [selectedTab, setSelectedTab] = useState<TabKey>('home');
  const activeTab = TABS.find((t) => t.key === selectedTab) ?? TABS[0];

  return (
    <SafeAreaProvider>
      <SafeAreaView style={[styles.container, { backgroundColor: colors.background }]}>
        <StatusBar style={scheme === 'dark' ? 'light' : 'dark'} />
        <View style={styles.content}>
          <Text style={[styles.title, { color: colors.text }]}>{activeTab.title}</Text>
          <View
            style={[
              styles.card,
              { backgroundColor: colors.card, borderColor: colors.border },
            ]}
          >
            <Text style={[styles.body, { color: colors.textMuted }]}>
              {activeTab.description}
            </Text>
          </View>
        </View>

        <View
          style={[
            styles.navBar,
            { backgroundColor: colors.navBackground, borderTopColor: colors.border },
          ]}
        >
          {TABS.map((tab) => {
            const isSelected = tab.key === selectedTab;
            return (
              <Pressable
                key={tab.key}
                accessibilityRole="tab"
                accessibilityState={{ selected: isSelected }}
                onPress={() => setSelectedTab(tab.key)}
                style={[
                  styles.navItem,
                  isSelected && { backgroundColor: colors.primarySoft },
                ]}
              >
                <Text
                  style={[
                    styles.navLabel,
                    { color: isSelected ? colors.text : colors.textMuted },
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
  content: {
    flex: 1,
    paddingHorizontal: AppLayout.screenPaddingH,
    paddingTop: 20,
    gap: 16,
  },
  title: {
    fontSize: 28,
    fontWeight: '800',
  },
  card: {
    padding: 20,
    borderRadius: AppLayout.cardRadius,
    borderWidth: 1,
  },
  body: {
    fontSize: 16,
    lineHeight: 24,
  },
  navBar: {
    flexDirection: 'row',
    borderTopWidth: 1,
    paddingHorizontal: 12,
    paddingVertical: 10,
    gap: 8,
  },
  navItem: {
    flex: 1,
    minHeight: AppLayout.minTouchTarget,
    borderRadius: 14,
    alignItems: 'center',
    justifyContent: 'center',
  },
  navLabel: {
    fontSize: 14,
    fontWeight: '700',
  },
});
