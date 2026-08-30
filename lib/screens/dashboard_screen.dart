import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../theme/app_theme.dart';
import 'find_parking_screen.dart';
import 'parking_history_screen.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';
import 'wallet_screen.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as ll;

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PageController _carouselCtrl = PageController();
  int _carouselIndex = 0;
  Timer? _carouselTimer;

  @override
  void initState() {
    super.initState();
    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_carouselCtrl.hasClients) {
        final next = (_carouselIndex + 1) % 3;
        _carouselCtrl.animateToPage(
          next,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _carouselCtrl.dispose();
    super.dispose();
  }

  void _goto(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().user;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good Morning' : hour < 17 ? 'Good Afternoon' : 'Good Evening';

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Premium App Bar & Greeting Header ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    // Location selection & Logo representation
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.near_me_rounded, color: AppTheme.accentDark, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                'Nungambakkam, Chennai',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.text1,
                                ),
                              ),
                              const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.text2, size: 16),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '$greeting, ${user?.name.split(' ').first ?? 'Jose'} 👋',
                            style: GoogleFonts.inter(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.text1,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Notification Button
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppTheme.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.border, width: 1.5),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(Icons.notifications_none_rounded, color: AppTheme.text1, size: 20),
                            Positioned(
                              top: 11,
                              right: 12,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppTheme.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Profile Avatar
                    GestureDetector(
                      onTap: () => _goto(const ProfileScreen()),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppTheme.accent,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.accentLight, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.accentDark.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            (user?.name.isNotEmpty == true) ? user!.name[0].toUpperCase() : 'J',
                            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.text1),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Large Smart Search Bar ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: InkWell(
                  onTap: () => _goto(const FindParkingScreen()),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: AppTheme.cardDecoration(radius: 20),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded, color: AppTheme.accentDark, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Search Parking Locations',
                                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.text1),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Find spots near your current location',
                                style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: AppTheme.text2),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          height: 28,
                          width: 1,
                          color: AppTheme.border,
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.mic_none_rounded, color: AppTheme.text2, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── Hero Auto-Scroll Carousel ──
            SliverToBoxAdapter(
              child: Column(
                children: [
                  SizedBox(
                    height: 140,
                    child: PageView(
                      controller: _carouselCtrl,
                      onPageChanged: (i) => setState(() => _carouselIndex = i),
                      children: [
                        _buildCarouselCard(
                          title: 'GET 30% DISCOUNT',
                          desc: 'Save on your first parking reservation',
                          code: 'PARK30',
                          color1: const Color(0xFF0F1720),
                          color2: const Color(0xFF1E293B),
                          accentColor: AppTheme.accent,
                        ),
                        _buildCarouselCard(
                          title: 'SECURE YOUR SPOT',
                          desc: 'Reserve premium parking spots in advance',
                          code: 'BOOK NOW',
                          color1: const Color(0xFF0EA5E9),
                          color2: const Color(0xFF0369A1),
                          accentColor: Colors.white,
                        ),
                        _buildCarouselCard(
                          title: 'BOOKING HISTORY',
                          desc: 'Track your parking usage and receipts easily',
                          code: 'VIEW NOW',
                          color1: const Color(0xFFD97706),
                          color2: const Color(0xFFB45309),
                          accentColor: Colors.white,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Animated Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      final active = i == _carouselIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active ? AppTheme.accentDark : AppTheme.border,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),



            // ── Services Section ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text(
                  'All Services',
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.text1, letterSpacing: -0.2),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.95,
                  children: [
                    _buildServiceItem(
                      icon: Icons.directions_car_filled_rounded,
                      label: 'Parking',
                      gradient: const [AppTheme.accentLight, AppTheme.accentDark],
                      onTap: () => _goto(const FindParkingScreen()),
                    ),
                    _buildServiceItem(
                      icon: Icons.account_balance_wallet_rounded,
                      label: 'Wallet',
                      gradient: const [Color(0xFF34D6E4), Color(0xFF0EA5E9)],
                      onTap: () => _goto(const WalletScreen()),
                    ),
                    _buildServiceItem(
                      icon: Icons.receipt_long_rounded,
                      label: 'History',
                      gradient: const [Color(0xFFFFC864), Color(0xFFD97706)],
                      onTap: () => _goto(const ParkingHistoryScreen()),
                    ),
                  ],
                ),
              ),
            ),

            // ── My Vehicle Card ──
            if (user?.defaultVehicle != null) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Vehicle',
                        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.text1, letterSpacing: -0.2),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: AppTheme.cardDecoration(),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: AppTheme.parkingBg,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Center(
                                    child: Text(
                                      user!.defaultVehicle!.type.emoji,
                                      style: const TextStyle(fontSize: 22),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user.defaultVehicle!.model,
                                        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.text1),
                                      ),
                                      const SizedBox(height: 2),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppTheme.bg,
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: AppTheme.border),
                                            ),
                                            child: Text(
                                              user.defaultVehicle!.plate,
                                              style: GoogleFonts.spaceMono(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.text1),
                                            ),
                                          ),
                                          Text(
                                            'Petrol · FASTag Active',
                                            style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.text2),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                InkWell(
                                  onTap: () => _goto(const ProfileScreen()),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.bg,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'Edit',
                                      style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.text1),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const Divider(),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: _buildReminders(title: 'Insurance', desc: 'Expires in 42 days', icon: Icons.shield_rounded),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildReminders(title: 'PUC Renewal', desc: 'Due next week', icon: Icons.eco_rounded),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            // ── Wallet ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: InkWell(
                  onTap: () => _goto(const WalletScreen()),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: AppTheme.cardDecoration(),
                    child: Row(
                      children: [
                        _buildElevatedIconBadge(
                          icon: Icons.account_balance_wallet_rounded,
                          gradient: const [Color(0xFF34D6E4), Color(0xFF0EA5E9)],
                          size: 48,
                          iconSize: 22,
                          radius: 15,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Wallet Balance',
                                style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.text2),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '₹480.00',
                                style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.text1),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppTheme.accent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Recharge',
                            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.text1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),



            // ── Recent Activity / Bookings ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Row(
                  children: [
                    Text(
                      'Recent Activity',
                      style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.text1, letterSpacing: -0.2),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => _goto(const ParkingHistoryScreen()),
                      child: Text(
                        'See all',
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.accentDark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = _recentItems[index];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: _buildRecentItemCard(item),
                  );
                },
                childCount: _recentItems.length,
              ),
            ),



            const SliverToBoxAdapter(child: SizedBox(height: 110)),
          ],
        ),
      ),
    );
  }

  Widget _buildCarouselCard({
    required String title,
    required String desc,
    required String code,
    required Color color1,
    required Color color2,
    required Color accentColor,
  }) =>
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color1, color2], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(24),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: -30,
              bottom: -30,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: accentColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                title,
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: accentColor,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              desc,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.4,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              'Use Code: ',
                              style: GoogleFonts.inter(fontSize: 11, color: Colors.white.withOpacity(0.6)),
                            ),
                            Text(
                              code,
                              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(Icons.local_offer_rounded, color: accentColor, size: 44),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _buildInsightCard({
    required IconData icon,
    required String title,
    required String desc,
    required String tag,
    required Color color,
    required Color bg,
  }) =>
      Container(
        width: 180,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: AppTheme.cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
                  child: Text(
                    tag,
                    style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w800, color: color),
                  ),
                ),
                const Spacer(),
                Icon(icon, color: color, size: 16),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.text2),
            ),
            const SizedBox(height: 2),
            Text(
              desc,
              style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.text1),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );

  Widget _buildElevatedIconBadge({
    required IconData icon,
    required List<Color> gradient,
    double size = 58,
    double iconSize = 24,
    double radius = 18,
  }) =>
      Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: gradient.last.withOpacity(0.38),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: gradient.first.withOpacity(0.18),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Glossy highlight for a premium, elevated feel
            Positioned(
              top: -size * 0.35,
              left: -size * 0.15,
              child: Container(
                width: size * 0.95,
                height: size * 0.95,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.16),
                ),
              ),
            ),
            Positioned(
              right: -size * 0.25,
              bottom: -size * 0.3,
              child: Container(
                width: size * 0.6,
                height: size * 0.6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withOpacity(0.06),
                ),
              ),
            ),
            Icon(icon, color: Colors.white, size: iconSize),
          ],
        ),
      );

  Widget _buildServiceItem({
    required IconData icon,
    required String label,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) =>
      GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildElevatedIconBadge(icon: icon, gradient: gradient, size: 58, iconSize: 24, radius: 18),
            const SizedBox(height: 7),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: GoogleFonts.inter(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.text1,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      );

  Widget _buildMapPin({required double top, required double left, required String title, required String count}) =>
      Positioned(
        top: top,
        left: left,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.accent,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accent.withOpacity(0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                '$count · $title',
                style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w900, color: AppTheme.text1),
              ),
            ),
            CustomPaint(
              size: const Size(12, 6),
              painter: _PinTailPainter(),
            ),
          ],
        ),
      );

  Widget _buildMapPinMarker({required String title, required String count}) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.accent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accent.withOpacity(0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              '$count · $title',
              style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w900, color: AppTheme.text1),
            ),
          ),
          CustomPaint(
            size: const Size(12, 6),
            painter: _PinTailPainter(),
          ),
        ],
      );

  Widget _buildReminders({required String title, required String desc, required IconData icon}) =>
      Row(
        children: [
          Icon(icon, color: AppTheme.accentDark, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.text1),
                ),
                Text(
                  desc,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w500, color: AppTheme.text2),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _buildFavoriteChip({required IconData icon, required String label, required String sub}) =>
      Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: AppTheme.cardDecoration(radius: 16),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.accentDark, size: 18),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.text1),
                ),
                Text(
                  sub,
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w500, color: AppTheme.text2),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _buildRecentItemCard(Map<String, String> item) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: AppTheme.cardDecoration(radius: 18),
        child: Row(
          children: [
            _buildElevatedIconBadge(
              icon: item['type'] == 'ev' ? Icons.ev_station_rounded : Icons.directions_car_filled_rounded,
              gradient: item['type'] == 'ev'
                  ? const [Color(0xFF38BDF8), Color(0xFF0369A1)]
                  : const [AppTheme.accentLight, AppTheme.accentDark],
              size: 44,
              iconSize: 20,
              radius: 14,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['name']!,
                    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.text1),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item['sub']!,
                    style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.text2),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item['amount']!,
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w900, color: AppTheme.text1),
                ),
                const SizedBox(height: 2),
                Text(
                  item['date']!,
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w500, color: AppTheme.text3),
                ),
              ],
            ),
          ],
        ),
      );
}

const List<Map<String, String>> _recentItems = [
  {'type': 'parking', 'name': 'City Square Parking', 'sub': 'Slot A-12 · 2h 30m', 'amount': '₹50', 'date': 'Today'},
  {'type': 'ev', 'name': 'Tata Power EZ Charge', 'sub': '15.4 kWh charged', 'amount': '₹277', 'date': 'Yesterday'},
  {'type': 'parking', 'name': 'Park Avenue Basement', 'sub': 'Slot C-05 · 3h 00m', 'amount': '₹90', 'date': '20 Jun'},
];

// ── Map Grid Painter (gives map look on dark bg) ──
class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF25D9E6).withOpacity(0.06)
      ..strokeWidth = 1;
    const spacing = 28.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    // Road lines
    final roadPaint = Paint()
      ..color = const Color(0xFF25D9E6).withOpacity(0.12)
      ..strokeWidth = 3;
    canvas.drawLine(Offset(0, size.height * 0.5), Offset(size.width, size.height * 0.5), roadPaint);
    canvas.drawLine(Offset(size.width * 0.4, 0), Offset(size.width * 0.4, size.height), roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Pin tail painter ──
class _PinTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppTheme.accent;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
