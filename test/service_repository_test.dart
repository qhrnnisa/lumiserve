import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiserve/services/service_repository.dart';

/// CRUD tests against FakeFirebaseFirestore — no live Firebase needed.
void main() {
  late FakeFirebaseFirestore db;
  late ServiceRepository repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = ServiceRepository(db);
  });

  Future<String> addSample({String owner = 'user-1', String title = 'Tutoring'}) {
    return repo.createService(
      ownerId: owner,
      title: '  $title  ',
      description: 'Weekly maths tutoring sessions.',
      iconKey: 'tutor',
      colorValue: 0xFF2F80ED,
    );
  }

  test('Create + Read: a new service appears in the list (trimmed)', () async {
    final id = await addSample();
    final items = await repo.watchServices('user-1').first;

    expect(items, hasLength(1));
    expect(items.first.id, id);
    expect(items.first.title, 'Tutoring');
    expect(items.first.iconKey, 'tutor');
    expect(items.first.ownerId, 'user-1');
  });

  test('Read: only the owner\'s services are returned', () async {
    await addSample(owner: 'user-1', title: 'Mine');
    await addSample(owner: 'user-2', title: 'Not mine');

    final items = await repo.watchServices('user-1').first;
    expect(items.map((s) => s.title), ['Mine']);
  });

  test('Update: changes are saved', () async {
    final id = await addSample();
    await repo.updateService(
      id: id,
      title: 'Advanced Tutoring',
      description: 'Updated description text.',
      iconKey: 'code',
      colorValue: 0xFFE0457B,
    );

    final doc = await db.collection(ServiceRepository.collectionPath).doc(id).get();
    expect(doc.data()!['title'], 'Advanced Tutoring');
    expect(doc.data()!['iconKey'], 'code');
    expect(doc.data()!['colorValue'], 0xFFE0457B);
  });

  test('Delete: the service is removed', () async {
    final id = await addSample();
    await repo.deleteService(id);

    final items = await repo.watchServices('user-1').first;
    expect(items, isEmpty);
  });
}
