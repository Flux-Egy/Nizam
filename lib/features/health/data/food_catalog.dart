/// Everyday Egyptian foods for one-tap logging. Values are typical
/// estimates per usual serving (from standard nutrition tables); portion
/// sizes vary, so they are a starting point, not a measurement.
class FoodItem {
  const FoodItem(
    this.nameAr,
    this.nameEn,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
  );

  final String nameAr;
  final String nameEn;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;
}

const List<FoodItem> foodCatalog = [
  FoodItem('طبق فول مدمس', 'Ful medames (plate)', 220, 14, 30, 5),
  FoodItem('3 أقراص طعمية', 'Ta\'ameya (3 pieces)', 250, 9, 20, 15),
  FoodItem('رغيف عيش بلدي', 'Baladi bread (1 loaf)', 250, 9, 52, 1),
  FoodItem('طبق كشري متوسط', 'Koshary (medium)', 700, 20, 125, 12),
  FoodItem('2 بيضة مسلوقة', 'Boiled eggs (2)', 140, 12, 1, 10),
  FoodItem('صدر فراخ مشوي 150 جم', 'Grilled chicken breast (150 g)', 250, 46, 0, 5),
  FoodItem('لحمة مشوية 150 جم', 'Grilled beef (150 g)', 330, 40, 0, 18),
  FoodItem('علبة تونة مصفّاة', 'Tuna, drained (1 can)', 180, 30, 0, 6),
  FoodItem('كوب رز أبيض', 'White rice (1 cup)', 205, 4, 45, 0),
  FoodItem('كوب مكرونة', 'Pasta (1 cup)', 220, 8, 43, 1),
  FoodItem('طبق ملوخية', 'Molokhia (plate)', 120, 5, 10, 7),
  FoodItem('5 صوابع محشي', 'Mahshi (5 pieces)', 300, 6, 45, 10),
  FoodItem('ساندوتش شاورما فراخ', 'Chicken shawarma sandwich', 450, 25, 40, 20),
  FoodItem('طبق بطاطس محمرة', 'French fries (plate)', 365, 4, 48, 17),
  FoodItem('سلطة خضرا', 'Green salad', 50, 2, 10, 0),
  FoodItem('جبنة قريش 100 جم', 'Cottage cheese (100 g)', 100, 13, 3, 4),
  FoodItem('كوب لبن', 'Milk (1 cup)', 150, 8, 12, 8),
  FoodItem('علبة زبادي', 'Yogurt (1 pot)', 100, 5, 7, 5),
  FoodItem('موزة', 'Banana', 105, 1, 27, 0),
  FoodItem('تفاحة', 'Apple', 95, 0, 25, 0),
  FoodItem('3 تمرات', 'Dates (3)', 70, 1, 18, 0),
  FoodItem('حفنة مكسرات 30 جم', 'Nuts (30 g)', 175, 5, 6, 15),
  FoodItem('كوباية شاي بسكر', 'Tea with sugar', 35, 0, 9, 0),
  FoodItem('سكوب بروتين', 'Protein shake (1 scoop)', 120, 24, 3, 2),
];
