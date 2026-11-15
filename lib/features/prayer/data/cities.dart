import '../domain/prayer_times.dart';

/// A city that can be picked as the prayer-times location without GPS.
class City {
  const City(
    this.nameAr,
    this.nameEn,
    this.latitude,
    this.longitude, {
    this.method = CalculationMethod.muslimWorldLeague,
  });

  final String nameAr;
  final String nameEn;
  final double latitude;
  final double longitude;

  /// The calculation method used locally, suggested when the city is picked.
  final CalculationMethod method;

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  PrayerLocation toLocation(String languageCode) => PrayerLocation(
    name: name(languageCode),
    latitude: latitude,
    longitude: longitude,
  );
}

const _egypt = CalculationMethod.egyptian;
const _ummAlQura = CalculationMethod.ummAlQura;

/// Every Egyptian governorate capital, then major cities of the region.
/// Bundled, so choosing a city works offline and needs no permission.
const List<City> bundledCities = [
  // Egypt
  City('القاهرة', 'Cairo', 30.0444, 31.2357, method: _egypt),
  City('الجيزة', 'Giza', 30.0131, 31.2089, method: _egypt),
  City('الإسكندرية', 'Alexandria', 31.2001, 29.9187, method: _egypt),
  City('بورسعيد', 'Port Said', 31.2653, 32.3019, method: _egypt),
  City('السويس', 'Suez', 29.9668, 32.5498, method: _egypt),
  City('الإسماعيلية', 'Ismailia', 30.5965, 32.2715, method: _egypt),
  City('دمياط', 'Damietta', 31.4165, 31.8133, method: _egypt),
  City('المنصورة', 'Mansoura', 31.0409, 31.3785, method: _egypt),
  City('طنطا', 'Tanta', 30.7865, 31.0004, method: _egypt),
  City('الزقازيق', 'Zagazig', 30.5877, 31.5020, method: _egypt),
  City('بنها', 'Banha', 30.4660, 31.1858, method: _egypt),
  City('شبين الكوم', 'Shebin El Kom', 30.5586, 31.0108, method: _egypt),
  City('كفر الشيخ', 'Kafr El Sheikh', 31.1107, 30.9388, method: _egypt),
  City('دمنهور', 'Damanhur', 31.0341, 30.4682, method: _egypt),
  City('مرسى مطروح', 'Marsa Matruh', 31.3543, 27.2373, method: _egypt),
  City('الفيوم', 'Faiyum', 29.3084, 30.8428, method: _egypt),
  City('بني سويف', 'Beni Suef', 29.0661, 31.0994, method: _egypt),
  City('المنيا', 'Minya', 28.1099, 30.7503, method: _egypt),
  City('أسيوط', 'Asyut', 27.1783, 31.1859, method: _egypt),
  City('سوهاج', 'Sohag', 26.5591, 31.6957, method: _egypt),
  City('قنا', 'Qena', 26.1551, 32.7160, method: _egypt),
  City('الأقصر', 'Luxor', 25.6872, 32.6396, method: _egypt),
  City('أسوان', 'Aswan', 24.0889, 32.8998, method: _egypt),
  City('الغردقة', 'Hurghada', 27.2579, 33.8116, method: _egypt),
  City('شرم الشيخ', 'Sharm El Sheikh', 27.9158, 34.3300, method: _egypt),
  City('الطور', 'El Tor', 28.2364, 33.6190, method: _egypt),
  City('العريش', 'Arish', 31.1316, 33.7984, method: _egypt),
  City('الخارجة', 'Kharga', 25.4390, 30.5586, method: _egypt),
  // Saudi Arabia and the Gulf
  City('مكة المكرمة', 'Makkah', 21.4225, 39.8262, method: _ummAlQura),
  City('المدينة المنورة', 'Madinah', 24.4672, 39.6111, method: _ummAlQura),
  City('الرياض', 'Riyadh', 24.7136, 46.6753, method: _ummAlQura),
  City('جدة', 'Jeddah', 21.4858, 39.1925, method: _ummAlQura),
  City('الدمام', 'Dammam', 26.4207, 50.0888, method: _ummAlQura),
  City('الكويت', 'Kuwait City', 29.3759, 47.9774, method: _ummAlQura),
  City('الدوحة', 'Doha', 25.2854, 51.5310, method: _ummAlQura),
  City('المنامة', 'Manama', 26.2285, 50.5860, method: _ummAlQura),
  City('دبي', 'Dubai', 25.2048, 55.2708, method: _ummAlQura),
  City('أبوظبي', 'Abu Dhabi', 24.4539, 54.3773, method: _ummAlQura),
  City('مسقط', 'Muscat', 23.5880, 58.3829, method: _ummAlQura),
  // The Levant, Iraq, Sudan
  City('عمّان', 'Amman', 31.9454, 35.9284),
  City('القدس', 'Jerusalem', 31.7683, 35.2137),
  City('بيروت', 'Beirut', 33.8938, 35.5018),
  City('دمشق', 'Damascus', 33.5138, 36.2765),
  City('بغداد', 'Baghdad', 33.3152, 44.3661),
  City('الخرطوم', 'Khartoum', 15.5007, 32.5599, method: _egypt),
  // North Africa
  City('طرابلس', 'Tripoli', 32.8872, 13.1913, method: _egypt),
  City('تونس', 'Tunis', 36.8065, 10.1815),
  City('الجزائر', 'Algiers', 36.7538, 3.0588),
  City('الرباط', 'Rabat', 34.0209, -6.8416),
  // Further away
  City('إسطنبول', 'Istanbul', 41.0082, 28.9784),
  City('لندن', 'London', 51.5074, -0.1278),
];
