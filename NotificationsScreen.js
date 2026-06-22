import React, { useState } from 'react';
import {
  View,
  Text,
  StyleSheet,
  TouchableOpacity,
  ScrollView,
  StatusBar,
  Dimensions,
} from 'react-native';
import Svg, { Path, Circle as SvgCircle } from 'react-native-svg';

const { width } = Dimensions.get('window');
const ACCENT = '#00b4d8';
const BG = '#eef2f5';
const CARD = '#ffffff';
const TEXT1 = '#111827';
const TEXT2 = '#6b7280';
const TEXT3 = '#9ca3af';

const INITIAL_NOTIFICATIONS = [
  {
    id: 1,
    type: 'parking',
    title: 'Booking Confirmed!',
    body: 'Slot A-12 is successfully reserved at City Square Parking. Navigating directions are ready.',
    time: '10 mins ago',
    unread: true,
  },
  {
    id: 2,
    type: 'charging',
    title: 'EV Charging Complete',
    body: '15.4 kWh has been added to your vehicle at Zeon Charging Hub. Receipt sent to mail.',
    time: '1 hr ago',
    unread: true,
  },
  {
    id: 3,
    type: 'wallet',
    title: 'Referral Bonus Credited',
    body: 'Congratulations! ₹50 has been credited to your ParkinToday Wallet for inviting Arjun.',
    time: 'Yesterday',
    unread: false,
  },
  {
    id: 4,
    type: 'promo',
    title: 'Weekend Offer Just For You!',
    body: 'Use code WEEKEND25 to get 25% off on your next parking slot booking. Valid till Sunday.',
    time: '2 days ago',
    unread: false,
  },
];

