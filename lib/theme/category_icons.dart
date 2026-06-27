// --- DUMMY DATA HELPERS ---
// This map provides dummy icons based on category names
import 'package:flutter/material.dart';

final Map<String, IconData> categoryIconMap = {
  // 🍔 Food & Dining
  "food": Icons.fastfood_outlined,
  "groceries": Icons.shopping_cart_outlined,
  "restaurant": Icons.restaurant_outlined,
  "cafe": Icons.local_cafe_outlined,
  "snacks": Icons.cookie_outlined,
  "bakery": Icons.cake_outlined,
  "dining": Icons.dining_outlined,
  "delivery": Icons.local_shipping_outlined,
  "pizza": Icons.local_pizza_outlined,
  "burger": Icons.fastfood_outlined,

  // 🚗 Transport
  "transport": Icons.directions_bus_outlined,
  "fuel": Icons.local_gas_station_outlined,
  "taxi": Icons.local_taxi_outlined,
  "train": Icons.train_outlined,
  "flight": Icons.flight_outlined,
  "parking": Icons.local_parking_outlined,
  "toll": Icons.toll_outlined,
  "travel": Icons.travel_explore_outlined,

  // 🛍 Shopping
  "shopping": Icons.shopping_bag_outlined,
  "clothing": Icons.checkroom_outlined,
  "electronics": Icons.devices_outlined,
  "furniture": Icons.weekend_outlined,
  "online_shopping": Icons.shopping_cart_outlined,

  // 🏠 Housing & Utilities
  "rent": Icons.house_outlined,
  "mortgage": Icons.home_work_outlined,
  "utilities": Icons.lightbulb_outline,
  "electricity": Icons.flash_on_outlined,
  "water": Icons.water_drop_outlined,
  "gas": Icons.local_fire_department_outlined,
  "internet": Icons.wifi_outlined,
  "phone": Icons.phone_android_outlined,
  "maintenance": Icons.handyman_outlined,

  // ❤️ Health & Wellness
  "health": Icons.medical_services_outlined,
  "doctor": Icons.local_hospital_outlined,
  "medicine": Icons.medication_outlined,
  "gym": Icons.fitness_center_outlined,
  "insurance": Icons.health_and_safety_outlined,
  "therapy": Icons.psychology_outlined,

  // 🎬 Entertainment & Leisure
  "entertainment": Icons.movie_outlined,
  "movies": Icons.local_movies_outlined,
  "music": Icons.music_note_outlined,
  "games": Icons.sports_esports_outlined,
  "sports": Icons.sports_soccer_outlined,
  "streaming": Icons.live_tv_outlined,
  "events": Icons.event_outlined,

  // 🎓 Education
  "education": Icons.school_outlined,
  "books": Icons.menu_book_outlined,
  "courses": Icons.cast_for_education_outlined,
  "tuition": Icons.account_balance_outlined,

  // 💼 Work & Income
  "salary": Icons.payments_outlined,
  "bonus": Icons.workspace_premium_outlined,
  "freelance": Icons.work_outline,
  "business": Icons.business_center_outlined,
  "investment": Icons.trending_up_outlined,
  "interest": Icons.percent_outlined,

  // 🧾 Finance & Bills
  "bills": Icons.receipt_long_outlined,
  "tax": Icons.request_quote_outlined,
  "loan": Icons.account_balance_wallet_outlined,
  "credit_card": Icons.credit_card_outlined,
  "emi": Icons.calendar_month_outlined,
  "fees": Icons.attach_money_outlined,

  // 🧳 Travel
  "travel": Icons.travel_explore_outlined,
  "hotel": Icons.hotel_outlined,
  "vacation": Icons.beach_access_outlined,
  "tour": Icons.map_outlined,

  // 🧍 Personal & Family
  "personal": Icons.person_outline,
  "kids": Icons.child_friendly_outlined,
  "pets": Icons.pets_outlined,
  "gifts": Icons.card_giftcard_outlined,
  "donation": Icons.volunteer_activism_outlined,

  // 🧰 Subscriptions & Services
  "subscription": Icons.autorenew_outlined,
  "software": Icons.apps_outlined,
  "cloud": Icons.cloud_outlined,
  "membership": Icons.card_membership_outlined,

  // 🛠 Misc
  "cash": Icons.money_outlined,
  "savings": Icons.savings_outlined,
  "emergency": Icons.warning_amber_outlined,
  "others": Icons.category_outlined,
};

IconData getDummyIcon(String name, {bool receipt = false}) {
  final normalized = name.trim().toLowerCase();

  // 1️⃣ Exact match first (highest priority)
  if (categoryIconMap.containsKey(normalized)) {
    return categoryIconMap[normalized]!;
  }

  // 2️⃣ Partial match
  for (final entry in categoryIconMap.entries) {
    if (normalized.contains(entry.key)) {
      return entry.value;
    }
  }

  // 3️⃣ Explicit fallback
  if (receipt) return Icons.receipt_long_outlined;

  return Icons.category_outlined;
}
