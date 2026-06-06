import 'package:firebase_database/firebase_database.dart';

import '../model/field_model.dart';

class FieldRepository {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  Future<List<FieldModel>> getFields() async {
    final snapshot = await _database.child('fields').get();

    if (!snapshot.exists) {
      return [];
    }

    final data = snapshot.value as Map<dynamic, dynamic>;

    final List<FieldModel> fields = [];

    data.forEach((key, value) {
      final field = FieldModel.fromMap(
        key.toString(),
        value as Map<dynamic, dynamic>,
      );

      if (field.isActive) {
        fields.add(field);
      }
    });

    return fields;
  }
}
