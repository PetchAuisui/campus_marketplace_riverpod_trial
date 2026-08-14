import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'item.dart';
import 'favorites_notifier.dart';
import 'favorites_page.dart';

void main() {
  // ครอบแอปทั้งหมดด้วย ProviderScope เพียงครั้งเดียวที่จุดเริ่มต้น
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      primarySwatch: Colors.indigo,
      useMaterial3: true,
    ),
    home: const HomePage(),
  );
}

// ใช้ ConsumerStatefulWidget เพื่อจัดการ Ephemeral State (ค่าค้นหา _searchQuery)
// ร่วมกับ App State (favoritesProvider ของ Riverpod)
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  // --------------------------------------------------------------------------
  // Ephemeral State: คำค้นหาสินค้า
  // เหตุผล: ค่าคำค้นหาสินค้าเป็นสถานะชั่วคราวที่ใช้กรองข้อมูลเฉพาะในหน้า Home เท่านั้น
  // ไม่มีความจำเป็นต้องส่งต่อหรือใช้งานร่วมกับหน้าอื่น การใช้ setState() จึงเป็นเครื่องมือที่เบาที่สุด
  // --------------------------------------------------------------------------
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ref.watch อ่านค่าปัจจุบันของรายการโปรดและฟังการอัปเดตอัตโนมัติ (เทียบเท่า context.watch)
    final savedItems = ref.watch(favoritesProvider);
    final favoritesNotifier = ref.watch(favoritesProvider.notifier);

    // กรองรายการสินค้าตามคำค้นหา (Case-insensitive)
    final filteredCatalog = catalog.where((item) {
      return item.title.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Marketplace'),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.favorite),
                color: Colors.red,
                tooltip: 'ดูรายการโปรด',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const FavoritesPage()),
                  );
                },
              ),
              if (savedItems.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      '${savedItems.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // ------------------------------------------------------------------
          // โจทย์ที่ 1: ช่องค้นหาสินค้า (Search Box) - Ephemeral State
          // ------------------------------------------------------------------
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                // อัปเดต Ephemeral State เฉพาะหน้า Home
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'ค้นหาสินค้า (เช่น Calculus, หูฟัง)...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
          ),

          // แสดงผลรายการสินค้าที่ผ่านการกรอง (ItemListSection)
          Expanded(
            child: filteredCatalog.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(
                          'ไม่พบสินค้าที่ค้นหา "$_searchQuery"',
                          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredCatalog.length,
                    itemBuilder: (context, index) {
                      final item = filteredCatalog[index];
                      final isFav = favoritesNotifier.isFavorite(item);

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: ListTile(
                          title: Text(
                            item.title,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            '฿${item.price.toStringAsFixed(0)}',
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          trailing: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isFav ? Colors.red.shade50 : null,
                              foregroundColor: isFav ? Colors.red : null,
                            ),
                            onPressed: () {
                              // ref.read (เทียบเท่า context.read) ใช้เรียกแก้ไขค่าตอบสนองต่อ Event
                              ref.read(favoritesProvider.notifier).toggle(item);
                            },
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              size: 18,
                            ),
                            label: Text(isFav ? 'เลิกบันทึก' : 'บันทึก'),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
