import 'package:geolocator/geolocator.dart';

enum PrayerName {
  fajr,
  dhuhr,
  asr,
  maghrib,
  isha,
}

class PrayerTimeService {
  static final PrayerTimeService _instance = PrayerTimeService._internal();
  factory PrayerTimeService() => _instance;
  PrayerTimeService._internal();

  double? _latitude;
  double? _longitude;
  String? _locationName;

  double? get latitude => _latitude;
  double? get longitude => _longitude;
  String? get locationName => _locationName;

  Future<bool> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      _latitude = position.latitude;
      _longitude = position.longitude;
      
      return true;
    } catch (e) {
      return false;
    }
  }

  void setManualLocation(double lat, double lon, String name) {
    _latitude = lat;
    _longitude = lon;
    _locationName = name;
  }

  Map<PrayerName, DateTime> getPrayerTimes({DateTime? date}) {
    final now = date ?? DateTime.now();
    return _getDefaultPrayerTimes(now);
  }

  Map<PrayerName, DateTime> _getDefaultPrayerTimes(DateTime date) {
    return {
      PrayerName.fajr: DateTime(date.year, date.month, date.day, 5, 30),
      PrayerName.dhuhr: DateTime(date.year, date.month, date.day, 12, 30),
      PrayerName.asr: DateTime(date.year, date.month, date.day, 15, 45),
      PrayerName.maghrib: DateTime(date.year, date.month, date.day, 18, 30),
      PrayerName.isha: DateTime(date.year, date.month, date.day, 20, 0),
    };
  }

  PrayerName? getCurrentPrayer() {
    final now = DateTime.now();
    final prayers = getPrayerTimes(date: now);

    final sortedPrayers = prayers.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    for (int i = sortedPrayers.length - 1; i >= 0; i--) {
      if (now.isAfter(sortedPrayers[i].value)) {
        return sortedPrayers[i].key;
      }
    }

    return PrayerName.isha;
  }

  PrayerName? getNextPrayer() {
    final now = DateTime.now();
    final prayers = getPrayerTimes(date: now);

    final sortedPrayers = prayers.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    for (var prayer in sortedPrayers) {
      if (now.isBefore(prayer.value)) {
        return prayer.key;
      }
    }

    return PrayerName.fajr;
  }

  Duration? getTimeUntilNextPrayer() {
    final now = DateTime.now();
    final prayers = getPrayerTimes(date: now);

    final sortedPrayers = prayers.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    for (var prayer in sortedPrayers) {
      if (now.isBefore(prayer.value)) {
        return prayer.value.difference(now);
      }
    }

    return null;
  }

  static String getPrayerNameArabic(PrayerName prayer) {
    switch (prayer) {
      case PrayerName.fajr:
        return 'الفجر';
      case PrayerName.dhuhr:
        return 'الظهر';
      case PrayerName.asr:
        return 'العصر';
      case PrayerName.maghrib:
        return 'المغرب';
      case PrayerName.isha:
        return 'العشاء';
    }
  }

  static String getPrayerNameEnglish(PrayerName prayer) {
    switch (prayer) {
      case PrayerName.fajr:
        return 'Fajr';
      case PrayerName.dhuhr:
        return 'Dhuhr';
      case PrayerName.asr:
        return 'Asr';
      case PrayerName.maghrib:
        return 'Maghrib';
      case PrayerName.isha:
        return 'Isha';
    }
  }
}
