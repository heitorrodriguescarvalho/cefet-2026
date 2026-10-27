import 'package:hive/hive.dart';
import 'package:netflix/src/data/services/local_storage_service.dart';
import 'package:netflix/src/models/account_profile.dart';

class ProfilesRepository {
  final LocalStorageService db = LocalStorageService.instance;

  Future<List<AccountProfile>> getProfiles(String email) async {
    final box = Hive.box(LocalStorageService.profileTable);
    final profiles = box.get(email);

    if (profiles != null) {
      return (profiles as List).map((e) => AccountProfile.fromMap(e)).toList();
    }
  }

  Future<void> saveProfiles(String email, List<AccountProfile> profiles) async {
    final box = Hive.box(LocalStorageService.profileTable);
    await box.put(email, profiles.map((e) => e.toMap()));
  }
}
