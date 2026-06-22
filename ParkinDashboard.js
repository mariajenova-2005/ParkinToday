import React, { useState } from 'react';
import FindParkingScreen from './FindParkingScreen';
import EVChargingScreen from './EVChargingScreen';
import SearchScreen from './SearchScreen';
import NotificationsScreen from './NotificationsScreen';
import {
  View,
  Text,
  ScrollView,
  TouchableOpacity,
  Dimensions,
  StyleSheet,
  StatusBar,
  Image,
  Platform,
} from 'react-native';
import Svg, { Path, Circle, Rect, Line, Defs, LinearGradient, Stop } from 'react-native-svg';

const { width } = Dimensions.get('window');

// ── PALETTE ──
const ACCENT = '#00b4d8';
const ACCENT_DARK = '#008da6';
const BG = '#eef2f5';
const CARD = '#ffffff';
const DARK = '#0c1a2a';
const DARK2 = '#142236';
const HEADER_BG = '#ecfeff'; // Premium soft ice-cyan tint
const TEXT1 = '#111827';
const TEXT2 = '#6b7280';
const TEXT3 = '#9ca3af';
const BORDER = '#e2e5ea';

// ── LOGO ──
const Logo = () => (
  <Image
    source={require('./logo.jpg')}
    style={{ width: 44, height: 44, borderRadius: 10 }}
    resizeMode="cover"
  />
);

