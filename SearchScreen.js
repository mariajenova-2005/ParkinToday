import React, { useState } from 'react';
import {
  View,
  Text,
  StyleSheet,
  TextInput,
  TouchableOpacity,
  ScrollView,
  StatusBar,
  Dimensions,
} from 'react-native';
import Svg, { Path, Circle as SvgCircle } from 'react-native-svg';

const { width } = Dimensions.get('window');
const ACCENT = '#00b4d8';
const EV_ACCENT = '#10b981';
const BG = '#eef2f5';
const CARD = '#ffffff';
const TEXT1 = '#111827';
const TEXT2 = '#6b7280';
const TEXT3 = '#9ca3af';

const POPULAR_TAGS = ['Malls', 'Metro', 'Airports', 'Hospitals', 'Markets'];

const MOCK_PLACES = [
  { id: 1, name: 'Indiranagar Commercial Hub', category: 'Markets', lat: 0.004, lng: -0.003 },
  { id: 2, name: 'Phoenix Marketcity Mall', category: 'Malls', lat: -0.006, lng: 0.008 },
  { id: 3, name: 'City Central Metro Station', category: 'Metro', lat: 0.002, lng: -0.002 },
  { id: 4, name: 'Kempegowda International Airport', category: 'Airports', lat: 0.012, lng: 0.015 },
  { id: 5, name: 'St. John Hospital & Research', category: 'Hospitals', lat: -0.003, lng: -0.005 },
  { id: 6, name: 'Nexus Forum Mall', category: 'Malls', lat: -0.008, lng: 0.004 },
  { id: 7, name: 'Central Metro Terminal', category: 'Metro', lat: 0.007, lng: -0.008 },
];

export default function SearchScreen({ onBack, onSelectLocation }) {
  const [query, setQuery] = useState('');
  const [selectedService, setSelectedService] = useState('parking'); // 'parking' | 'ev'
  const [selectedTag, setSelectedTag] = useState(null);

  // Filter based on input query and category tag selection
  const filteredPlaces = MOCK_PLACES.filter(place => {
    const matchesQuery = place.name.toLowerCase().includes(query.toLowerCase());
    const matchesTag = selectedTag ? place.category === selectedTag : true;
    return matchesQuery && matchesTag;
  });

  const handleSelect = (place) => {
    onSelectLocation(place, selectedService);
  };

  const handleTagPress = (tag) => {
    setSelectedTag(prev => (prev === tag ? null : tag));
  };

  const activeColor = selectedService === 'parking' ? ACCENT : EV_ACCENT;

  return (
    <View style={st.root}>
      <StatusBar barStyle="dark-content" backgroundColor={BG} />
      
      {/* ── Search Input Header ── */}
      <View style={st.header}>
        <TouchableOpacity style={st.backBtn} onPress={onBack}>
          <Svg width={20} height={20} viewBox="0 0 24 24" fill="none">
            <Path d="M19 12H5M12 5l-7 7 7 7" stroke={TEXT1} strokeWidth={2} strokeLinecap="round" strokeLinejoin="round" />
          </Svg>
        </TouchableOpacity>
        <View style={st.searchContainer}>
          <Svg width={16} height={16} viewBox="0 0 24 24" fill="none">
            <SvgCircle cx="11" cy="11" r="7" stroke={TEXT2} strokeWidth={1.8} fill="none" />
            <Path d="M21 21l-4.35-4.35" stroke={TEXT2} strokeWidth={1.8} strokeLinecap="round" />
          </Svg>
          <TextInput
            style={st.input}
            placeholder="Search parking or EV charging near..."
            placeholderTextColor={TEXT3}
            value={query}
            onChangeText={setQuery}
            autoFocus
          />
          {query.length > 0 && (
            <TouchableOpacity onPress={() => setQuery('')}>
              <Svg width={18} height={18} viewBox="0 0 24 24" fill="none">
                <Path d="M18 6L6 18M6 6l12 12" stroke={TEXT2} strokeWidth={2} strokeLinecap="round" />
              </Svg>
            </TouchableOpacity>
          )}
        </View>
      </View>

      <ScrollView contentContainerStyle={st.content} showsVerticalScrollIndicator={false}>
        {/* ── Service Type Selector ── */}
        <Text style={st.secTitle}>Looking for</Text>
        <View style={st.selectorContainer}>
          <TouchableOpacity
            style={[st.selectorBtn, selectedService === 'parking' && { backgroundColor: '#e0f7fa', borderColor: ACCENT }]}
            onPress={() => setSelectedService('parking')}
          >
            <Svg width={18} height={18} viewBox="0 0 24 24" fill="none">
              <Path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7z" stroke={selectedService === 'parking' ? ACCENT : TEXT2} strokeWidth={2} fill="none" />
            </Svg>
            <Text style={[st.selectorLabel, selectedService === 'parking' && { color: ACCENT, fontWeight: '700' }]}>
              Parking Spots
            </Text>
          </TouchableOpacity>

          <TouchableOpacity
            style={[st.selectorBtn, selectedService === 'ev' && { backgroundColor: '#e6fffa', borderColor: EV_ACCENT }]}
            onPress={() => setSelectedService('ev')}
          >
            <Svg width={18} height={18} viewBox="0 0 24 24" fill="none">
              <Path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z" stroke={selectedService === 'ev' ? EV_ACCENT : TEXT2} strokeWidth={2} fill="none" />
            </Svg>
            <Text style={[st.selectorLabel, selectedService === 'ev' && { color: EV_ACCENT, fontWeight: '700' }]}>
              EV Charging
            </Text>
          </TouchableOpacity>
        </View>

        {/* ── Category Tags ── */}
        <Text style={st.secTitle}>Popular Categories</Text>
        <View style={st.tagsRow}>
          {POPULAR_TAGS.map(tag => {
            const active = selectedTag === tag;
            return (
              <TouchableOpacity
                key={tag}
                style={[st.tag, active && { backgroundColor: activeColor, borderColor: activeColor }]}
                onPress={() => handleTagPress(tag)}
              >
                <Text style={[st.tagText, active && { color: '#fff', fontWeight: '700' }]}>
                  {tag}
                </Text>
              </TouchableOpacity>
            );
          })}
        </View>

        {/* ── Results List ── */}
        <Text style={st.secTitle}>{query.length > 0 || selectedTag ? 'Search Results' : 'Suggested Locations'}</Text>
        <View style={st.resultsCard}>
          {filteredPlaces.length === 0 ? (
            <View style={st.noResults}>
              <Text style={st.noResultsText}>No destinations match your search.</Text>
            </View>
          ) : (
            filteredPlaces.map((place, index) => (
              <View key={place.id}>
                <TouchableOpacity style={st.resultItem} onPress={() => handleSelect(place)}>
                  <View style={st.pinCircle}>
                    <Svg width={16} height={16} viewBox="0 0 24 24" fill="none">
                      <Path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7z" stroke={TEXT2} strokeWidth={2} fill="none" />
                    </Svg>
                  </View>
                  <View style={{ flex: 1 }}>
                    <Text style={st.placeName}>{place.name}</Text>
                    <Text style={st.placeCat}>{place.category}</Text>
                  </View>
                  <View style={[st.arrowIcon, { backgroundColor: `${activeColor}15` }]}>
                    <Svg width={14} height={14} viewBox="0 0 24 24" fill="none">
                      <Path d="M9 5l7 7-7 7" stroke={activeColor} strokeWidth={2.5} strokeLinecap="round" strokeLinejoin="round" />
                    </Svg>
                  </View>
                </TouchableOpacity>
                {index < filteredPlaces.length - 1 && <View style={st.divider} />}
              </View>
            ))
          )}
        </View>
      </ScrollView>
    </View>
  );
}

