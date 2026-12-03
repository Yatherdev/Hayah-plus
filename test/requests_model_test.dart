import 'package:flutter_test/flutter_test.dart';
import 'package:hayah/Model/requests_model.dart';

void main() {
  group('RequestModel', () {
    test('fromMap parses a full request row', () {
      final request = RequestModel.fromMap({
        'id': 'req-1',
        'from_uid': 'u1',
        'to_uid': 'u2',
        'blood_type': '+O',
        'message': 'طلب تبرع',
        'status': 'pending',
        'timestamp': '2026-01-01T10:00:00Z',
        'updated_at': '2026-01-01T11:00:00Z',
        'from_name': 'أحمد محمد',
        'from_governorate': 'القاهرة',
        'from_center': 'وسط البلد',
        'from_village': 'التحرير',
        'to_name': 'سارة علي',
        'to_governorate': 'الإسكندرية',
        'to_center': 'سيدي بشر',
        'to_village': 'المنتزه',
        'patient_name': 'مريض',
        'hospital_name': 'مستشفى',
        'bags_count': 3,
        'remaining_bags': 2,
      });

      expect(request.id, 'req-1');
      expect(request.status, 'pending');
      expect(request.bagsCount, 3);
      expect(request.remainingBags, 2);
      expect(request.patientName, 'مريض');
    });

    test('fromMap applies defaults for missing optional fields', () {
      final request = RequestModel.fromMap({
        'id': 'req-2',
        'from_uid': 'u1',
        'to_uid': 'u2',
        'blood_type': '-A',
        'message': '',
        'status': 'pending',
        'timestamp': '2026-01-01T10:00:00Z',
      });

      expect(request.bagsCount, 1);
      expect(request.remainingBags, 1);
      expect(request.patientName, isNull);
      expect(request.updatedAt, request.timestamp);
    });

    test('toMap emits snake_case keys used by Supabase', () {
      final request = RequestModel(
        id: '',
        fromUid: 'u1',
        toUid: 'u2',
        bloodType: '+B',
        message: 'msg',
        status: 'pending',
        timestamp: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        fromName: 'a b',
        fromGovernorate: 'g',
        fromCenter: 'c',
        fromVillage: 'v',
        toName: 'x y',
        toGovernorate: 'g2',
        toCenter: 'c2',
        toVillage: 'v2',
        bagsCount: 2,
        remainingBags: 2,
      );

      final map = request.toMap();
      expect(map['from_uid'], 'u1');
      expect(map['to_uid'], 'u2');
      expect(map['bags_count'], 2);
      expect(map['remaining_bags'], 2);
      expect(map.containsKey('patient_name'), isFalse);
    });
  });
}
