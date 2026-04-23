import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

part 'training_plan_isar.g.dart';

// Ein Datensatz mit dem gesamten Plan als JSON (für Isar)
@Collection()
class TrainingPlanSnapshot {
  Id id = 0;
  late String jsonPayload;
}

const int _kTrainingPlanSnapshotId = 0;

Future<Isar> openTrainingPlanIsar() async {
  final dir = await getApplicationSupportDirectory();
  return Isar.open(
    [TrainingPlanSnapshotSchema],
    directory: dir.path,
    name: 'training_plan',
  );
}

Future<String?> readTrainingPlanJson(Isar isar) async {
  final snap = await isar.trainingPlanSnapshots.get(_kTrainingPlanSnapshotId);
  if (snap == null) {
    return null;
  }
  return snap.jsonPayload;
}

Future<void> writeTrainingPlanJson(Isar isar, String jsonPayload) async {
  await isar.writeTxn(() async {
    await isar.trainingPlanSnapshots.put(
      TrainingPlanSnapshot()
        ..id = _kTrainingPlanSnapshotId
        ..jsonPayload = jsonPayload,
    );
  });
}
