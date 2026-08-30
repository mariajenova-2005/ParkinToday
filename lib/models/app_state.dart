import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import 'parking_models.dart';

enum VehicleType { car, suv }

extension VehicleTypeExtension on VehicleType {
  String get label => this == VehicleType.car ? 'Car' : 'SUV';
  String get emoji => this == VehicleType.car ? '🚗' : '🚙';
  String get iconPath => this == VehicleType.car ? 'car' : 'suv';
}

class Vehicle {
  final String id;
  final String plate;
  final VehicleType type;
  final String model;
  final String? rcImagePath;
  final bool isDefault;

  const Vehicle({
    required this.id,
    required this.plate,
    required this.type,
    required this.model,
    this.rcImagePath,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'plate': plate,
    'type': type.index,
    'model': model,
    'rcImagePath': rcImagePath,
    'isDefault': isDefault,
  };

  factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
    id: json['id'],
    plate: json['plate'],
    type: VehicleType.values[json['type']],
    model: json['model'],
    rcImagePath: json['rcImagePath'],
    isDefault: json['isDefault'] ?? false,
  );

  Vehicle copyWith({
    String? id,
    String? plate,
    VehicleType? type,
    String? model,
    String? rcImagePath,
    bool? isDefault,
  }) =>
      Vehicle(
        id: id ?? this.id,
        plate: plate ?? this.plate,
        type: type ?? this.type,
        model: model ?? this.model,
        rcImagePath: rcImagePath ?? this.rcImagePath,
        isDefault: isDefault ?? this.isDefault,
      );
}

class UserProfile {
  final String name;
  final String phone;
  final List<Vehicle> vehicles;

  const UserProfile({
    required this.name,
    required this.phone,
    this.vehicles = const [],
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'vehicles': vehicles.map((v) => v.toJson()).toList(),
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'],
    phone: json['phone'],
    vehicles: (json['vehicles'] as List).map((v) => Vehicle.fromJson(v)).toList(),
  );

  UserProfile copyWith({String? name, String? phone, List<Vehicle>? vehicles}) =>
      UserProfile(name: name ?? this.name, phone: phone ?? this.phone, vehicles: vehicles ?? this.vehicles);

  Vehicle? get defaultVehicle => vehicles.isEmpty ? null : vehicles.firstWhere((v) => v.isDefault, orElse: () => vehicles.first);
}

class AppState extends ChangeNotifier {
  UserProfile? _user;
  int _navIndex = 0;
  bool _isLoggedIn = false;
  bool _isInitialized = false;
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  bool _useKmUnit = true;
  String _language = 'English';
  Position? _currentPosition;

  static const String _userKey = 'user_profile';
  static const String _themeKey = 'dark_mode';
  static const String _notifKey = 'notifications_enabled';
  static const String _unitKey = 'use_km_unit';
  static const String _langKey = 'app_language';

  static const List<String> supportedLanguages = ['English', 'Hindi', 'Tamil', 'Telugu', 'Kannada'];

  AppState() {
    _loadUser();
    determinePosition();
  }

  UserProfile? get user => _user;
  int get navIndex => _navIndex;
  bool get isLoggedIn => _isLoggedIn;
  bool get isInitialized => _isInitialized;
  bool get isDarkMode => _isDarkMode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get useKmUnit => _useKmUnit;
  String get language => _language;
  Position? get currentPosition => _currentPosition;

  void toggleDarkMode(bool val) {
    _isDarkMode = val;
    SharedPreferences.getInstance().then((prefs) => prefs.setBool(_themeKey, val));
    notifyListeners();
  }

  void toggleNotifications(bool val) {
    _notificationsEnabled = val;
    SharedPreferences.getInstance().then((prefs) => prefs.setBool(_notifKey, val));
    notifyListeners();
  }

  void setUseKmUnit(bool val) {
    _useKmUnit = val;
    SharedPreferences.getInstance().then((prefs) => prefs.setBool(_unitKey, val));
    notifyListeners();
  }

  void setLanguage(String lang) {
    _language = lang;
    SharedPreferences.getInstance().then((prefs) => prefs.setString(_langKey, lang));
    notifyListeners();
  }