// ── ICON SYSTEM ──
const I = ({ name, size = 22, color = '#fff', sw = 1.8 }) => {
  const d = {
    profile: <><Circle cx="12" cy="8" r="4" stroke={color} strokeWidth={sw} fill="none" /><Path d="M20 21a8 8 0 10-16 0" stroke={color} strokeWidth={sw} fill="none" strokeLinecap="round" /></>,
    search: <><Circle cx="11" cy="11" r="7" stroke={color} strokeWidth={sw} fill="none" /><Path d="M21 21l-4.35-4.35" stroke={color} strokeWidth={sw} strokeLinecap="round" /></>,
    bell: <><Path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9M13.73 21a2 2 0 01-3.46 0" stroke={color} strokeWidth={sw} strokeLinecap="round" fill="none" /></>,
    pin: <><Path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7z" stroke={color} strokeWidth={sw} fill="none" /><Circle cx="12" cy="9" r="2.5" stroke={color} strokeWidth={sw} fill="none" /></>,
    calendar: <><Rect x="3" y="4" width="18" height="18" rx="2" stroke={color} strokeWidth={sw} fill="none" /><Path d="M16 2v4M8 2v4M3 10h18" stroke={color} strokeWidth={sw} strokeLinecap="round" /><Path d="M9 16l2 2 4-4" stroke={color} strokeWidth={sw} strokeLinecap="round" strokeLinejoin="round" /></>,
    clock: <><Circle cx="12" cy="12" r="9" stroke={color} strokeWidth={sw} fill="none" /><Path d="M12 7v5l3 3" stroke={color} strokeWidth={sw} strokeLinecap="round" /></>,
    doc: <><Path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z" stroke={color} strokeWidth={sw} fill="none" /><Path d="M14 2v6h6M9 13h6M9 17h4" stroke={color} strokeWidth={sw} strokeLinecap="round" /></>,
    bolt: <><Path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z" stroke={color} strokeWidth={sw} fill="none" strokeLinejoin="round" /></>,
    key: <><Circle cx="12" cy="10" r="3" stroke={color} strokeWidth={sw} fill="none" /><Path d="M12 13v4M10 17h4M12 2v5" stroke={color} strokeWidth={sw} strokeLinecap="round" /><Path d="M7 5l3.5 3.5M17 5l-3.5 3.5" stroke={color} strokeWidth={sw} strokeLinecap="round" /></>,
    tag: <><Path d="M20.59 13.41l-7.17 7.17a2 2 0 01-2.83 0L2 12V2h10l8.59 8.59a2 2 0 010 2.82z" stroke={color} strokeWidth={sw} fill="none" /><Circle cx="7" cy="7" r="1.5" fill={color} /></>,
    grid: <><Rect x="3" y="3" width="7" height="7" rx="1.5" stroke={color} strokeWidth={sw} fill="none" /><Rect x="14" y="3" width="7" height="7" rx="1.5" stroke={color} strokeWidth={sw} fill="none" /><Rect x="3" y="14" width="7" height="7" rx="1.5" stroke={color} strokeWidth={sw} fill="none" /><Rect x="14" y="14" width="7" height="7" rx="1.5" stroke={color} strokeWidth={sw} fill="none" /></>,
    shield: <><Path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" stroke={color} strokeWidth={sw} fill="none" /><Path d="M9 12l2 2 4-4" stroke={color} strokeWidth={sw} strokeLinecap="round" strokeLinejoin="round" /></>,
    home: <><Path d="M3 9l9-7 9 7v11a2 2 0 01-2 2H5a2 2 0 01-2-2V9z" stroke={color} strokeWidth={sw} fill="none" /><Path d="M9 22V12h6v10" stroke={color} strokeWidth={sw} /></>,
    bookmark: <><Path d="M19 21l-7-5-7 5V5a2 2 0 012-2h10a2 2 0 012 2v16z" stroke={color} strokeWidth={sw} fill="none" /></>,
    wallet: <><Rect x="2" y="5" width="20" height="16" rx="2" stroke={color} strokeWidth={sw} fill="none" /><Path d="M2 10h20" stroke={color} strokeWidth={sw} /><Circle cx="17" cy="15" r="1.5" fill={color} /></>,
    user: <><Circle cx="12" cy="8" r="4" stroke={color} strokeWidth={sw} fill="none" /><Path d="M20 21a8 8 0 10-16 0" stroke={color} strokeWidth={sw} fill="none" strokeLinecap="round" /></>,
    right: <Path d="M9 5l7 7-7 7" stroke={color} strokeWidth={sw} strokeLinecap="round" strokeLinejoin="round" fill="none" />,
    plus: <><Line x1="12" y1="5" x2="12" y2="19" stroke={color} strokeWidth={sw} strokeLinecap="round" /><Line x1="5" y1="12" x2="19" y2="12" stroke={color} strokeWidth={sw} strokeLinecap="round" /></>,
    car: <><Path d="M7 17h10M7 17l1.5-6h7l1.5 6" stroke={color} strokeWidth={sw} strokeLinecap="round" fill="none" /><Path d="M9.5 11l.5-3h4l.5 3" stroke={color} strokeWidth={sw} strokeLinecap="round" fill="none" /><Circle cx="9" cy="17" r="1" fill={color} /><Circle cx="15" cy="17" r="1" fill={color} /></>,
    help: <><Circle cx="12" cy="12" r="10" stroke={color} strokeWidth={sw} fill="none" /><Path d="M9.09 9a3 3 0 015.83 1c0 2-3 3-3 3M12 17h.01" stroke={color} strokeWidth={sw} strokeLinecap="round" fill="none" /></>,
    gift: <><Path d="M20 12v10H4V12M2 7h20v5H2zM12 22V7M12 7H7.5a2.5 2.5 0 010-5C11 2 12 7 12 7zM12 7h4.5a2.5 2.5 0 000-5C13 2 12 7 12 7z" stroke={color} strokeWidth={sw} fill="none" strokeLinejoin="round" /></>,
    award: <><Circle cx="12" cy="8" r="7" stroke={color} strokeWidth={sw} fill="none" /><Path d="M8.21 13.89L7 23l5-3 5 3-1.21-9.12" stroke={color} strokeWidth={sw} fill="none" strokeLinecap="round" strokeLinejoin="round" /></>,
    ticket: <><Path d="M22 10V6a2 2 0 00-2-2H4a2 2 0 00-2 2v4a3 3 0 010 6v4a2 2 0 002 2h16a2 2 0 002-2v-4a3 3 0 010-6z" stroke={color} strokeWidth={sw} fill="none" /><Line x1="6" y1="12" x2="18" y2="12" stroke={color} strokeWidth={sw} strokeLinecap="round" strokeDasharray="3 3" /></>,
    coins: <><Circle cx="9" cy="12" r="6" stroke={color} strokeWidth={sw} fill="none" /><Path d="M15 6.07a6 6 0 110 11.86" stroke={color} strokeWidth={sw} fill="none" /></>,
    gear: <><Circle cx="12" cy="12" r="3" stroke={color} strokeWidth={sw} fill="none" /><Path d="M19.4 15a1.65 1.65 0 00.33 1.82l.06.06a2 2 0 11-2.83 2.83l-.06-.06a1.65 1.65 0 00-1.82-.33 1.65 1.65 0 00-1 1.51V21a2 2 0 01-4 0v-.09A1.65 1.65 0 009 19.4a1.65 1.65 0 00-1.82.33l-.06.06a2 2 0 11-2.83-2.83l.06-.06a1.65 1.65 0 00.33-1.82 1.65 1.65 0 00-1.51-1H3a2 2 0 010-4h.09A1.65 1.65 0 004.6 9a1.65 1.65 0 00-.33-1.82l-.06-.06a2 2 0 112.83-2.83l.06.06a1.65 1.65 0 001.82.33H9a1.65 1.65 0 001-1.51V3a2 2 0 014 0v.09a1.65 1.65 0 001 1.51 1.65 1.65 0 001.82-.33l.06-.06a2 2 0 112.83 2.83l-.06.06a1.65 1.65 0 00-.33 1.82V9a1.65 1.65 0 001.51 1H21a2 2 0 010 4h-.09a1.65 1.65 0 00-1.51 1z" stroke={color} strokeWidth={sw} fill="none" /></>,
    parcel: <><Path d="M21 16V8a2 2 0 00-1-1.73l-7-4a2 2 0 00-2 0l-7 4A2 2 0 003 8v8a2 2 0 001 1.73l7 4a2 2 0 002 0l7-4A2 2 0 0021 16z" stroke={color} strokeWidth={sw} fill="none" strokeLinejoin="round" /><Path d="M3.27 6.96L12 12.01l8.73-5.05M12 22.08V12" stroke={color} strokeWidth={sw} strokeLinecap="round" fill="none" /></>,
  };
  return <Svg width={size} height={size} viewBox="0 0 24 24" fill="none">{d[name]}</Svg>;
};

