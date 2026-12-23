part of 'database.dart';

/// Pharmacy orders, and barcodes linked to a drug.
extension PharmacyStore on AppDatabase {
  Stream<List<PharmacyOrder>> watchOrders() => (select(
    pharmacyOrders,
  )..orderBy([(o) => OrderingTerm(expression: o.id)])).watch();

  Future<int> addOrder(
    int boxId, {
    required int count,
    int? size,
    required DateTime orderedOn,
  }) async {
    final box = await (select(
      drugBoxes,
    )..where((b) => b.id.equals(boxId))).getSingle();
    return into(pharmacyOrders).insert(
      PharmacyOrdersCompanion.insert(
        drugId: box.drugId,
        boxId: boxId,
        count: count,
        size: Value(size),
        orderedOn: dateOf(orderedOn),
      ),
    );
  }

  /// « Commande récupérée »: the boxes go in reserve, the order is gone.
  Future<void> pickUpOrder(int orderId) => transaction(() async {
    final order = await (select(
      pharmacyOrders,
    )..where((o) => o.id.equals(orderId))).getSingle();
    final box = await (select(
      drugBoxes,
    )..where((b) => b.id.equals(order.boxId))).getSingle();
    final size = order.size ?? box.size ?? reserveOf(box).firstOrNull;
    if (size != null) {
      await addBoxes(order.boxId, count: order.count, size: size);
    }
    await (delete(pharmacyOrders)..where((o) => o.id.equals(orderId))).go();
  });

  Future<void> deleteOrder(int orderId) =>
      (delete(pharmacyOrders)..where((o) => o.id.equals(orderId))).go();

  /// A barcode outside the drug database linked to one of the user's
  /// products, kept on the phone only.
  Future<void> linkCode(
    String code, {
    required int drugId,
    int? boxId,
    required DateTime now,
  }) => into(scannedCodes).insertOnConflictUpdate(
    ScannedCodesCompanion.insert(
      code: code,
      drugId: drugId,
      boxId: Value(boxId),
      createdAt: now,
    ),
  );

  Future<ScannedCode?> codeLink(String code) => (select(
    scannedCodes,
  )..where((c) => c.code.equals(code))).getSingleOrNull();

  Stream<List<ScannedCode>> watchCodesOf(int drugId) =>
      (select(scannedCodes)..where((c) => c.drugId.equals(drugId))).watch();

  Future<void> deleteCode(String code) =>
      (delete(scannedCodes)..where((c) => c.code.equals(code))).go();
}
