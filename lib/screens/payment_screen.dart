import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/parking_models.dart';
import '../theme/app_theme.dart';

/// Payment screen shown after the user exits the parking lot.
/// Displays the actual parking duration and the total cost, then lets
/// the user pay via wallet or UPI.
class PaymentScreen extends StatefulWidget {
  final Booking booking;
  const PaymentScreen({super.key, required this.booking});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _method = 'wallet'; // 'wallet' | 'upi'
  bool _processing = false;

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final duration = booking.parkedDuration;
    final cost = booking.totalCost;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.card,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppTheme.text1),
        title: Text(
          'Payment',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.text1, letterSpacing: -0.4),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Success header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.green, const Color(0xFF0FA968)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.green.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 64, height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 36),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Parking Session Ended',
                    style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    booking.spot.name,
                    style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white.withOpacity(0.9)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Bill summary
            Text(
              'BILL SUMMARY',
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.text3, letterSpacing: 1.2),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: AppTheme.cardDecoration(radius: 20),
              child: Column(
                children: [
                  _BillRow(label: 'Parking Spot', value: booking.spot.name),
                  _BillRow(label: 'Rate', value: booking.spot.pricePerHour),
                  _BillRow(label: 'Parking Time', value: _formatDuration(duration)),
                  _BillRow(
                    label: 'Arrived',
                    value: booking.arrivedAt == null
                        ? '—'
                        : '${booking.arrivedAt!.hour.toString().padLeft(2, '0')}:${booking.arrivedAt!.minute.toString().padLeft(2, '0')}',
                  ),
                  _BillRow(
                    label: 'Exited',
                    value: booking.exitedAt == null
                        ? '—'
                        : '${booking.exitedAt!.hour.toString().padLeft(2, '0')}:${booking.exitedAt!.minute.toString().padLeft(2, '0')}',
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Amount', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.text1)),
                      Text(
                        '₹${cost.toStringAsFixed(2)}',
                        style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.accentDark),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Payment method
            Text(
              'PAYMENT METHOD',
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.text3, letterSpacing: 1.2),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: AppTheme.cardDecoration(radius: 20),
              child: Column(
                children: [
                  _MethodTile(
                    icon: Icons.account_balance_wallet_rounded,
                    title: 'ParkinToday Wallet',
                    subtitle: 'Balance: ₹480.00',
                    selected: _method == 'wallet',
                    onTap: () => setState(() => _method = 'wallet'),
                  ),
                  const Divider(height: 1, indent: 56),
                  _MethodTile(
                    icon: Icons.qr_code_2_rounded,
                    title: 'UPI',
                    subtitle: 'GPay · PhonePe · Paytm',
                    selected: _method == 'upi',
                    onTap: () => setState(() => _method = 'upi'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Pay button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _processing ? null : _pay,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _processing
                    ? const SizedBox(
                        width: 22, height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : Text(
                        'Pay ₹${cost.toStringAsFixed(2)}',
                        style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Secure payment · 100% protected',
                style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.text3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pay() async {
    setState(() => _processing = true);
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;
    setState(() => _processing = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment successful!', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
        backgroundColor: AppTheme.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );

    // Pop back to My Bookings
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

class _BillRow extends StatelessWidget {
  final String label;
  final String value;
  const _BillRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.text2)),
          Text(value, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.text1)),
        ],
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _MethodTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: selected ? AppTheme.accent.withOpacity(0.15) : AppTheme.bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: selected ? AppTheme.accentDark : AppTheme.text2, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.text1)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: AppTheme.text2)),
                ],
              ),
            ),
            Container(
              width: 22, height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppTheme.accentDark : AppTheme.border,
                  width: 2,
                ),
                color: selected ? AppTheme.accentDark : Colors.transparent,
              ),
              child: selected
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
