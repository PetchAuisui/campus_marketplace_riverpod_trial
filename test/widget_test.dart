import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campus_marketplace_riverpod_trial/main.dart';
import 'package:campus_marketplace_riverpod_trial/item.dart';

void main() {
  testWidgets('โจทย์ที่ 1: ช่องค้นหาสินค้ากรองรายการถูกต้อง (Case-insensitive)', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    // เริ่มต้นแสดงผลสินค้าทั้งหมดใน catalog (5 รายการ)
    expect(find.text('หนังสือ Calculus มือสอง'), findsOneWidget);
    expect(find.text('หูฟังไร้สาย (สภาพดี 90%)'), findsOneWidget);
    expect(find.text('โคมไฟตั้งโต๊ะหอพัก'), findsOneWidget);

    // พิมพ์คำค้นหา "calculus" (ตัวพิมพ์เล็ก)
    await tester.enterText(find.byType(TextField), 'calculus');
    await tester.pumpAndSettle();

    // ต้องพบเฉพาะหนังสือ Calculus
    expect(find.text('หนังสือ Calculus มือสอง'), findsOneWidget);
    expect(find.text('หูฟังไร้สาย (สภาพดี 90%)'), findsNothing);
    expect(find.text('โคมไฟตั้งโต๊ะหอพัก'), findsNothing);

    // พิมพ์คำค้นหาที่ไม่ตรงกับสินค้าใดเลย
    await tester.enterText(find.byType(TextField), 'ไม่มีสินค้านี้');
    await tester.pumpAndSettle();

    expect(find.textContaining('ไม่พบสินค้าที่ค้นหา'), findsOneWidget);
  });

  testWidgets('โจทย์ที่ 2 & 3: ปุ่มล้างรายการโปรดและการแสดง Dialog ยืนยัน', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    // 1. กดบันทึกสินค้า 2 ชิ้น
    final saveButtons = find.widgetWithText(ElevatedButton, 'บันทึก');
    await tester.tap(saveButtons.at(0));
    await tester.pumpAndSettle();
    await tester.tap(saveButtons.at(1));
    await tester.pumpAndSettle();

    // ตรวจสอบว่า Badge บน AppBar แสดงเลข 2
    expect(find.text('2'), findsOneWidget);

    // 2. กดเปิดหน้า FavoritesPage
    await tester.tap(find.byTooltip('ดูรายการโปรด'));
    await tester.pumpAndSettle();

    // ตรวจสอบว่ามีปุ่ม "ล้างรายการโปรดทั้งหมด" แสดงขึ้นมา (เนื่องจากมีสินค้า > 0 รายการ)
    final clearButton = find.widgetWithText(ElevatedButton, 'ล้างรายการโปรดทั้งหมด');
    expect(clearButton, findsOneWidget);

    // 3. กดปุ่มล้างรายการโปรดทั้งหมด -> แสดง Dialog ยืนยัน
    await tester.tap(clearButton);
    await tester.pumpAndSettle();

    expect(find.text('ยืนยันการล้างรายการโปรด'), findsOneWidget);
    expect(find.text('คุณต้องการล้างรายการโปรดทั้งหมดใช่หรือไม่?'), findsOneWidget);

    // 4. กดปุ่ม "ยกเลิก" ใน Dialog -> รายการโปรดยังอยู่
    await tester.tap(find.text('ยกเลิก'));
    await tester.pumpAndSettle();
    expect(find.text('จำนวนรายการ: 2 รายการ'), findsOneWidget);

    // 5. กดปุ่มล้างรายการโปรดทั้งหมดอีกครั้ง -> กด "ยืนยัน"
    await tester.tap(clearButton);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'ยืนยัน'));
    await tester.pumpAndSettle();

    // 6. ตรวจสอบว่ารายการโปรดถูกล้างหมดแล้ว และปุ่มล้างรายการโปรดถูกซ่อนไป
    expect(find.text('ยังไม่มีรายการโปรด'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'ล้างรายการโปรดทั้งหมด'), findsNothing);
  });
}