export default function NotificationsScreen({ onBack, onClearRedDot }) {
  const [notifications, setNotifications] = useState(INITIAL_NOTIFICATIONS);

  const markAllRead = () => {
    setNotifications(prev => prev.map(n => ({ ...n, unread: false })));
    onClearRedDot();
  };

  const toggleRead = (id) => {
    setNotifications(prev =>
      prev.map(n => (n.id === id ? { ...n, unread: !n.unread } : n))
    );
    // If no unread notifications remain, clear parent red dot
    const remainingUnread = notifications.filter(n => n.id !== id ? n.unread : !n.unread);
    if (remainingUnread.filter(n => n).length === 0) {
      onClearRedDot();
    }
  };

  const deleteNotification = (id) => {
    setNotifications(prev => prev.filter(n => n.id !== id));
  };

  const getIcon = (type) => {
    switch (type) {
      case 'parking':
        return (
          <View style={[st.iconCircle, { backgroundColor: '#e0f7fa' }]}>
            <Svg width={18} height={18} viewBox="0 0 24 24" fill="none">
              <Path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7z" stroke="#00838f" strokeWidth={2} fill="none" />
            </Svg>
          </View>
        );
      case 'charging':
        return (
          <View style={[st.iconCircle, { backgroundColor: '#e6fffa' }]}>
            <Svg width={18} height={18} viewBox="0 0 24 24" fill="none">
              <Path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z" stroke="#047857" strokeWidth={2} fill="none" />
            </Svg>
          </View>
        );
      case 'wallet':
        return (
          <View style={[st.iconCircle, { backgroundColor: '#fffbeb' }]}>
            <Svg width={18} height={18} viewBox="0 0 24 24" fill="none">
              <Path d="M12 22c5.523 0 10-4.477 10-10S17.523 2 12 2 2 6.477 2 12s4.477 10 10 10z" stroke="#b45309" strokeWidth={2} fill="none" />
              <Path d="M12 6v12M15 9H10.5a2.5 2.5 0 000 5h3a2.5 2.5 0 010 5H9" stroke="#b45309" strokeWidth={2} strokeLinecap="round" />
            </Svg>
          </View>
        );
      default:
        return (
          <View style={[st.iconCircle, { backgroundColor: '#ede7f6' }]}>
            <Svg width={18} height={18} viewBox="0 0 24 24" fill="none">
              <Path d="M20.59 13.41l-7.17 7.17a2 2 0 01-2.83 0L2 12V2h10l8.59 8.59a2 2 0 010 2.82z" stroke="#5e35b1" strokeWidth={2} fill="none" />
            </Svg>
          </View>
        );
    }
  };

  return (
    <View style={st.root}>
      <StatusBar barStyle="dark-content" backgroundColor={BG} />
      
      {/* ── Header ── */}
      <View style={st.header}>
        <TouchableOpacity style={st.backBtn} onPress={onBack}>
          <Svg width={20} height={20} viewBox="0 0 24 24" fill="none">
            <Path d="M19 12H5M12 5l-7 7 7 7" stroke={TEXT1} strokeWidth={2} strokeLinecap="round" strokeLinejoin="round" />
          </Svg>
        </TouchableOpacity>
        <Text style={st.headerTitle}>Notifications</Text>
        {notifications.some(n => n.unread) && (
          <TouchableOpacity onPress={markAllRead}>
            <Text style={st.readAllBtn}>Mark all read</Text>
          </TouchableOpacity>
        )}
      </View>

      {/* ── Content ── */}
      {notifications.length === 0 ? (
        <View style={st.emptyContainer}>
          <View style={st.emptyCircle}>
            <Svg width={40} height={40} viewBox="0 0 24 24" fill="none">
              <Path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9M13.73 21a2 2 0 01-3.46 0" stroke={TEXT3} strokeWidth={1.8} strokeLinecap="round" fill="none" />
            </Svg>
          </View>
          <Text style={st.emptyTitle}>All caught up!</Text>
          <Text style={st.emptySub}>You have no new notifications right now.</Text>
        </View>
      ) : (
        <ScrollView contentContainerStyle={st.list} showsVerticalScrollIndicator={false}>
          {notifications.map(n => (
            <TouchableOpacity
              key={n.id}
              style={[st.card, n.unread && st.cardUnread]}
              activeOpacity={0.9}
              onPress={() => toggleRead(n.id)}
            >
              <View style={st.cardHeader}>
                {getIcon(n.type)}
                <View style={{ flex: 1 }}>
                  <Text style={[st.cardTitle, n.unread && st.fontBold]}>{n.title}</Text>
                  <Text style={st.cardTime}>{n.time}</Text>
                </View>
                {n.unread && <View style={st.unreadDot} />}
                <TouchableOpacity style={st.deleteBtn} onPress={() => deleteNotification(n.id)}>
                  <Svg width={16} height={16} viewBox="0 0 24 24" fill="none">
                    <Path d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" stroke={TEXT3} strokeWidth={2} strokeLinecap="round" strokeLinejoin="round" />
                  </Svg>
                </TouchableOpacity>
              </View>
              <Text style={st.cardBody}>{n.body}</Text>
            </TouchableOpacity>
          ))}
        </ScrollView>
      )}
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
  headerTitle: {
    flex: 1,
    fontSize: 18,
    fontWeight: '800',
    color: TEXT1,
  },
  readAllBtn: {
    fontSize: 13,
    fontWeight: '700',
    color: ACCENT,
  },
  list: {
    padding: 16,
    gap: 12,
  },
  card: {
    backgroundColor: CARD,
    borderRadius: 16,
    padding: 16,
    elevation: 2,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.05,
    shadowRadius: 6,
    borderWidth: 1.5,
    borderColor: 'transparent',
  },
  cardUnread: {
    borderColor: '#e0f7fa',
    backgroundColor: '#fafefe',
  },
  cardHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    marginBottom: 8,
  },
  iconCircle: {
    width: 38,
    height: 38,
    borderRadius: 19,
    alignItems: 'center',
    justifyContent: 'center',
  },
  cardTitle: {
    fontSize: 14,
    fontWeight: '600',
    color: TEXT1,
  },
  fontBold: {
    fontWeight: '750',
  },
  cardTime: {
    fontSize: 11,
    color: TEXT2,
    marginTop: 1,
  },
  unreadDot: {
    width: 8,
    height: 8,
    borderRadius: 4,
    backgroundColor: ACCENT,
    marginRight: 4,
  },
  deleteBtn: {
    padding: 4,
  },
  cardBody: {
    fontSize: 13,
    color: TEXT2,
    lineHeight: 18,
    paddingLeft: 50,
  },
  emptyContainer: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    padding: 32,
  },
  emptyCircle: {
    width: 80,
    height: 80,
    borderRadius: 40,
    backgroundColor: '#e5e7eb',
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: 20,
  },
  emptyTitle: {
    fontSize: 18,
    fontWeight: '750',
    color: TEXT1,
  },
  emptySub: {
    fontSize: 13.5,
    color: TEXT2,
    textAlign: 'center',
    marginTop: 6,
    lineHeight: 20,
  },
});
