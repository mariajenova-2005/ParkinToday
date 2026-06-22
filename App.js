import React, { useState, useEffect, useRef } from 'react';
import {
  StyleSheet, View, Text, Animated, Dimensions, Image, Easing,
} from 'react-native';
import { SafeAreaProvider, SafeAreaView } from 'react-native-safe-area-context';
import Svg, { Path, Circle, Defs, LinearGradient, Stop } from 'react-native-svg';
import ParkinDashboard from './ParkinDashboard';
import AuthScreen from './AuthScreen';
import ProfileDetailsScreen from './ProfileDetailsScreen';
import ReviewDetailsScreen from './ReviewDetailsScreen';
import "./global.css";

const { width, height } = Dimensions.get('window');
const CYAN = '#00b4d8';
const NAVY = '#0a1628';

// ── Animated SVG wrappers ──
const AnimatedPath = Animated.createAnimatedComponent(Path);

// ── SPLASH SCREEN ──
function SplashScreen({ onFinish }) {
  // Phase 1 values
  const pinTranslateY = useRef(new Animated.Value(-400)).current;
  const p1StrokeOffset = useRef(new Animated.Value(156)).current;
  const p2StrokeOffset = useRef(new Animated.Value(220)).current;
  const p3StrokeOffset = useRef(new Animated.Value(290)).current;

  // Phase 2 values
  const logoScale = useRef(new Animated.Value(1)).current;
  const logoTranslateY = useRef(new Animated.Value(0)).current;
  const textTranslateY = useRef(new Animated.Value(40)).current;
  const textOpacity = useRef(new Animated.Value(0)).current;
  const dotScale = useRef(new Animated.Value(0)).current;
  const dotOpacity = useRef(new Animated.Value(0)).current;

  // Phase 3 values
  const exitScale = useRef(new Animated.Value(1)).current;
  const exitOpacity = useRef(new Animated.Value(1)).current;

  useEffect(() => {
    // Phase 1: The Build-Up (0.0s – 1.2s)
    // 1. The Map Pin drops down with bouncy effect (0.0s - 0.5s)
    Animated.spring(pinTranslateY, {
      toValue: 0,
      tension: 60,
      friction: 5.5,
      useNativeDriver: true,
    }).start();

    // 2. The Fingerprint Lines draw themselves sequentially outward (0.5s - 1.2s)
    Animated.sequence([
      Animated.delay(500),
      Animated.parallel([
        Animated.timing(p1StrokeOffset, {
          toValue: 0,
          duration: 350,
          easing: Easing.out(Easing.quad),
          useNativeDriver: false, // SVG stroke offset does not support native driver
        }),
        Animated.sequence([
          Animated.delay(150),
          Animated.timing(p2StrokeOffset, {
            toValue: 0,
            duration: 350,
            easing: Easing.out(Easing.quad),
            useNativeDriver: false,
          }),
        ]),
        Animated.sequence([
          Animated.delay(300),
          Animated.timing(p3StrokeOffset, {
            toValue: 0,
            duration: 350,
            easing: Easing.out(Easing.quad),
            useNativeDriver: false,
          }),
        ]),
      ]),
    ]).start();

    // Phase 2: The Text Reveal (1.2s – 2.0s)
    Animated.sequence([
      Animated.delay(1200),
      Animated.parallel([
        // Logo scales down and slides up
        Animated.timing(logoScale, {
          toValue: 0.85,
          duration: 500,
          easing: Easing.inOut(Easing.ease),
          useNativeDriver: true,
        }),
        Animated.timing(logoTranslateY, {
          toValue: -25,
          duration: 500,
          easing: Easing.inOut(Easing.ease),
          useNativeDriver: true,
        }),
        // Text reveals (translateY slide up and opacity fade)
        Animated.timing(textTranslateY, {
          toValue: 0,
          duration: 500,
          easing: Easing.out(Easing.quad),
          useNativeDriver: true,
        }),
        Animated.timing(textOpacity, {
          toValue: 1,
          duration: 500,
          useNativeDriver: true,
        }),
        // Dots pulse once
        Animated.sequence([
          Animated.parallel([
            Animated.timing(dotScale, { toValue: 1, duration: 250, useNativeDriver: true }),
            Animated.timing(dotOpacity, { toValue: 1, duration: 250, useNativeDriver: true }),
          ]),
          Animated.timing(dotScale, { toValue: 1.3, duration: 200, useNativeDriver: true }),
          Animated.timing(dotScale, { toValue: 1.0, duration: 200, useNativeDriver: true }),
        ]),
      ]),
    ]).start();

    // Phase 3: Transition to App (2.0s – 2.5s)
    setTimeout(() => {
      Animated.parallel([
        Animated.timing(exitScale, {
          toValue: 1.1,
          duration: 500,
          easing: Easing.out(Easing.cubic),
          useNativeDriver: true,
        }),
        Animated.timing(exitOpacity, {
          toValue: 0,
          duration: 500,
          easing: Easing.out(Easing.cubic),
          useNativeDriver: true,
        }),
      ]).start(() => {
        onFinish();
      });
    }, 2000);
  }, []);

  return (
    <Animated.View style={[
      ss.splash,
      { opacity: exitOpacity, transform: [{ scale: exitScale }] }
    ]}>
      <View style={ss.centerCol}>
        {/* Animated Logo Container */}
        <Animated.View style={[
          ss.logoWrap,
          {
            transform: [
              { scale: logoScale },
              { translateY: logoTranslateY }
            ]
          }
        ]}>
          <Svg width={150} height={150} viewBox="0 0 200 200" fill="none">
            {/* The Fingerprint Lines forming the P (replicated exactly from logo.jpg) */}
            {/* Path 1 (Innermost) */}
            <AnimatedPath
              d="M 90 145 L 90 75 A 15 15 0 1 1 105 90 L 90 90"
              stroke="#00b4d8"
              strokeWidth={6.5}
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeDasharray={[156, 156]}
              strokeDashoffset={p1StrokeOffset}
            />

            {/* Path 2 (Middle) */}
            <AnimatedPath
              d="M 75 135 L 75 75 A 30 30 0 1 1 115 102"
              stroke="#00b4d8"
              strokeWidth={6.5}
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeDasharray={[220, 220]}
              strokeDashoffset={p2StrokeOffset}
            />

            {/* Path 3 (Outermost) */}
            <AnimatedPath
              d="M 105 160 A 45 45 0 0 1 60 115 L 60 75 A 45 45 0 1 1 125 110"
              stroke="#00b4d8"
              strokeWidth={6.5}
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeDasharray={[290, 290]}
              strokeDashoffset={p3StrokeOffset}
            />
          </Svg>

          {/* Map Pin: absolute positioning matching logo.jpg layout and rotation */}
          <Animated.View style={[
            ss.mapPinContainer,
            {
              transform: [
                { translateY: pinTranslateY },
                { rotate: '-18deg' }
              ]
            }
          ]}>
            <Svg width={28} height={28} viewBox="0 0 24 24" fill="none">
              <Path
                d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7z"
                fill="#00b4d8"
              />
              <Circle cx="12" cy="9" r="3.5" fill="#222A30" />
            </Svg>
          </Animated.View>

          {/* Pulsing Loading Indicators (Three horizontal dashes matching logo.jpg) */}
          <Animated.View style={[ss.loadingDash, { left: 114, top: 85, width: 8, height: 3, opacity: dotOpacity, transform: [{ scale: dotScale }] }]} />
          <Animated.View style={[ss.loadingDash, { left: 115, top: 92, width: 6, height: 3, opacity: dotOpacity, transform: [{ scale: dotScale }] }]} />
          <Animated.View style={[ss.loadingDash, { left: 124, top: 92, width: 6, height: 3, opacity: dotOpacity, transform: [{ scale: dotScale }] }]} />

          {/* Brand Text Mask Container, nested inside logoWrap for precise alignment */}
          <Animated.View style={[
            ss.textRevealContainer,
            {
              opacity: textOpacity,
            }
          ]}>
            <Animated.View style={{
              transform: [{ translateY: textTranslateY }]
            }}>
              <Text numberOfLines={1} style={ss.brandText}>
                ParkIn<Text style={ss.brandAccent}>Today</Text>
              </Text>
            </Animated.View>
          </Animated.View>
        </Animated.View>
      </View>
    </Animated.View>
  );
}