  /// Clears non-essential cached data. Keeps the user's profile,
  /// vehicles and preferences intact.
  Future<double> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith('cache_'));
    for (final k in keys) {
      await prefs.remove(k);
    }
    return 4.8; // Simulated MB freed, since there is no real disk cache yet.
  }

  /// Permanently deletes the account: profile, vehicles and all
  /// locally stored preferences.
  Future<void> deleteAccount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _user = null;
    _isLoggedIn = false;
    _navIndex = 0;
    _isDarkMode = false;
    _notificationsEnabled = true;
    _useKmUnit = true;
    _language = 'English';
    for (final t in _arrivalWatchers.values) {
      t.cancel();
    }
    _arrivalWatchers.clear();
    _bookings.clear();
    notifyListeners();
  }

  // ── Bookings (no upfront duration — 30-minute arrival window) ──
  static const Duration arrivalWindow = Duration(minutes: 30);
  static const double _arrivalRadiusMeters = 60;

  final List<Booking> _bookings = [];
  final Map<String, Timer> _arrivalWatchers = {};

  List<Booking> get bookings => List.unmodifiable(_bookings);

  /// The booking currently awaiting arrival or in progress, if any.
  Booking? get activeBooking {
    for (final b in _bookings) {
      if (b.status == BookingStatus.awaitingArrival || b.status == BookingStatus.active) return b;
    }
    return null;
  }

  /// Creates a booking immediately — no hourly duration is collected.
  /// The user has [arrivalWindow] to reach the lot or it auto-cancels.
  Booking createBooking(ParkingSpot spot) {
    final now = DateTime.now();
    final vehicle = user?.defaultVehicle;
    final booking = Booking(
      id: 'BK${now.millisecondsSinceEpoch % 100000}',
      spot: spot,
      vehicleModel: vehicle?.model,
      vehiclePlate: vehicle?.plate,
      bookedAt: now,
      arriveBy: now.add(arrivalWindow),
    );
    _bookings.insert(0, booking);
    notifyListeners();

    _armAutoCancel(booking);
    _armArrivalWatch(booking);
    return booking;
  }

  void _armAutoCancel(Booking booking) {
    Future.delayed(arrivalWindow, () {
      if (booking.status == BookingStatus.awaitingArrival) {
        booking.status = BookingStatus.cancelled;
        _arrivalWatchers.remove(booking.id)?.cancel();
        notifyListeners();
      }
    });
  }

  /// Polls the device's live location every 20s and marks the booking
  /// "active" once the user is within range of the parking lot.
  void _armArrivalWatch(Booking booking) {
    _arrivalWatchers[booking.id]?.cancel();
    _arrivalWatchers[booking.id] = Timer.periodic(const Duration(seconds: 20), (timer) async {
      if (booking.status != BookingStatus.awaitingArrival) {
        timer.cancel();
        _arrivalWatchers.remove(booking.id);
        return;
      }
      try {
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 8),
        );
        final meters = Geolocator.distanceBetween(
          pos.latitude, pos.longitude,
          booking.spot.coords.latitude, booking.spot.coords.longitude,
        );
        if (meters <= _arrivalRadiusMeters) {
          markArrived(booking);
        }
      } catch (_) {
        // Transient GPS error — keep polling until the window closes.
      }
    });
  }

  /// Marks a booking as arrived — called automatically by the geofence
  /// watch, or manually (e.g. a "I've Arrived" action) as a fallback.
  void markArrived(Booking booking) {
    if (booking.status != BookingStatus.awaitingArrival) return;
    booking.status = BookingStatus.active;
    booking.arrivedAt = DateTime.now();
    _arrivalWatchers.remove(booking.id)?.cancel();
    notifyListeners();
  }

  void cancelBooking(Booking booking) {
    if (booking.status == BookingStatus.cancelled || booking.status == BookingStatus.completed) return;
    booking.status = BookingStatus.cancelled;
    _arrivalWatchers.remove(booking.id)?.cancel();
    notifyListeners();
  }

  void completeBooking(Booking booking) {
    if (booking.status != BookingStatus.active) return;
    booking.status = BookingStatus.completed;
    notifyListeners();
  }

  Future<void> determinePosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      
      if (permission == LocationPermission.deniedForever) return;

      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5),
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error getting location: $e');
    }
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      try {
        _user = UserProfile.fromJson(jsonDecode(userJson));
        _isLoggedIn = true;
      } catch (e) {
        debugPrint('Error loading user: $e');
      }
    }
    _isDarkMode = prefs.getBool(_themeKey) ?? false;
    _notificationsEnabled = prefs.getBool(_notifKey) ?? true;
    _useKmUnit = prefs.getBool(_unitKey) ?? true;
    _language = prefs.getString(_langKey) ?? 'English';
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _saveUser() async {
    final prefs = await SharedPreferences.getInstance();
    if (_user != null) {
      await prefs.setString(_userKey, jsonEncode(_user!.toJson()));
    } else {
      await prefs.remove(_userKey);
    }
  }

  void setNavIndex(int i) {
    _navIndex = i;
    notifyListeners();
  }

  void login(String phone, {String name = 'User'}) {
    final existingVehicle = Vehicle(
      id: '1',
      plate: 'TN09CD1234',
      type: VehicleType.car,
      model: 'Hyundai Creta',
      isDefault: true,
    );
    _user = UserProfile(name: name, phone: phone, vehicles: [existingVehicle]);
    _isLoggedIn = true;
    _saveUser();
    notifyListeners();
  }

  void registerUser({
    required String name,
    required String phone,
    required String plate,
    required VehicleType vehicleType,
    required String model,
    String? rcImagePath,
  }) {
    final vehicle = Vehicle(
      id: '1',
      plate: plate,
      type: vehicleType,
      model: model,
      rcImagePath: rcImagePath,
      isDefault: true,
    );
    _user = UserProfile(name: name, phone: phone, vehicles: [vehicle]);
    _isLoggedIn = true;
    _saveUser();
    notifyListeners();
  }

  void addVehicle(Vehicle v) {
    if (_user == null) return;
    final updated = List<Vehicle>.from(_user!.vehicles);
    if (v.isDefault) {
      for (int i = 0; i < updated.length; i++) {
        updated[i] = updated[i].copyWith(isDefault: false);
      }
    }
    updated.add(v);
    _user = _user!.copyWith(vehicles: updated);
    _saveUser();
    notifyListeners();
  }

  void setDefaultVehicle(String vehicleId) {
    if (_user == null) return;
    final updated = _user!.vehicles.map((v) => v.copyWith(isDefault: v.id == vehicleId)).toList();
    _user = _user!.copyWith(vehicles: updated);
    _saveUser();
    notifyListeners();
  }

  void removeVehicle(String vehicleId) {
    if (_user == null) return;
    final updated = _user!.vehicles.where((v) => v.id != vehicleId).toList();
    if (updated.isNotEmpty && !updated.any((v) => v.isDefault)) {
      updated[0] = updated[0].copyWith(isDefault: true);
    }
    _user = _user!.copyWith(vehicles: updated);
    _saveUser();
    notifyListeners();
  }

  void logout() {
    _user = null;
    _isLoggedIn = false;
    _navIndex = 0;
    _saveUser();
    notifyListeners();
  }
}
