import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:prayer_poke/core/constants/colors.dart';
import 'package:prayer_poke/core/constants/strings.dart';
import 'package:prayer_poke/core/services/prayer_time_service.dart';
import 'package:prayer_poke/shared/widgets/geometric_background.dart';
import 'package:prayer_poke/shared/widgets/prayer_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PrayerTimeService _prayerTimeService = PrayerTimeService();
  bool _isLoading = true;
  String? _locationName;
  Map<PrayerName, DateTime> _prayerTimes = {};
  Set<PrayerName> _completedPrayers = {};
  PrayerName? _currentPrayer;
  PrayerName? _nextPrayer;
  Duration? _timeUntilNext;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    setState(() => _isLoading = true);
    
    final success = await _prayerTimeService.getCurrentLocation();
    
    if (success) {
      _locationName = 'Current Location';
      _loadPrayerTimes();
    } else {
      _prayerTimeService.setManualLocation(
        40.7128,
        -74.0060,
        'New York, USA',
      );
      _locationName = 'New York, USA';
      _loadPrayerTimes();
    }
    
    setState(() => _isLoading = false);
  }

  void _loadPrayerTimes() {
    _prayerTimes = _prayerTimeService.getPrayerTimes();
    _currentPrayer = _prayerTimeService.getCurrentPrayer();
    _nextPrayer = _prayerTimeService.getNextPrayer();
    _timeUntilNext = _prayerTimeService.getTimeUntilNextPrayer();
  }

  void _togglePrayerCompletion(PrayerName prayer) {
    setState(() {
      if (_completedPrayers.contains(prayer)) {
        _completedPrayers.remove(prayer);
      } else {
        _completedPrayers.add(prayer);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GeometricBackground(
        child: SafeArea(
          child: _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  slivers: [
                    _buildHeader(),
                    _buildNextPrayerCard(),
                    _buildPrayerList(),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.mosque,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.appName,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        DateFormat('EEEE, MMMM d').format(DateTime.now()),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _initializeLocation,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _locationName ?? AppStrings.locationNotSet,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextPrayerCard() {
    if (_nextPrayer == null || _timeUntilNext == null) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    final hours = _timeUntilNext!.inHours;
    final minutes = _timeUntilNext!.inMinutes % 60;
    final timeString = hours > 0 
        ? '${hours}h ${minutes}m' 
        : '${minutes}m';

    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.primaryDark,
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.notifications_active,
                  color: Colors.white70,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Next Prayer',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              PrayerTimeService.getPrayerNameEnglish(_nextPrayer!),
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('h:mm a').format(_prayerTimes[_nextPrayer]!),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.timer,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'In $timeString',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerList() {
    final sortedPrayers = _prayerTimes.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Text(
                AppStrings.todayPrayerTimes,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }

          final prayerIndex = index - 1;
          if (prayerIndex >= sortedPrayers.length) {
            return const SizedBox.shrink();
          }

          final prayer = sortedPrayers[prayerIndex];
          final isCurrent = _currentPrayer == prayer.key;
          final isNext = _nextPrayer == prayer.key;
          final isCompleted = _completedPrayers.contains(prayer.key);

          return PrayerCard(
            prayerName: prayer.key,
            prayerTime: prayer.value,
            isCompleted: isCompleted,
            isCurrent: isCurrent,
            isNext: isNext,
            onTap: () => _togglePrayerCompletion(prayer.key),
          );
        },
        childCount: sortedPrayers.length + 2,
      ),
    );
  }
}
