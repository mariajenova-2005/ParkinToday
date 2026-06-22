import React, { useState, useEffect, useRef } from 'react';
import {
  View,
  Text,
  StyleSheet,
  TouchableOpacity,
  StatusBar,
  ActivityIndicator,
  Animated,
  ScrollView,
  Dimensions,
  Platform,
} from 'react-native';
import MapView, { Marker, Circle, PROVIDER_GOOGLE } from 'react-native-maps';
import * as Location from 'expo-location';
import Svg, { Path, Circle as SvgCircle, Rect } from 'react-native-svg';

const { width, height } = Dimensions.get('window');
const ACCENT = '#10b981'; // Eco-green for EV
const ACCENT_DARK = '#059669';
const ACCENT_CYAN = '#00b4d8';
const CARD = '#ffffff';
const TEXT1 = '#111827';
const TEXT2 = '#6b7280';
const TEXT3 = '#9ca3af';
const GREEN = '#10b981';
const AMBER = '#d97706';
const RED = '#dc2626';

// ── Mock EV charging stations (offset from real user location) ──
const MOCK_STATIONS = [
  { id: 1, name: 'Tata Power EZ Charge',   distance: '180 m', available: 3, total: 4, price: '₹18/kWh', type: 'DC Fast', power: '60 kW', connector: 'CCS2', lat:  0.0015, lng:  0.0010 },
  { id: 2, name: 'Zeon Charging Hub',      distance: '420 m', available: 1, total: 2, price: '₹22/kWh', type: 'DC Super', power: '120 kW', connector: 'CCS2', lat: -0.0015, lng:  0.0018 },
  { id: 3, name: 'Jio-bp pulse Station',   distance: '650 m', available: 0, total: 4, price: '₹16/kWh', type: 'AC Charger', power: '22 kW', connector: 'Type 2', lat:  0.0028, lng: -0.0020 },
  { id: 4, name: 'ChargeZone Hub',         distance: '810 m', available: 4, total: 6, price: '₹19/kWh', type: 'DC Fast', power: '50 kW', connector: 'CCS2 & CHAdeMO', lat: -0.0035, lng: -0.0012 },
  { id: 5, name: 'Shell Recharge Point',   distance: '1.2 km', available: 2, total: 2, price: '₹24/kWh', type: 'DC Super', power: '150 kW', connector: 'CCS2', lat:  0.0045, lng:  0.0030 },
];

function statusColor(avail) {
  if (avail === 0) return RED;
  if (avail === 1) return AMBER;
  return GREEN;
}

// ── Custom EV marker ──
function EVMarker({ available, selected }) {
  const col = statusColor(available);
  const bg  = selected ? col : '#fff';
  const fc  = selected ? '#fff' : col;
  return (
    <View style={[mst.markerWrap, { borderColor: col, backgroundColor: bg, transform: [{ scale: selected ? 1.2 : 1 }] }]}>
      <Svg width={16} height={16} viewBox="0 0 24 24" fill="none">
        <Path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z" stroke={fc} strokeWidth={2.5} strokeLinejoin="round" fill={selected ? '#fff' : 'none'} />
      </Svg>
    </View>
  );
}

