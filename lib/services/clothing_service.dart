import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/clothing.dart';

class ClothingService {
  final _col = FirebaseFirestore.instance.collection('clothes');

  Stream<List<Clothing>> watchAll() {
    return _col.snapshots().map(
          (snap) => snap.docs.map((d) => Clothing.fromDoc(d)).toList(),
        );
  }
}