// ── PROFILE TAB ──
function ProfileTab({ user, setTab }) {
  const menuItems = [
    { icon: 'help', label: 'Help', sub: null },
    { icon: 'parcel', label: 'My Bookings', sub: null },
    { icon: 'wallet', label: 'Payment', sub: null },
    { icon: 'clock', label: 'Parking History', sub: null },
    { icon: 'shield', label: 'Safety', sub: null },
    { icon: 'gift', label: 'Refer and Earn', sub: 'Get ₹50' },
    { icon: 'award', label: 'My Rewards', sub: null },
    { icon: 'ticket', label: 'Offers & Deals', sub: null },
    { icon: 'coins', label: 'ParkinToday Credits', sub: null },
    { icon: 'bell', label: 'Notifications', sub: null },
    { icon: 'doc', label: 'Claims', sub: null },
    { icon: 'gear', label: 'Settings', sub: null },
  ];

  return (
    <View style={{ flex: 1, backgroundColor: BG }}>
      <StatusBar barStyle="dark-content" backgroundColor={BG} />
      <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={{ paddingBottom: 100 }}>

        {/* ── Title ── */}
        <View style={st.pHeader}>
          <Text style={st.pTitle}>Profile</Text>
        </View>

        {/* ── User Info Card ── */}
        <View style={st.pCard}>
          {/* Name + Phone row */}
          <TouchableOpacity style={st.pUserRow} activeOpacity={0.7}>
            <View style={st.pAvatar}>
              <I name="user" size={22} color={ACCENT} sw={1.8} />
            </View>
            <View style={{ flex: 1 }}>
              <Text style={st.pUserName}>{user?.name || 'Jose'}</Text>
              <Text style={st.pUserPhone}>{user?.phone || '6379474664'}</Text>
            </View>
            <I name="right" size={16} color={TEXT3} />
          </TouchableOpacity>


        </View>

        {/* ── Menu Items ── */}
        <View style={st.pMenuCard}>
          {menuItems.map((item, i) => (
            <View key={i}>
              <TouchableOpacity style={st.pMenuItem} activeOpacity={0.65}>
                <View style={st.pMenuIconBox}>
                  <I name={item.icon} size={20} color="#475569" sw={1.6} />
                </View>
                <View style={{ flex: 1 }}>
                  <Text style={st.pMenuLabel}>{item.label}</Text>
                  {item.sub ? <Text style={st.pMenuSub}>{item.sub}</Text> : null}
                </View>
                <I name="right" size={15} color={TEXT3} sw={1.5} />
              </TouchableOpacity>
              {i < menuItems.length - 1 && <View style={st.pMenuDivider} />}
            </View>
          ))}
        </View>

        {/* ── Partner Banner ── */}
        <View style={st.pBanner}>
          <View style={{ flex: 1 }}>
            <Text style={st.pBannerTitle}>Earn money with ParkinToday</Text>
            <Text style={st.pBannerSub}>List your parking space!</Text>
          </View>
          <View style={st.pBannerIcon}>
            <Svg width={52} height={52} viewBox="0 0 64 64" fill="none">
              <Rect x="4" y="30" width="56" height="28" rx="4" fill="#e0f7fa" stroke={ACCENT} strokeWidth="2" />
              <Rect x="14" y="20" width="36" height="24" rx="3" fill="#b2ebf2" stroke={ACCENT} strokeWidth="1.5" />
              <Circle cx="20" cy="58" r="5" fill={ACCENT} />
              <Circle cx="44" cy="58" r="5" fill={ACCENT} />
              <Path d="M4 42h56" stroke={ACCENT} strokeWidth="1.5" />
              <Path d="M24 30V20M40 30V20" stroke={ACCENT} strokeWidth="1.5" strokeLinecap="round" />
            </Svg>
          </View>
        </View>

      </ScrollView>
    </View>
  );
}