const st = StyleSheet.create({
  root: {
    flex: 1,
    backgroundColor: BG,
  },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 16,
    paddingTop: StatusBar.currentHeight ? StatusBar.currentHeight + 10 : 50,
    paddingBottom: 16,
    backgroundColor: CARD,
    borderBottomWidth: 1,
    borderBottomColor: '#e5e7eb',
    gap: 12,
  },
  backBtn: {
    width: 40,
    height: 40,
    borderRadius: 20,
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: '#f3f4f6',
  },
  searchContainer: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: '#f3f4f6',
    borderRadius: 12,
    paddingHorizontal: 12,
    height: 44,
    gap: 8,
  },
  input: {
    flex: 1,
    fontSize: 14.5,
    color: TEXT1,
    fontWeight: '500',
    padding: 0,
  },
  content: {
    padding: 16,
    paddingBottom: 40,
  },
  secTitle: {
    fontSize: 13,
    fontWeight: '800',
    color: TEXT2,
    textTransform: 'uppercase',
    letterSpacing: 0.8,
    marginTop: 20,
    marginBottom: 10,
  },
  selectorContainer: {
    flexDirection: 'row',
    gap: 12,
  },
  selectorBtn: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: CARD,
    borderRadius: 14,
    paddingVertical: 14,
    borderWidth: 1.5,
    borderColor: '#e5e7eb',
    gap: 8,
    elevation: 1,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 1 },
    shadowOpacity: 0.04,
    shadowRadius: 4,
  },
  selectorLabel: {
    fontSize: 13.5,
    color: TEXT2,
    fontWeight: '600',
  },
  tagsRow: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 8,
  },
  tag: {
    paddingHorizontal: 14,
    paddingVertical: 8,
    borderRadius: 20,
    backgroundColor: CARD,
    borderWidth: 1,
    borderColor: '#d1d5db',
  },
  tagText: {
    fontSize: 12.5,
    color: TEXT2,
    fontWeight: '500',
  },
  resultsCard: {
    backgroundColor: CARD,
    borderRadius: 16,
    paddingVertical: 4,
    elevation: 2,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.05,
    shadowRadius: 8,
  },
  resultItem: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 16,
    paddingVertical: 14,
    gap: 12,
  },
  pinCircle: {
    width: 36,
    height: 36,
    borderRadius: 18,
    backgroundColor: '#f3f4f6',
    alignItems: 'center',
    justifyContent: 'center',
  },
  placeName: {
    fontSize: 14,
    fontWeight: '700',
    color: TEXT1,
  },
  placeCat: {
    fontSize: 11.5,
    color: TEXT2,
    marginTop: 2,
  },
  arrowIcon: {
    width: 28,
    height: 28,
    borderRadius: 14,
    alignItems: 'center',
    justifyContent: 'center',
  },
  divider: {
    height: 1,
    backgroundColor: '#f3f4f6',
    marginHorizontal: 16,
  },
  noResults: {
    padding: 24,
    alignItems: 'center',
  },
  noResultsText: {
    fontSize: 13.5,
    color: TEXT2,
    textAlign: 'center',
  },
});
