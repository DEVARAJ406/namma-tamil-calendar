import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../core/constants/tamil_constants.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasets/rasi_palan_data.dart';
import '../../shared/widgets/native_ad_card.dart';

class RasiPalanScreen extends StatefulWidget {
  final AppState appState;
  const RasiPalanScreen({super.key, required this.appState});

  @override
  State<RasiPalanScreen> createState() => _RasiPalanScreenState();
}

class _RasiPalanScreenState extends State<RasiPalanScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTamil = widget.appState.isTamil;
    final s = AppStrings(isTamil);
    final selectedIdx = widget.appState.selectedRasiIndex;
    final rasi = RasiPalanData.getForRasi(selectedIdx);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.rasiPalan),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: AppTheme.templeGold,
          tabs: [
            Tab(text: isTamil ? 'இன்றைய பலன்' : 'Daily'),
            Tab(text: isTamil ? 'வார பலன்' : 'Weekly'),
            Tab(text: isTamil ? 'மாத பலன்' : 'Monthly'),
          ],
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 76,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              itemCount: 12,
              itemBuilder: (context, i) {
                final selected = i == selectedIdx;
                final name = isTamil
                    ? TamilConstants.rasisTa[i]
                    : TamilConstants.rasisEn[i].split(' ').first;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${TamilConstants.rasiSymbols[i]} $name'),
                    selected: selected,
                    onSelected: (_) => widget.appState.setSelectedRasi(i),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Daily
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _headerCard(context, rasi, isTamil),
                    const SizedBox(height: 12),
                    _aspectCard(
                      context,
                      Icons.work_outline,
                      Colors.indigo,
                      isTamil ? 'தொழில் / பணி' : 'Career',
                      isTamil ? rasi.careerTa : rasi.careerEn,
                    ),
                    _aspectCard(
                      context,
                      Icons.account_balance_wallet_outlined,
                      AppTheme.auspiciousGreen,
                      isTamil ? 'பணம் / நிதி' : 'Money & Finance',
                      isTamil ? rasi.moneyTa : rasi.moneyEn,
                    ),
                    _aspectCard(
                      context,
                      Icons.family_restroom_outlined,
                      AppTheme.templeGold,
                      isTamil ? 'குடும்பம்' : 'Family',
                      isTamil ? rasi.familyTa : rasi.familyEn,
                    ),
                    _aspectCard(
                      context,
                      Icons.favorite_outline,
                      AppTheme.holidayRed,
                      isTamil ? 'ஆரோக்கியம்' : 'Health',
                      isTamil ? rasi.healthTa : rasi.healthEn,
                    ),
                    const NativeAdCard(),
                  ],
                ),
                // Weekly
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _headerCard(context, rasi, isTamil),
                    const SizedBox(height: 12),
                    _aspectCard(
                      context,
                      Icons.calendar_view_week,
                      AppTheme.templeMaroon,
                      isTamil ? 'வார ராசி பலன்' : 'Weekly Outlook',
                      isTamil ? rasi.weeklySummaryTa : rasi.weeklySummaryEn,
                    ),
                    const NativeAdCard(),
                  ],
                ),
                // Monthly
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _headerCard(context, rasi, isTamil),
                    const SizedBox(height: 12),
                    _aspectCard(
                      context,
                      Icons.calendar_month,
                      Colors.deepPurple,
                      isTamil ? 'மாத ராசி பலன்' : 'Monthly Outlook',
                      isTamil ? rasi.monthlySummaryTa : rasi.monthlySummaryEn,
                    ),
                    const NativeAdCard(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerCard(BuildContext context, dynamic rasi, bool isTamil) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [AppTheme.templeMaroon, AppTheme.saffronAmber],
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white24,
            child: Text(
              rasi.symbol,
              style: const TextStyle(fontSize: 28, color: Colors.white),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTamil ? rasi.rasiTa : rasi.rasiEn,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isTamil
                      ? 'அதிபதி: ${rasi.lordTa} • அதிர்ஷ்ட எண்: ${rasi.luckyNumber}'
                      : 'Ruler: ${rasi.lordEn} • Lucky No: ${rasi.luckyNumber}',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
                Text(
                  isTamil
                      ? 'அதிர்ஷ்ட நிறம்: ${rasi.luckyColorTa}'
                      : 'Lucky Color: ${rasi.luckyColorEn}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _aspectCard(
    BuildContext context,
    IconData icon,
    Color color,
    String title,
    String body,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.14),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(body, style: const TextStyle(height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