// ── MAIN APP ──
export default function App() {
  // 'splash' -> 'auth' -> 'profile' -> 'review' -> 'dashboard'
  const [stage, setStage] = useState('splash');
  const [profileDetails, setProfileDetails] = useState(null);
  const [userPhone, setUserPhone] = useState('6379474664');

  if (stage === 'splash') {
    return <SplashScreen onFinish={() => setStage('auth')} />;
  }

  if (stage === 'auth') {
    return (
      <SafeAreaProvider>
        <SafeAreaView style={{ flex: 1, backgroundColor: '#eef2f5' }}>
          <AuthScreen
            onAuthenticated={(mode, phone) => {
              if (phone) setUserPhone(phone);
              if (mode === 'register') {
                setStage('profile');
              } else {
                setStage('dashboard');
              }
            }}
          />
        </SafeAreaView>
      </SafeAreaProvider>
    );
  }

  if (stage === 'profile') {
    return (
      <SafeAreaProvider>
        <SafeAreaView style={{ flex: 1, backgroundColor: '#eef2f5' }}>
          <ProfileDetailsScreen
            onContinue={(details) => {
              setProfileDetails(details);
              setStage('review');
            }}
          />
        </SafeAreaView>
      </SafeAreaProvider>
    );
  }

  if (stage === 'review') {
    return (
      <SafeAreaProvider>
        <SafeAreaView style={{ flex: 1, backgroundColor: '#eef2f5' }}>
          <ReviewDetailsScreen
            details={profileDetails}
            onEdit={() => setStage('profile')}
            onConfirm={() => setStage('dashboard')}
          />
        </SafeAreaView>
      </SafeAreaProvider>
    );
  }

  const userData = {
    name: profileDetails?.name || 'Jose',
    phone: profileDetails?.phone || userPhone,
    ...profileDetails,
  };

  return (
    <SafeAreaProvider>
      <SafeAreaView style={{ flex: 1, backgroundColor: '#f0fbff' }}>
        <ParkinDashboard user={userData} />
      </SafeAreaView>
    </SafeAreaProvider>
  );
}