export default function EVChargingScreen({ onBack, onSearchPress, initialSearchLocation, initialSearchName }) {
  const [permStatus, setPermStatus]   = useState('idle');   // idle | loading | granted | denied
  const [location,   setLocation]     = useState(null);
  const [selected,   setSelected]     = useState(null);
  const [mapReady,   setMapReady]     = useState(false);
  const mapRef = useRef(null);
  const sheetAnim = useRef(new Animated.Value(0)).current;

  // ── Request permission & get location on mount ──
  useEffect(() => {
    (async () => {
      setPermStatus('loading');
      const { status } = await Location.requestForegroundPermissionsAsync();
      if (status !== 'granted') {
        setPermStatus('denied');
        return;
      }
      const pos = await Location.getCurrentPositionAsync({ accuracy: Location.Accuracy.Balanced });
      setLocation(pos.coords);
      setPermStatus('granted');
    })();
  }, []);

  // ── Animate bottom sheet when a station is selected ──
  useEffect(() => {
    Animated.spring(sheetAnim, {
      toValue: selected !== null ? 1 : 0,
      useNativeDriver: true,
      tension: 60,
      friction: 10,
    }).start();
  }, [selected]);

  // ── Center coordinates (either searched location or user location) ──
  const centerCoords = initialSearchLocation || location;

  // ── Stations enriched with center coords ──
  const stations = centerCoords
    ? MOCK_STATIONS.map(s => ({
        ...s,
        latitude:  centerCoords.latitude  + s.lat,
        longitude: centerCoords.longitude + s.lng,
      }))
    : [];

  const selectedStation = stations.find(s => s.id === selected);

  const handleMarkerPress = (id) => {
    setSelected(prev => (prev === id ? null : id));
  };

  const handleCenterUser = () => {
    if (location && mapRef.current) {
      mapRef.current.animateToRegion({
        latitude:  location.latitude,
        longitude: location.longitude,
        latitudeDelta:  0.01,
        longitudeDelta: 0.01,
      }, 600);
    }
  };

  // ── Loading state ──
  if (permStatus === 'idle' || permStatus === 'loading') {
    return (
      <View style={mst.center}>
        <StatusBar barStyle="dark-content" />
        <ActivityIndicator size="large" color={ACCENT} />
        <Text style={mst.loadingText}>Locating EV Charging Stations…</Text>
      </View>
    );
  }

  // ── Permission denied ──
  if (permStatus === 'denied') {
    return (
      <View style={mst.center}>
        <StatusBar barStyle="dark-content" />
        <Svg width={56} height={56} viewBox="0 0 24 24" fill="none">
          <Path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7z" stroke={ACCENT} strokeWidth={1.8} fill="none" />
          <Path d="M9 9l6 6M15 9l-6 6" stroke={RED} strokeWidth={2} strokeLinecap="round" />
        </Svg>
        <Text style={mst.deniedTitle}>Location Access Required</Text>
        <Text style={mst.deniedSub}>Please enable location permission in your device settings to locate nearby EV charging stations.</Text>
        <TouchableOpacity style={mst.backBtn} onPress={onBack}>
          <Text style={mst.backBtnText}>← Go Back</Text>
        </TouchableOpacity>
      </View>
    );
  }

  // ── Map view initial region ──
  const region = centerCoords ? {
    latitude:       centerCoords.latitude,
    longitude:      centerCoords.longitude,
    latitudeDelta:  0.012,
    longitudeDelta: 0.012,
  } : null;

  const sheetTranslateY = sheetAnim.interpolate({
    inputRange: [0, 1],
    outputRange: [320, 0],
  });

  return (
    <View style={mst.root}>
      <StatusBar barStyle="dark-content" translucent backgroundColor="transparent" />

      {/* ── Map ── */}
      <MapView
        ref={mapRef}
        style={mst.map}
        provider={Platform.OS === 'android' ? PROVIDER_GOOGLE : undefined}
        initialRegion={region}
        showsUserLocation
        showsMyLocationButton={false}
        onMapReady={() => setMapReady(true)}
        onPress={() => setSelected(null)}
      >
        {/* Radius circle around center location */}
        {mapReady && centerCoords && (
          <Circle
            center={{ latitude: centerCoords.latitude, longitude: centerCoords.longitude }}
            radius={1100}
            fillColor="rgba(16,185,129,0.06)"
            strokeColor="rgba(16,185,129,0.2)"
            strokeWidth={1}
          />
        )}

        {/* Station markers */}
        {stations.map(station => (
          <Marker
            key={station.id}
            coordinate={{ latitude: station.latitude, longitude: station.longitude }}
            onPress={() => handleMarkerPress(station.id)}
            tracksViewChanges={false}
          >
            <EVMarker available={station.available} selected={selected === station.id} />
          </Marker>
        ))}
      </MapView>

      {/* ── Top bar ── */}
      <View style={mst.topBar}>
        <TouchableOpacity style={mst.backCircle} onPress={onBack}>
          <Svg width={20} height={20} viewBox="0 0 24 24" fill="none">
            <Path d="M19 12H5M12 5l-7 7 7 7" stroke={TEXT1} strokeWidth={2} strokeLinecap="round" strokeLinejoin="round" />
          </Svg>
        </TouchableOpacity>
        <TouchableOpacity style={mst.searchPill} activeOpacity={0.8} onPress={onSearchPress}>
          <Svg width={16} height={16} viewBox="0 0 24 24" fill="none">
            <Path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z" stroke={TEXT2} strokeWidth={1.8} strokeLinecap="round" fill="none" />
          </Svg>
          <Text style={mst.searchText} numberOfLines={1}>
            {initialSearchName || 'Search locations...'}
          </Text>
        </TouchableOpacity>
      </View>

      {/* ── Charging station count badge ── */}
      <View style={mst.badge}>
        <Text style={mst.badgeText}>{stations.filter(s => s.available > 0).length} stations available</Text>
      </View>

      {/* ── Center-on-me FAB ── */}
      <TouchableOpacity style={mst.locFab} onPress={handleCenterUser}>
        <Svg width={22} height={22} viewBox="0 0 24 24" fill="none">
          <SvgCircle cx="12" cy="12" r="4" stroke={ACCENT} strokeWidth={2} fill="none" />
          <Path d="M12 2v3M12 19v3M2 12h3M19 12h3" stroke={ACCENT} strokeWidth={2} strokeLinecap="round" />
        </Svg>
      </TouchableOpacity>

      {/* ── Bottom stations list ── */}
      <View style={mst.listWrap}>
        <Text style={mst.listTitle}>Nearby Stations</Text>
        <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingRight: 20 }}>
          {stations.map(station => {
            const sc = statusColor(station.available);
            const isSelected = selected === station.id;
            return (
              <TouchableOpacity
                key={station.id}
                style={[mst.stationCard, isSelected && mst.stationCardActive]}
                onPress={() => handleMarkerPress(station.id)}
                activeOpacity={0.85}
              >
                <View style={[mst.stationTypeTag, { backgroundColor: '#e6fffa' }]}>
                  <Text style={[mst.stationTypeText, { color: '#047857' }]}>
                    ⚡ {station.power} ({station.type})
                  </Text>
                </View>
                <Text style={mst.stationName} numberOfLines={1}>{station.name}</Text>
                <Text style={mst.stationDist}>{station.distance} away</Text>
                <View style={mst.stationRow}>
                  <View style={[mst.availDot, { backgroundColor: sc }]} />
                  <Text style={[mst.stationAvail, { color: sc }]}>
                    {station.available === 0 ? 'Full' : `${station.available}/${station.total} available`}
                  </Text>
                  <Text style={mst.stationPrice}>{station.price}</Text>
                </View>
                <TouchableOpacity
                  style={[mst.bookBtn, { backgroundColor: station.available === 0 ? '#e5e7eb' : ACCENT }]}
                  disabled={station.available === 0}
                >
                  <Text style={[mst.bookBtnText, { color: station.available === 0 ? TEXT3 : '#fff' }]}>
                    {station.available === 0 ? 'Full' : 'Charge Here'}
                  </Text>
                </TouchableOpacity>
              </TouchableOpacity>
            );
          })}
        </ScrollView>
      </View>

      {/* ── Selected station details sheet ── */}
      {selectedStation && (
        <Animated.View style={[mst.detailSheet, { transform: [{ translateY: sheetTranslateY }] }]}>
          <View style={mst.sheetHandle} />
          <View style={mst.sheetRow}>
            <View style={{ flex: 1 }}>
              <Text style={mst.sheetName}>{selectedStation.name}</Text>
              <Text style={mst.sheetDist}>{selectedStation.distance} away  •  {selectedStation.type}  •  {selectedStation.connector}</Text>
            </View>
            <TouchableOpacity onPress={() => setSelected(null)}>
              <Svg width={22} height={22} viewBox="0 0 24 24" fill="none">
                <Path d="M18 6L6 18M6 6l12 12" stroke={TEXT2} strokeWidth={2} strokeLinecap="round" />
              </Svg>
            </TouchableOpacity>
          </View>
          <View style={mst.sheetStats}>
            <View style={mst.statBox}>
              <Text style={mst.statVal}>{selectedStation.available}</Text>
              <Text style={mst.statLabel}>Available</Text>
            </View>
            <View style={mst.statDivider} />
            <View style={mst.statBox}>
              <Text style={mst.statVal}>{selectedStation.power}</Text>
              <Text style={mst.statLabel}>Power Output</Text>
            </View>
            <View style={mst.statDivider} />
            <View style={mst.statBox}>
              <Text style={[mst.statVal, { color: ACCENT }]}>{selectedStation.price}</Text>
              <Text style={mst.statLabel}>Charging Fee</Text>
            </View>
          </View>
          <TouchableOpacity
            style={[mst.bigBookBtn, selectedStation.available === 0 && mst.bigBookBtnFull]}
            disabled={selectedStation.available === 0}
          >
            <Text style={mst.bigBookBtnText}>
              {selectedStation.available === 0 ? 'Station Fully Occupied' : 'Reserve & Start Charging'}
            </Text>
          </TouchableOpacity>
        </Animated.View>
      )}
    </View>
  );
}

