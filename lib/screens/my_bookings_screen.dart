import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/parking_models.dart';
import '../theme/app_theme.dart';
import '../widgets/arrival_countdown.dart';
import 'navigation_screen.dart';
import 'payment_screen.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final active = appState.activeBooking;
    final past = appState.bookings.where((b) => b != active).toList();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.card,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppTheme.text1),
        title: Text(
          'My Bookings',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.text1, letterSpacing: -0.4),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        children: [
          Text(
            'ACTIVE BOOKING',
            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.text3, letterSpacing: 1.2),
          ),
          const SizedBox(height: 12),
          if (active != null)
            _ActiveBookingCard(booking: active)
          else
            _EmptyState(icon: Icons.local_parking_outlined, label: 'No active booking'),

          const SizedBox(height: 32),

          Text(
            'HISTORY',
            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.text3, letterSpacing: 1.2),
          ),
          const SizedBox(height: 12),
          if (past.isEmpty)
            _EmptyState(icon: Icons.event_busy_rounded, label: 'No past bookings yet')
          else
            ...past.map((b) => _PastBookingTile(booking: b)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String label;
  const _EmptyState({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 40),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppTheme.card,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppTheme.border, width: 1.5),
    ),
    child: Column(
      children: [
        Icon(icon, size: 48, color: AppTheme.text3.withOpacity(0.5)),
        const SizedBox(height: 12),
        Text(label, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.text2)),
      ],
    ),
  );
}

class _ActiveBookingCard extends StatelessWidget {
  final Booking booking;
  const _ActiveBookingCard({required this.booking});

  String _statusLabel() {
    switch (booking.status) {
      case BookingStatus.awaitingArrival:
        return 'Awaiting Arrival';
      case BookingStatus.active:
        return 'In Progress';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }

  @override
  Widget build(BuildContext context) {
    final awaiting = booking.status == BookingStatus.awaitingArrival;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.accentDark, width: 2),
        boxShadow: [
          BoxShadow(color: AppTheme.accent.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: AppTheme.accent.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: const BoxDecoration(color: AppTheme.accentDark, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Text(_statusLabel(), style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.accentDark)),
                  ],
                ),
                Text('#${booking.id}', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.text2)),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(booking.spot.name, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.text1)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, size: 14, color: AppTheme.text3),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        booking.spot.address,
                        style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.text2),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(),
                ),

                Row(
                  children: [
                    Expanded(
                      child: _InfoCol(label: 'Rate', value: booking.spot.pricePerHour),
                    ),
                  ],
                ),

                if (booking.status == BookingStatus.active) ...[
                  const SizedBox(height: 16),
                  _ParkingTimer(booking: booking),
                ],

                if (awaiting) ...[
                  const SizedBox(height: 20),
                  ArrivalCountdown(booking: booking),
                ],

                const SizedBox(height: 20),

                if (awaiting) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NavigationScreen(booking: booking))),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentDark,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.navigation_rounded, size: 20),
                          const SizedBox(width: 8),
                          Text('Navigate', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: TextButton(
                      onPressed: () => context.read<AppState>().cancelBooking(booking),
                      style: TextButton.styleFrom(foregroundColor: AppTheme.red),
                      child: Text('Cancel Booking', style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ] else if (booking.status == BookingStatus.active) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<AppState>().completeBooking(booking);
                        Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentScreen(booking: booking)));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentDark,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.exit_to_app_rounded, size: 20),
                          const SizedBox(width: 8),
                          Text('Exit Parking & Pay', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentDark,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.qr_code_2_rounded, size: 24),
                          const SizedBox(width: 8),
                          Text('Show Entry Ticket', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _PastBookingTile extends StatelessWidget {
  final Booking booking;
  const _PastBookingTile({required this.booking});

  @override
  Widget build(BuildContext context) {
    final cancelled = booking.status == BookingStatus.cancelled;
    final tint = cancelled ? AppTheme.red : AppTheme.text2;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: tint.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(cancelled ? Icons.close_rounded : Icons.check_rounded, color: tint, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(booking.spot.name, style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppTheme.text1)),
                Text(
                  cancelled ? 'Cancelled — arrival window expired' : 'Completed',
                  style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.w600, color: tint),
                ),
                if (!cancelled && booking.status == BookingStatus.completed) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${_fmtDuration(booking.parkedDuration)} · ₹${booking.totalCost.toStringAsFixed(2)}',
                    style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.text2),
                  ),
                ],
              ],
            ),
          ),
          Text('#${booking.id}', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.text3)),
        ],
      ),
    );
  }
}

class _InfoCol extends StatelessWidget {
  final String label;
  final String value;

  const _InfoCol({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.text3)),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.text1)),
      ],
    );
  }
}

String _fmtDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h > 0) return '${h}h ${m}m';
  return '${m}m';
}

/// Live elapsed parking timer shown while the booking is active.
class _ParkingTimer extends StatefulWidget {
  final Booking booking;
  const _ParkingTimer({required this.booking});

  @override
  State<_ParkingTimer> createState() => _ParkingTimerState();
}

class _ParkingTimerState extends State<_ParkingTimer> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _fmt(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.booking.parkedDuration;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.green.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.green.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_rounded, color: AppTheme.green, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Parking Time', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.text2)),
                const SizedBox(height: 2),
                Text(
                  _fmt(d),
                  style: GoogleFonts.spaceMono(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.green, letterSpacing: 1),
                ),
              ],
            ),
          ),
          Text(
            '₹${widget.booking.totalCost.toStringAsFixed(2)}',
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.text1),
          ),
        ],
      ),
    );
  }
}