// ── MAIN ──
export default function ParkinDashboard({ user }) {
  const [tab, setTab] = useState('Home');
  const [findParking, setFindParking] = useState(false);
  const [findEV, setFindEV]           = useState(false);
  const [showSearch, setShowSearch]   = useState(false);
  const [searchLocation, setSearchLocation] = useState(null);
  const [searchName, setSearchName]   = useState('');
  const [showNotifications, setShowNotifications] = useState(false);
  const [hasUnreadNotifications, setHasUnreadNotifications] = useState(true);

  // ── Show Notifications screen ──
  if (showNotifications) {
    return (
      <NotificationsScreen
        onBack={() => setShowNotifications(false)}
        onClearRedDot={() => setHasUnreadNotifications(false)}
      />
    );
  }

  // ── Show Search screen ──
  if (showSearch) {
    return (
      <SearchScreen
        onBack={() => setShowSearch(false)}
        onSelectLocation={(place, service) => {
          const baseLat = 12.9715987;
          const baseLng = 77.5945627;
          const loc = {
            latitude: baseLat + place.lat,
            longitude: baseLng + place.lng,
          };
          setSearchLocation(loc);
          setSearchName(place.name);
          setShowSearch(false);
          if (service === 'parking') {
            setFindParking(true);
            setFindEV(false);
          } else {
            setFindEV(true);
            setFindParking(false);
          }
        }}
      />
    );
  }

  // ── Show Find Parking screen ──
  if (findParking) {
    return (
      <FindParkingScreen
        onBack={() => {
          setFindParking(false);
          setSearchLocation(null);
          setSearchName('');
        }}
        onSearchPress={() => {
          setFindParking(false);
          setShowSearch(true);
        }}
        initialSearchLocation={searchLocation}
        initialSearchName={searchName}
      />
    );
  }

  // ── Show EV Charging screen ──
  if (findEV) {
    return (
      <EVChargingScreen
        onBack={() => {
          setFindEV(false);
          setSearchLocation(null);
          setSearchName('');
        }}
        onSearchPress={() => {
          setFindEV(false);
          setShowSearch(true);
        }}
        initialSearchLocation={searchLocation}
        initialSearchName={searchName}
      />
    );
  }


  const services = [
    { label: 'Find\nParking', icon: 'pin', bg: '#e0f7fa', fg: '#00838f' },
    { label: 'Pre-Book\nSlot', icon: 'calendar', bg: '#e8f5e9', fg: '#2e7d32' },
    { label: 'Challan\nCheck', icon: 'doc', bg: '#fff3e0', fg: '#e65100' },
    { label: 'Parking\nHistory', icon: 'clock', bg: '#ede7f6', fg: '#5e35b1' },
    { label: 'EV\nCharging', icon: 'bolt', bg: '#e3f2fd', fg: '#1565c0' },
    { label: 'Valet\nService', icon: 'key', bg: '#fce4ec', fg: '#c62828' },
    { label: 'Offers &\nDeals', icon: 'tag', bg: '#fff8e1', fg: '#f9a825' },
    { label: 'View\nAll', icon: 'grid', bg: '#f3f4f6', fg: '#374151' },
  ];



  const navItems = [
    { n: 'Home', i: 'home' },
    { n: 'Bookings', i: 'bookmark' },
    { n: 'Wallet', i: 'wallet' },
    { n: 'Profile', i: 'user' },
  ];

  if (tab === 'Profile') {
    return (
      <View style={st.root}>
        <ProfileTab user={user} setTab={setTab} />
        {/* Bottom Nav */}
        <View style={st.nav}>
          {navItems.map(({ n, i: icon }) => {
            const active = tab === n;
            return (
              <TouchableOpacity key={n} style={st.navItem} onPress={() => setTab(n)}>
                {active && <View style={st.navBar} />}
                <I name={icon} size={21} color={active ? ACCENT : TEXT3} sw={active ? 2.2 : 1.7} />
                <Text style={[st.navText, active && st.navTextActive]}>{n}</Text>
              </TouchableOpacity>
            );
          })}
        </View>
      </View>
    );
  }

  return (
    <View style={st.root}>
      <StatusBar barStyle="dark-content" backgroundColor={HEADER_BG} />
      <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={{ paddingBottom: 90 }} bounces={false}>

        {/* ═══════════════════════════════════════════════
            LIGHT HEADER ZONE
        ═══════════════════════════════════════════════ */}
        <View style={st.headerZone}>
          {/* Top row */}
          <View style={st.topRow}>
            <View style={st.topLeft}>
              <TouchableOpacity style={st.profileCircle} onPress={() => setTab('Profile')}>
                <I name="user" size={26} color="#475569" />
              </TouchableOpacity>
              <View style={st.logoBadge}>
                <Logo />
              </View>
              <View>
                <Text style={st.brand}>Parkin<Text style={{ color: ACCENT }}>Today</Text></Text>
                <Text style={st.brandSub}>Smart Parking</Text>
              </View>
            </View>
            <View style={st.topRight}>
              <TouchableOpacity style={st.headerIcon} onPress={() => setShowSearch(true)}>
                <I name="search" size={22} color="#475569" />
              </TouchableOpacity>
              <TouchableOpacity style={st.headerIcon} onPress={() => setShowNotifications(true)}>
                {hasUnreadNotifications && <View style={st.redDot} />}
                <I name="bell" size={22} color="#475569" />
              </TouchableOpacity>
            </View>
          </View>

        </View>

        {/* ═══════════════════════════════════════════════
            SERVICES GRID
        ═══════════════════════════════════════════════ */}
        <View style={st.servicesWrap}>
          <Text style={st.secTitle}>Smart Services</Text>
          <View style={st.gridCard}>
            {services.map((s, i) => (
              <TouchableOpacity
                key={i}
                style={st.gridItem}
                activeOpacity={0.7}
                onPress={
                  i === 0
                    ? () => setFindParking(true)
                    : i === 4
                    ? () => setFindEV(true)
                    : undefined
                }
              >
                <View style={[st.gridIcon, { backgroundColor: s.bg }]}>
                  <I name={s.icon} size={22} color={s.fg} sw={1.7} />
                </View>
                <Text style={st.gridLabel}>{s.label}</Text>
              </TouchableOpacity>
            ))}
          </View>
        </View>

        {/* ═══════════════════════════════════════════════
            PROMOTIONAL BANNERS
        ═══════════════════════════════════════════════ */}
        <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 16, paddingTop: 4 }}>
          <View style={[st.promo, { backgroundColor: DARK }]}>
            <View style={{ flex: 1 }}>
              <Text style={st.promoTag}>LIMITED OFFER</Text>
              <Text style={st.promoTitle}>First Parking{'\n'}Session FREE</Text>
              <TouchableOpacity style={st.promoCta}>
                <Text style={st.promoCtaText}>Claim Now →</Text>
              </TouchableOpacity>
            </View>
            <View style={[st.promoCircle, { backgroundColor: 'rgba(0,180,216,0.12)' }]}>
              <I name="pin" size={34} color={ACCENT} sw={1.5} />
            </View>
          </View>

          <View style={[st.promo, { backgroundColor: '#1a2744' }]}>
            <View style={{ flex: 1 }}>
              <Text style={st.promoTag}>INVITE FRIENDS</Text>
              <Text style={st.promoTitle}>Refer & Earn{'\n'}₹100 Credits</Text>
              <TouchableOpacity style={st.promoCta}>
                <Text style={st.promoCtaText}>Share Now →</Text>
              </TouchableOpacity>
            </View>
            <View style={[st.promoCircle, { backgroundColor: 'rgba(16,185,129,0.12)' }]}>
              <I name="tag" size={34} color="#10b981" sw={1.5} />
            </View>
          </View>

          <View style={[st.promo, { backgroundColor: '#2d1b4e', marginRight: 20 }]}>
            <View style={{ flex: 1 }}>
              <Text style={st.promoTag}>PREMIUM</Text>
              <Text style={st.promoTitle}>Insurance{'\n'}Cover Plans</Text>
              <TouchableOpacity style={st.promoCta}>
                <Text style={st.promoCtaText}>Explore →</Text>
              </TouchableOpacity>
            </View>
            <View style={[st.promoCircle, { backgroundColor: 'rgba(168,85,247,0.12)' }]}>
              <I name="shield" size={34} color="#a855f7" sw={1.5} />
            </View>
          </View>
        </ScrollView>
        <View style={st.dots}>
          <View style={[st.dot, st.dotActive]} />
          <View style={st.dot} />
          <View style={st.dot} />
        </View>

        {/* ═══════════════════════════════════════════════
            QUICK ACTIONS
        ═══════════════════════════════════════════════ */}
        <View style={{ paddingHorizontal: 16, marginTop: 20 }}>
          <Text style={st.secTitle2}>Quick Actions</Text>

          <TouchableOpacity style={st.qCard} activeOpacity={0.7} onPress={() => setFindParking(true)}>
            <View style={[st.qIconBox, { backgroundColor: '#e0f7fa' }]}>
              <I name="pin" size={20} color="#00838f" />
            </View>
            <View style={{ flex: 1 }}>
              <Text style={st.qTitle}>Find Nearby Parking</Text>
              <Text style={st.qSub}>3 spots available within 500m</Text>
            </View>
            <I name="right" size={16} color={TEXT3} />
          </TouchableOpacity>

          <TouchableOpacity style={st.qCard} activeOpacity={0.7} onPress={() => setFindEV(true)}>
            <View style={[st.qIconBox, { backgroundColor: '#e3f2fd' }]}>
              <I name="bolt" size={20} color="#1565c0" />
            </View>
            <View style={{ flex: 1 }}>
              <Text style={st.qTitle}>EV Charging Stations</Text>
              <Text style={st.qSub}>2 stations within 1 km</Text>
            </View>
            <I name="right" size={16} color={TEXT3} />
          </TouchableOpacity>
        </View>

        {/* ═══════════════════════════════════════════════
            COMMUNITY
        ═══════════════════════════════════════════════ */}
        <View style={{ paddingHorizontal: 16, marginTop: 24 }}>
          <View style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', marginBottom: 12 }}>
            <Text style={st.secTitle2}>Latest on Community</Text>
            <TouchableOpacity><Text style={st.viewAll}>View All  ›</Text></TouchableOpacity>
          </View>

          <TouchableOpacity style={st.commCard}>
            <View style={st.commEmoji}><Text style={{ fontSize: 18 }}>💡</Text></View>
            <View style={{ flex: 1 }}>
              <Text style={st.commTitle}>5 tips to save on daily parking</Text>
              <Text style={st.commMeta}>2.4k readers  •  3 min read</Text>
            </View>
            <TouchableOpacity style={st.commBtn}><Text style={st.commBtnText}>See now</Text></TouchableOpacity>
          </TouchableOpacity>

          <TouchableOpacity style={st.commCard}>
            <View style={st.commEmoji}><Text style={{ fontSize: 18 }}>🚗</Text></View>
            <View style={{ flex: 1 }}>
              <Text style={st.commTitle}>New car plans? 5 lakh+ real reviews</Text>
              <Text style={st.commMeta}>1.8k readers  •  2 min read</Text>
            </View>
            <TouchableOpacity style={st.commBtn}><Text style={st.commBtnText}>See now</Text></TouchableOpacity>
          </TouchableOpacity>
        </View>

      </ScrollView>

      {/* ═══════════════════════════════════════════════
          BOTTOM NAV
      ═══════════════════════════════════════════════ */}
      <View style={st.nav}>
        {navItems.map(({ n, i: icon }) => {
          const active = tab === n;
          return (
            <TouchableOpacity key={n} style={st.navItem} onPress={() => setTab(n)}>
              {active && <View style={st.navBar} />}
              <I name={icon} size={21} color={active ? ACCENT : TEXT3} sw={active ? 2.2 : 1.7} />
              <Text style={[st.navText, active && st.navTextActive]}>{n}</Text>
            </TouchableOpacity>
          );
        })}
      </View>
    </View>
  );
}