const mst = StyleSheet.create({
  root:         { flex: 1, backgroundColor: '#eef2f5' },
  map:          { flex: 1 },
  center:       { flex: 1, alignItems: 'center', justifyContent: 'center', backgroundColor: '#eef2f5', padding: 32 },
  loadingText:  { marginTop: 14, fontSize: 15, color: TEXT2, fontWeight: '500' },
  deniedTitle:  { fontSize: 20, fontWeight: '800', color: TEXT1, marginTop: 16, textAlign: 'center' },
  deniedSub:    { fontSize: 13.5, color: TEXT2, textAlign: 'center', lineHeight: 20, marginTop: 8 },
  backBtn:      { marginTop: 24, paddingVertical: 12, paddingHorizontal: 28, backgroundColor: ACCENT, borderRadius: 14 },
  backBtnText:  { color: '#fff', fontWeight: '700', fontSize: 14 },

  // Top bar
  topBar:       { position: 'absolute', top: 50, left: 0, right: 0, flexDirection: 'row', alignItems: 'center', paddingHorizontal: 14, gap: 10 },
  backCircle:   { width: 42, height: 42, borderRadius: 21, backgroundColor: CARD, alignItems: 'center', justifyContent: 'center', elevation: 4, shadowColor: '#000', shadowOffset: { width: 0, height: 2 }, shadowOpacity: 0.1, shadowRadius: 6 },
  searchPill:   { flex: 1, flexDirection: 'row', alignItems: 'center', gap: 8, backgroundColor: CARD, paddingHorizontal: 14, paddingVertical: 11, borderRadius: 14, elevation: 4, shadowColor: '#000', shadowOffset: { width: 0, height: 2 }, shadowOpacity: 0.1, shadowRadius: 6 },
  searchText:   { fontSize: 13.5, color: TEXT2, fontWeight: '500' },

  // Badge
  badge:        { position: 'absolute', top: 108, alignSelf: 'center', backgroundColor: ACCENT, paddingHorizontal: 14, paddingVertical: 6, borderRadius: 20, elevation: 4 },
  badgeText:    { color: '#fff', fontSize: 12, fontWeight: '700' },

  // FAB
  locFab:       { position: 'absolute', right: 16, bottom: 290, width: 48, height: 48, borderRadius: 24, backgroundColor: CARD, alignItems: 'center', justifyContent: 'center', elevation: 6, shadowColor: '#000', shadowOffset: { width: 0, height: 3 }, shadowOpacity: 0.12, shadowRadius: 8 },

  // Marker
  markerWrap:   { width: 32, height: 32, borderRadius: 8, borderWidth: 2, alignItems: 'center', justifyContent: 'center', elevation: 4, shadowColor: '#000', shadowOffset: { width: 0, height: 2 }, shadowOpacity: 0.15, shadowRadius: 4 },

  // Bottom list
  listWrap:     { position: 'absolute', bottom: 0, left: 0, right: 0, backgroundColor: CARD, paddingTop: 16, paddingBottom: 24, paddingLeft: 16, borderTopLeftRadius: 24, borderTopRightRadius: 24, elevation: 12, shadowColor: '#000', shadowOffset: { width: 0, height: -4 }, shadowOpacity: 0.1, shadowRadius: 10 },
  listTitle:    { fontSize: 14, fontWeight: '800', color: TEXT1, marginBottom: 12, letterSpacing: -0.2 },
  stationCard:     { width: 190, backgroundColor: '#f8fafc', borderRadius: 16, padding: 14, marginRight: 12, borderWidth: 1.5, borderColor: '#e5e9ec' },
  stationCardActive:{ borderColor: ACCENT, backgroundColor: '#f0fff4' },
  stationTypeTag:  { alignSelf: 'flex-start', paddingHorizontal: 8, paddingVertical: 3, borderRadius: 6, marginBottom: 8 },
  stationTypeText: { fontSize: 10, fontWeight: '700' },
  stationName:     { fontSize: 13, fontWeight: '700', color: TEXT1, marginBottom: 2 },
  stationDist:     { fontSize: 11, color: TEXT3, marginBottom: 8 },
  stationRow:      { flexDirection: 'row', alignItems: 'center', gap: 6, marginBottom: 10 },
  availDot:     { width: 7, height: 7, borderRadius: 4 },
  stationAvail:    { fontSize: 11.5, fontWeight: '700', flex: 1 },
  stationPrice:    { fontSize: 12, fontWeight: '700', color: TEXT1 },
  bookBtn:      { paddingVertical: 9, borderRadius: 10, alignItems: 'center' },
  bookBtnText:  { fontSize: 12, fontWeight: '700' },

  // Detail sheet
  detailSheet:  { position: 'absolute', bottom: 0, left: 0, right: 0, backgroundColor: CARD, borderTopLeftRadius: 24, borderTopRightRadius: 24, padding: 20, paddingBottom: 32, elevation: 20, shadowColor: '#000', shadowOffset: { width: 0, height: -6 }, shadowOpacity: 0.15, shadowRadius: 12 },
  sheetHandle:  { width: 40, height: 4, backgroundColor: '#e2e5ea', borderRadius: 2, alignSelf: 'center', marginBottom: 16 },
  sheetRow:     { flexDirection: 'row', alignItems: 'flex-start', gap: 12, marginBottom: 16 },
  sheetName:    { fontSize: 17, fontWeight: '800', color: TEXT1 },
  sheetDist:    { fontSize: 12, color: TEXT2, marginTop: 4 },
  sheetStats:   { flexDirection: 'row', backgroundColor: '#f8fafc', borderRadius: 14, paddingVertical: 14, marginBottom: 16 },
  statBox:      { flex: 1, alignItems: 'center' },
  statVal:      { fontSize: 22, fontWeight: '800', color: TEXT1 },
  statLabel:    { fontSize: 11, color: TEXT2, marginTop: 2 },
  statDivider:  { width: 1, backgroundColor: '#e5e9ec' },
  bigBookBtn:   { backgroundColor: ACCENT, paddingVertical: 16, borderRadius: 16, alignItems: 'center' },
  bigBookBtnFull: { backgroundColor: '#e5e7eb' },
  bigBookBtnText: { color: '#fff', fontSize: 15.5, fontWeight: '800' },
});
