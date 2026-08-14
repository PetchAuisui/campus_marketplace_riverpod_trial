import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'favorites_notifier.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. ref.watch / context.watch: อ่านค่ารายการโปรด และฟังการอัปเดตเพื่อ rebuild UI
    final savedItems = ref.watch(favoritesProvider);
    final favoritesNotifier = ref.watch(favoritesProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('รายการโปรด (Favorites)'),
        actions: [
          // แสดงปุ่มล้างรายการโปรดใน AppBar เฉพาะเมื่อมีรายการโปรดอย่างน้อย 1 รายการ
          if (savedItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'ล้างรายการโปรดทั้งหมด',
              onPressed: () => _showClearConfirmationDialog(context, ref),
            ),
        ],
      ),
      body: savedItems.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'ยังไม่มีรายการโปรด',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.08),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'จำนวนรายการ: ${savedItems.length} รายการ',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'มูลค่ารวม: ฿${favoritesNotifier.totalValue.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: savedItems.length,
                    itemBuilder: (context, index) {
                      final item = savedItems[index];
                      return ListTile(
                        leading: const Icon(Icons.favorite, color: Colors.red),
                        title: Text(item.title),
                        subtitle: Text('฿${item.price.toStringAsFixed(0)}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () {
                            // 2. ref.read / context.read ใน event handler สั่งงานเมื่อผู้ใช้กดลบแต่ละไอเทม
                            ref.read(favoritesProvider.notifier).remove(item);
                          },
                        ),
                      );
                    },
                  ),
                ),
                // แสดงปุ่ม "ล้างรายการโปรดทั้งหมด" ด้านล่าง เฉพาะเมื่อมีรายการโปรดอย่างน้อย 1 รายการ
                if (savedItems.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => _showClearConfirmationDialog(context, ref),
                      icon: const Icon(Icons.delete_forever),
                      label: const Text(
                        'ล้างรายการโปรดทั้งหมด',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  void _showClearConfirmationDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ยืนยันการล้างรายการโปรด'),
        content: const Text('คุณต้องการล้างรายการโปรดทั้งหมดใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              // 2. ref.read / context.read ภายใน event handler ของปุ่มยืนยันใน AlertDialog
              // เพื่อสั่งเรียก clear() ข้อมูลทั้งหมดเมื่อกดปุ่มยืนยัน
              ref.read(favoritesProvider.notifier).clear();
              Navigator.pop(ctx);
            },
            child: const Text('ยืนยัน'),
          ),
        ],
      ),
    );
  }
}