// ── STYLES ──
const st = StyleSheet.create({
  root: { flex: 1, backgroundColor: BG },

  // ── Header zone (light top) ──
  headerZone: {
    backgroundColor: HEADER_BG,
    paddingTop: Platform.OS === 'android' ? StatusBar.currentHeight + 12 : 52,
    paddingBottom: 16,
    borderBottomLeftRadius: 24,
    borderBottomRightRadius: 24,
    borderBottomWidth: 1,
    borderBottomColor: 'rgba(0,180,216,0.1)',
  },
  topRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 16,
  },
  topLeft: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  profileCircle: {
    width: 44,
    height: 44,
    borderRadius: 22,
    borderWidth: 1,
    borderColor: 'rgba(0,180,216,0.15)',
    backgroundColor: '#ffffff',
    alignItems: 'center',
    justifyContent: 'center',
    elevation: 1,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 1 },
    shadowOpacity: 0.05,
    shadowRadius: 2,
  },
  logoBadge: {
    borderRadius: 11,
    overflow: 'hidden',
    borderWidth: 1.5,
    borderColor: 'rgba(0,180,216,0.4)',
  },
  brand: { fontSize: 18.5, fontWeight: '800', color: '#0f172a', letterSpacing: -0.4 },
  brandSub: { fontSize: 10.5, color: '#64748b', fontWeight: '600', marginTop: 0.5 },
  topRight: { flexDirection: 'row', gap: 8 },
  headerIcon: {
    width: 44,
    height: 44,
    borderRadius: 22,
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: '#ffffff',
    borderWidth: 1,
    borderColor: 'rgba(0,180,216,0.15)',
    elevation: 1,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 1 },
    shadowOpacity: 0.05,
    shadowRadius: 2,
  },
  redDot: {
    position: 'absolute', top: 10, right: 11, width: 8, height: 8,
    borderRadius: 4, backgroundColor: '#ef4444', zIndex: 1,
    borderWidth: 1.5, borderColor: '#ffffff',
  },


  // ── Services ──
  servicesWrap: { marginTop: 20, paddingHorizontal: 16 },
  secTitle: { fontSize: 16, fontWeight: '700', color: TEXT1, marginBottom: 12, paddingHorizontal: 4 },
  gridCard: {
    backgroundColor: CARD,
    borderRadius: 18,
    paddingVertical: 18,
    paddingHorizontal: 4,
    flexDirection: 'row',
    flexWrap: 'wrap',
    elevation: 2,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.05,
    shadowRadius: 8,
  },
  gridItem: { width: '25%', alignItems: 'center', marginBottom: 14 },
  gridIcon: {
    width: 50,
    height: 50,
    borderRadius: 15,
    alignItems: 'center',
    justifyContent: 'center',
  },
  gridLabel: { fontSize: 10.5, fontWeight: '600', color: TEXT1, textAlign: 'center', marginTop: 7, lineHeight: 14 },

  // ── Promos ──
  promo: {
    width: width * 0.76,
    borderRadius: 16,
    padding: 18,
    marginRight: 12,
    flexDirection: 'row',
    alignItems: 'center',
    height: 140,
  },
  promoTag: { fontSize: 9, fontWeight: '800', color: ACCENT, letterSpacing: 1.5, marginBottom: 6 },
  promoTitle: { color: '#fff', fontSize: 17, fontWeight: '800', lineHeight: 23 },
  promoCta: {
    marginTop: 10,
    backgroundColor: '#fff',
    paddingHorizontal: 14,
    paddingVertical: 7,
    borderRadius: 20,
    alignSelf: 'flex-start',
  },
  promoCtaText: { fontSize: 11, fontWeight: '700', color: TEXT1 },
  promoCircle: {
    width: 68,
    height: 68,
    borderRadius: 34,
    alignItems: 'center',
    justifyContent: 'center',
    marginLeft: 8,
  },
  dots: { flexDirection: 'row', justifyContent: 'center', gap: 5, marginTop: 14 },
  dot: { width: 7, height: 7, borderRadius: 4, backgroundColor: '#d1d5db' },
  dotActive: { backgroundColor: DARK, width: 18, borderRadius: 4 },

  // ── Quick Actions ──
  secTitle2: { fontSize: 15, fontWeight: '700', color: TEXT1, marginBottom: 12 },
  qCard: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    backgroundColor: CARD,
    borderRadius: 14,
    padding: 14,
    marginBottom: 10,
    elevation: 1,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 1 },
    shadowOpacity: 0.04,
    shadowRadius: 4,
  },
  qIconBox: { width: 42, height: 42, borderRadius: 12, alignItems: 'center', justifyContent: 'center' },
  qTitle: { fontSize: 13, fontWeight: '600', color: TEXT1 },
  qSub: { fontSize: 11, color: TEXT2, marginTop: 2 },
  viewAll: { fontSize: 12, fontWeight: '600', color: ACCENT },

  // ── Community ──
  commCard: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    backgroundColor: CARD,
    borderRadius: 14,
    padding: 13,
    marginBottom: 10,
    elevation: 1,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 1 },
    shadowOpacity: 0.04,
    shadowRadius: 4,
  },
  commEmoji: { width: 38, height: 38, borderRadius: 19, backgroundColor: '#f3f4f6', alignItems: 'center', justifyContent: 'center' },
  commTitle: { fontSize: 12.5, fontWeight: '600', color: TEXT1, lineHeight: 17 },
  commMeta: { fontSize: 10.5, color: TEXT3, marginTop: 3 },
  commBtn: { backgroundColor: '#f3f4f6', paddingHorizontal: 12, paddingVertical: 6, borderRadius: 8 },
  commBtnText: { fontSize: 11, fontWeight: '700', color: TEXT1 },

  // ── Bottom Nav ──
  nav: {
    position: 'absolute',
    bottom: 0, left: 0, right: 0,
    flexDirection: 'row',
    backgroundColor: CARD,
    borderTopWidth: 1,
    borderTopColor: '#e5e7eb',
    paddingTop: 6,
    paddingBottom: 18,
    elevation: 12,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: -3 },
    shadowOpacity: 0.08,
    shadowRadius: 8,
  },
  navItem: { flex: 1, alignItems: 'center', paddingVertical: 4, position: 'relative' },
  navBar: { position: 'absolute', top: -1, left: 16, right: 16, height: 3, backgroundColor: ACCENT, borderRadius: 2 },
  navText: { fontSize: 10, fontWeight: '600', color: TEXT3, marginTop: 4 },
  navTextActive: { color: ACCENT, fontWeight: '700' },

  // ── Profile Tab ──
  pHeader: {
    paddingHorizontal: 20,
    paddingTop: 20,
    paddingBottom: 12,
    backgroundColor: BG,
  },
  pTitle: {
    fontSize: 26,
    fontWeight: '800',
    color: TEXT1,
    letterSpacing: -0.4,
  },
  pCard: {
    marginHorizontal: 16,
    marginBottom: 16,
    backgroundColor: CARD,
    borderRadius: 18,
    paddingVertical: 4,
    elevation: 3,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.06,
    shadowRadius: 8,
  },
  pUserRow: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 16,
    paddingVertical: 14,
    gap: 12,
  },
  pAvatar: {
    width: 44,
    height: 44,
    borderRadius: 22,
    backgroundColor: '#e0f7fa',
    borderWidth: 2,
    borderColor: 'rgba(0,180,216,0.25)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  pUserName: {
    fontSize: 16,
    fontWeight: '700',
    color: TEXT1,
  },
  pUserPhone: {
    fontSize: 13,
    color: TEXT2,
    marginTop: 2,
  },
  pDivider: {
    height: 1,
    backgroundColor: '#f1f5f9',
    marginHorizontal: 16,
  },
  pRatingRow: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 16,
    paddingVertical: 14,
    gap: 10,
  },
  pRatingText: {
    flex: 1,
    fontSize: 14.5,
    fontWeight: '700',
    color: TEXT1,
  },
  pMenuCard: {
    marginHorizontal: 16,
    marginBottom: 16,
    backgroundColor: CARD,
    borderRadius: 18,
    paddingVertical: 4,
    elevation: 2,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 1 },
    shadowOpacity: 0.05,
    shadowRadius: 6,
  },
  pMenuItem: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 16,
    paddingVertical: 15,
    gap: 14,
  },
  pMenuIconBox: {
    width: 36,
    height: 36,
    borderRadius: 10,
    backgroundColor: '#f3f4f6',
    alignItems: 'center',
    justifyContent: 'center',
  },
  pMenuLabel: {
    fontSize: 14,
    fontWeight: '600',
    color: TEXT1,
  },
  pMenuSub: {
    fontSize: 11.5,
    color: ACCENT,
    fontWeight: '600',
    marginTop: 2,
  },
  pMenuDivider: {
    height: 1,
    backgroundColor: '#f1f5f9',
    marginLeft: 66,
  },
  pBanner: {
    marginHorizontal: 16,
    marginBottom: 16,
    backgroundColor: '#fffbeb',
    borderRadius: 18,
    padding: 18,
    flexDirection: 'row',
    alignItems: 'center',
    borderWidth: 1,
    borderColor: '#fde68a',
    elevation: 1,
    shadowColor: '#f59e0b',
    shadowOffset: { width: 0, height: 1 },
    shadowOpacity: 0.07,
    shadowRadius: 5,
  },
  pBannerTitle: {
    fontSize: 14,
    fontWeight: '700',
    color: '#92400e',
  },
  pBannerSub: {
    fontSize: 12,
    color: '#b45309',
    marginTop: 4,
    fontWeight: '500',
  },
  pBannerIcon: {
    marginLeft: 12,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
