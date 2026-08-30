import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../theme/app_theme.dart';
import 'profile_setup_screen.dart';
import 'parking_history_screen.dart';
import 'wallet_screen.dart';
import 'auth_screen.dart';
import 'settings_screen.dart';
import 'my_bookings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppTheme.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Log Out?', style: GoogleFonts.inter(fontWeight: FontWeight.w800, color: AppTheme.text1, letterSpacing: -0.4)),
        content: Text(
          'Are you sure you want to log out of your account?',
          style: GoogleFonts.inter(color: AppTheme.text2, fontSize: 13.5, fontWeight: FontWeight.w500),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text('Cancel', style: GoogleFonts.inter(color: AppTheme.text2, fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: Text('Log Out', style: GoogleFonts.inter(color: AppTheme.red, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    context.read<AppState>().logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().user;

    final menuSections = [
      _Section(title: 'Parking', items: [
        _MenuItem(icon: Icons.bookmark_border_rounded, label: 'My Bookings', screen: const MyBookingsScreen()),
        _MenuItem(icon: Icons.history_rounded, label: 'Parking History', screen: const ParkingHistoryScreen()),
      ]),
      _Section(title: 'Account & Settings', items: [
        _MenuItem(icon: Icons.account_balance_wallet_outlined, label: 'Wallet & Payments', screen: const WalletScreen()),
        _MenuItem(icon: Icons.settings_rounded, label: 'Settings', screen: const SettingsScreen()),
      ]),
    ];

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            backgroundColor: AppTheme.card,
            elevation: 0, pinned: true, floating: true, expandedHeight: 0,
            automaticallyImplyLeading: false,
            titleSpacing: 20,
            title: Text('Profile', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.text1, letterSpacing: -0.4)),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile card
                Container(
                  color: AppTheme.card,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Row(children: [
                    Container(
                      width: 56, height: 56,
                      decoration: BoxDecoration(
                        color: AppTheme.accent, shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.accentLight, width: 3),
                      ),
                      child: Center(child: Text(
                        (user?.name.isNotEmpty == true) ? user!.name[0].toUpperCase() : 'U',
                        style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.text1),
                      )),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(user?.name ?? 'User', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.text1)),
                      const SizedBox(height: 4),
                      Text('+91 ${user?.phone ?? ''}', style: GoogleFonts.inter(fontSize: 13.5, color: AppTheme.text2, fontWeight: FontWeight.w500)),
                    ])),
                    const Icon(Icons.chevron_right_rounded, color: AppTheme.text3),
                  ]),
                ),

                const SizedBox(height: 12),

                // Vehicles
                _VehiclesSection(user: user),
                const SizedBox(height: 12),



                // Menu sections
                ...menuSections.map((sec) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                      child: Text(sec.title.toUpperCase(), style: GoogleFonts.inter(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppTheme.text2, letterSpacing: 0.8)),
                    ),
                    Container(
                      color: AppTheme.card,
                      child: Column(
                        children: List.generate(sec.items.length, (i) {
                          final item = sec.items[i];
                          return Column(
                            children: [
                              InkWell(
                                onTap: item.screen != null
                                    ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => item.screen!))
                                    : () {},
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                  child: Row(children: [
                                    Container(
                                      width: 36, height: 36,
                                      decoration: BoxDecoration(color: AppTheme.bg, borderRadius: BorderRadius.circular(10)),
                                      child: Icon(item.icon, size: 19, color: AppTheme.text2),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text(item.label, style: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppTheme.text1)),
                                      if (item.sub != null) Text(item.sub!, style: GoogleFonts.inter(fontSize: 12, color: AppTheme.offersFg, fontWeight: FontWeight.w800)),
                                    ])),
                                    const Icon(Icons.chevron_right_rounded, color: AppTheme.text3, size: 20),
                                  ]),
                                ),
                              ),
                              if (i < sec.items.length - 1)
                                const Divider(indent: 70),
                            ],
                          );
                        }),
                      ),
                    ),
                  ],
                )),

                // Logout
                const SizedBox(height: 12),
                InkWell(
                  onTap: () => _confirmLogout(context),
                  child: Container(
                    color: AppTheme.card,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Row(children: [
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(color: AppTheme.red.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.logout_rounded, size: 19, color: AppTheme.red),
                      ),
                      const SizedBox(width: 14),
                      Text('Log Out', style: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppTheme.red)),
                    ]),
                  ),
                ),
                const SizedBox(height: 110),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VehiclesSection extends StatelessWidget {
  final UserProfile? user;
  const _VehiclesSection({this.user});

  @override
  Widget build(BuildContext context) {
    final vehicles = user?.vehicles ?? [];
    return Container(
      color: AppTheme.card,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text('My Vehicles', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.text1, letterSpacing: -0.2)),
            const Spacer(),
            GestureDetector(
              onTap: () => showModalBottomSheet(
                context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
                builder: (_) => const AddVehicleSheet(),
              ),
              child: Container(
                width: 32, height: 32,
                decoration: BoxDecoration(color: AppTheme.accent, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.add_rounded, color: AppTheme.text1, size: 18),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          if (vehicles.isEmpty)
            Center(child: Text('No vehicles added', style: GoogleFonts.inter(fontSize: 13, color: AppTheme.text3, fontWeight: FontWeight.w500)))
          else
            ...vehicles.map((v) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.bg, borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: v.isDefault ? AppTheme.accentDark : AppTheme.border, width: 1.5),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Text(v.type.emoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(v.model,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.text1)),
                    const SizedBox(height: 4),
                    Text(v.plate,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.spaceMono(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.text2, letterSpacing: 1.0)),
                    if (v.rcImagePath != null && v.rcImagePath!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.verified_rounded, size: 13, color: AppTheme.green),
                        const SizedBox(width: 4),
                        Text('RC book uploaded', style: GoogleFonts.inter(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppTheme.green)),
                      ]),
                    ],
                  ])),
                  const SizedBox(width: 8),
                  if (v.isDefault)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                      child: Text('Default', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.accentDark)),
                    )
                  else
                    GestureDetector(
                      onTap: () => context.read<AppState>().setDefaultVehicle(v.id),
                      child: Text('Set default',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.accentDark)),
                    ),
                ]),
              ),
            )),
        ],
      ),
    );
  }
}

class _Section { final String title; final List<_MenuItem> items; const _Section({required this.title, required this.items}); }
class _MenuItem { final IconData icon; final String label; final String? sub; final Widget? screen; const _MenuItem({required this.icon, required this.label, this.sub, this.screen}); }
