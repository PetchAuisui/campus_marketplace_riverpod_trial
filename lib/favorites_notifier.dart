import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'item.dart';

class FavoritesNotifier extends StateNotifier<List<Item>> {
  FavoritesNotifier() : super([]);

  // เพิ่มไอเทมเข้าลิสต์รายการโปรด
  void add(Item item) {
    if (!isFavorite(item)) {
      state = [...state, item];
    }
  }

  // ลบไอเทมออกจากลิสต์รายการโปรด
  void remove(Item item) {
    state = state.where((i) => i.id != item.id).toList();
  }

  // สลับสถานะรายการโปรด
  void toggle(Item item) {
    if (isFavorite(item)) {
      remove(item);
    } else {
      add(item);
    }
  }

  // ล้างรายการโปรดทั้งหมด (สำหรับโจทย์ที่ 2 และ 3)
  void clear() {
    state = [];
  }

  // ตรวจสอบว่าไอเทมนี้อยู่ในรายการโปรดหรือไม่
  bool isFavorite(Item item) {
    return state.any((i) => i.id == item.id);
  }

  // คำนวณมูลค่ารวม
  double get totalValue => state.fold(0, (sum, i) => sum + i.price);
}

// ประกาศ StateNotifierProvider สำหรับใช้งาน Riverpod
final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<Item>>(
  (ref) => FavoritesNotifier(),
);
