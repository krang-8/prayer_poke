import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:prayer_poke/core/constants/colors.dart';
import 'package:prayer_poke/core/services/prayer_time_service.dart';

class PrayerCard extends StatelessWidget {
  final PrayerName prayerName;
  final DateTime prayerTime;
  final bool isCompleted;
  final bool isCurrent;
  final bool isNext;
  final VoidCallback? onTap;

  const PrayerCard({
    super.key,
    required this.prayerName,
    required this.prayerTime,
    this.isCompleted = false,
    this.isCurrent = false,
    this.isNext = false,
    this.onTap,
  });

  Color get _prayerColor {
    switch (prayerName) {
      case PrayerName.fajr:
        return AppColors.prayerFajr;
      case PrayerName.dhuhr:
        return AppColors.prayerDhuhr;
      case PrayerName.asr:
        return AppColors.prayerAsr;
      case PrayerName.maghrib:
        return AppColors.prayerMaghrib;
      case PrayerName.isha:
        return AppColors.prayerIsha;
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('h:mm a');
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isCurrent 
              ? _prayerColor.withOpacity(0.15)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isCurrent 
                ? _prayerColor 
                : isNext 
                    ? AppColors.secondary.withOpacity(0.5)
                    : Colors.transparent,
            width: isCurrent || isNext ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isCurrent 
                  ? _prayerColor.withOpacity(0.2)
                  : AppColors.cardShadow,
              blurRadius: isCurrent ? 12 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isCompleted 
                      ? AppColors.success.withOpacity(0.15)
                      : _prayerColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(
                          Icons.check_circle,
                          color: AppColors.success,
                          size: 28,
                        )
                      : Text(
                          _getArabicAbbreviation(),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: _prayerColor,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          PrayerTimeService.getPrayerNameEnglish(prayerName),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: isCompleted 
                                ? AppColors.textSecondary 
                                : AppColors.textPrimary,
                            decoration: isCompleted 
                                ? TextDecoration.lineThrough 
                                : null,
                          ),
                        ),
                        if (isCurrent) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _prayerColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'NOW',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                        if (isNext) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'NEXT',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.secondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeFormat.format(prayerTime),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: isCompleted 
                            ? AppColors.textHint 
                            : _prayerColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isCompleted 
                    ? Icons.check_circle_outline
                    : Icons.radio_button_unchecked,
                color: isCompleted 
                    ? AppColors.success 
                    : AppColors.textHint,
                size: 32,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getArabicAbbreviation() {
    switch (prayerName) {
      case PrayerName.fajr:
        return 'ف';
      case PrayerName.dhuhr:
        return 'ظ';
      case PrayerName.asr:
        return 'ع';
      case PrayerName.maghrib:
        return 'م';
      case PrayerName.isha:
        return 'ع';
    }
  }
}

class CompactPrayerCard extends StatelessWidget {
  final PrayerName prayerName;
  final DateTime prayerTime;
  final bool isCompleted;
  final bool isCurrent;

  const CompactPrayerCard({
    super.key,
    required this.prayerName,
    required this.prayerTime,
    this.isCompleted = false,
    this.isCurrent = false,
  });

  Color get _prayerColor {
    switch (prayerName) {
      case PrayerName.fajr:
        return AppColors.prayerFajr;
      case PrayerName.dhuhr:
        return AppColors.prayerDhuhr;
      case PrayerName.asr:
        return AppColors.prayerAsr;
      case PrayerName.maghrib:
        return AppColors.prayerMaghrib;
      case PrayerName.isha:
        return AppColors.prayerIsha;
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('h:mm');
    final periodFormat = DateFormat('a');
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isCurrent 
            ? _prayerColor.withOpacity(0.15)
            : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: isCurrent 
            ? Border.all(color: _prayerColor, width: 1.5)
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            PrayerTimeService.getPrayerNameEnglish(prayerName),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isCurrent ? _prayerColor : AppColors.textSecondary,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                timeFormat.format(prayerTime),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: isCurrent ? _prayerColor : AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                periodFormat.format(prayerTime).toLowerCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isCurrent ? _prayerColor : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Icon(
            isCompleted ? Icons.check_circle : Icons.circle_outlined,
            size: 16,
            color: isCompleted ? AppColors.success : AppColors.textHint,
          ),
        ],
      ),
    );
  }
}
