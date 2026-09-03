enum SpotType { open, covered }
enum SpotStatus { available, limited, full }

/// Lifecycle of a booking under the 30-minute arrival window policy:
/// awaitingArrival -> active (user reached the lot in time)
///                 -> cancelled (30 min elapsed with no arrival)
/// active -> completed (user has left / session closed)
enum BookingStatus { awaitingArrival, active, completed, cancelled }

class LatLng {
  final double latitude;
  final double longitude;
  const LatLng(this.latitude, this.longitude);
}

class ParkingSpot {
  final int id;
  final String name;
  final String address;
  final String distance;
  final int available;
  final int total;
  final String pricePerHour;
  final SpotType type;
  final LatLng coords;

  const ParkingSpot({
    required this.id,
    required this.name,
    required this.address,
    required this.distance,
    required this.available,
    required this.total,
    required this.pricePerHour,
    required this.type,
    required this.coords,
  });

  SpotStatus get status {
    if (available == 0) return SpotStatus.full;
    if (available <= 3) return SpotStatus.limited;
    return SpotStatus.available;
  }

  double get priceNum =>
      double.tryParse(pricePerHour.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0;
}

/// A confirmed parking booking. Booking no longer requires picking an
/// hourly duration up front — the user is billed on actual usage later.
/// Instead, every booking carries a hard 30-minute arrival window: if the
/// user doesn't reach the lot in time, [AppState] auto-cancels it.
class Booking {
  final String id;
  final ParkingSpot spot;
  final DateTime bookedAt;
  final DateTime arriveBy; // bookedAt + 30 minutes
  BookingStatus status;
  DateTime? arrivedAt;
  DateTime? exitedAt;

  Booking({
    required this.id,
    required this.spot,
    required this.bookedAt,
    required this.arriveBy,
    this.status = BookingStatus.awaitingArrival,
    this.arrivedAt,
    this.exitedAt,
  });

  Duration get timeRemaining {
    final d = arriveBy.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  bool get isAwaitingArrival => status == BookingStatus.awaitingArrival;

  /// Actual time parked (from arrival to exit). Zero if not yet exited.
  Duration get parkedDuration {
    if (arrivedAt == null) return Duration.zero;
    final end = exitedAt ?? DateTime.now();
    final d = end.difference(arrivedAt!);
    return d.isNegative ? Duration.zero : d;
  }

  /// Total cost based on actual parking time at the spot's hourly rate.
  double get totalCost {
    final hours = parkedDuration.inMinutes / 60.0;
    return (spot.priceNum * hours).clamp(0, double.infinity);
  }
}

// ── Mock data ──
const _base = LatLng(13.060422, 80.249583);

final List<ParkingSpot> mockParkingSpots = [
  ParkingSpot(id: 1, name: 'Valluvar Kottam Parking', address: 'Nungambakkam, Chennai', distance: '120 m', available: 8, total: 20, pricePerHour: '₹20/hr', type: SpotType.open, coords: LatLng(_base.latitude + 0.0011, _base.longitude + 0.0008)),
  ParkingSpot(id: 2, name: 'Khader Nawaz Khan Rd', address: 'Khadar Nawaz Khan Rd, Nungambakkam', distance: '340 m', available: 3, total: 50, pricePerHour: '₹30/hr', type: SpotType.covered, coords: LatLng(_base.latitude - 0.0012, _base.longitude + 0.0021)),
  ParkingSpot(id: 3, name: 'Taj Coromandel Parking', address: 'Nungambakkam High Rd', distance: '510 m', available: 0, total: 40, pricePerHour: '₹25/hr', type: SpotType.covered, coords: LatLng(_base.latitude + 0.0025, _base.longitude - 0.0015)),
  ParkingSpot(id: 4, name: 'Sterling Road Junction', address: 'Sterling Rd, Nungambakkam', distance: '780 m', available: 15, total: 60, pricePerHour: '₹15/hr', type: SpotType.open, coords: LatLng(_base.latitude - 0.0030, _base.longitude - 0.0010)),
  ParkingSpot(id: 5, name: 'Ispahani Centre Basement', address: 'Nungambakkam High Rd', distance: '950 m', available: 2, total: 30, pricePerHour: '₹40/hr', type: SpotType.covered, coords: LatLng(_base.latitude + 0.0040, _base.longitude + 0.0025)),
];