// ── STYLES ──
const ss = StyleSheet.create({
  splash: {
    flex: 1,
    backgroundColor: '#222A30', // Exact matte slate background matching logo.jpg
    alignItems: 'center',
    justifyContent: 'center',
  },
  centerCol: {
    flexDirection: 'column',
    alignItems: 'center',
    justifyContent: 'center',
  },
  logoWrap: {
    width: 150,
    height: 150,
    position: 'relative',
    alignItems: 'center',
    justifyContent: 'center',
    // Premium 3D-bevel shadow and cyan glow to make the logo pop
    shadowColor: '#00b4d8',
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.25,
    shadowRadius: 12,
    elevation: 6,
  },
  mapPinContainer: {
    position: 'absolute',
    left: 88,
    top: 82,
  },
  loadingDash: {
    position: 'absolute',
    height: 3,
    borderRadius: 1.5,
    backgroundColor: '#00b4d8',
  },
  textRevealContainer: {
    position: 'absolute',
    top: 155, // 155 is just below the logo loop
    left: -50, // centers the 250px container relative to 150px logoWrap
    width: 250,
    height: 50,
    overflow: 'hidden',
    justifyContent: 'center',
    alignItems: 'center',
  },
  brandText: {
    fontSize: 32,
    fontWeight: '900',
    color: '#ffffff',
    textAlign: 'center',
    letterSpacing: -0.5,
  },
  brandAccent: {
    color: '#00b4d8',
  },
});
