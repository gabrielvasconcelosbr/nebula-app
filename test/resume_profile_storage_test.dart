import 'package:flutter101/models/resume_profile.dart';
import 'package:flutter101/services/resume_analysis_service.dart';
import 'package:flutter101/services/resume_profile_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ResumeProfileStorage.uidOverride = 'user-a';
  });

  tearDown(() {
    ResumeProfileStorage.uidOverride = null;
  });

  group('ResumeProfileStorage', () {
    test('começa sem perfil salvo', () async {
      expect(await ResumeProfileStorage.hasProfile(), isFalse);
      expect(await ResumeProfileStorage.load(), isNull);
    });

    test('salva e carrega o perfil inteiro', () async {
      final original = sampleResumeProfile().copyWith(level: SkillLevel.advanced);

      await ResumeProfileStorage.save(original);
      final loaded = await ResumeProfileStorage.load();

      expect(await ResumeProfileStorage.hasProfile(), isTrue);
      expect(loaded!.level, SkillLevel.advanced);
      expect(loaded.skills.length, original.skills.length);
      expect(loaded.highlightedCount, 3);
      expect(loaded.focusAreas, original.focusAreas);
    });

    test('guarda o perfil geral do fallback', () async {
      await ResumeProfileStorage.save(const ResumeProfile.generic());
      final loaded = await ResumeProfileStorage.load();

      expect(loaded!.isGeneric, isTrue);
      expect(await ResumeProfileStorage.hasProfile(), isTrue);
    });

    test('salvar de novo substitui o anterior', () async {
      await ResumeProfileStorage.save(sampleResumeProfile());
      await ResumeProfileStorage.save(const ResumeProfile.generic());

      expect((await ResumeProfileStorage.load())!.isGeneric, isTrue);
    });

    test('cada conta tem o seu perfil', () async {
      await ResumeProfileStorage.save(sampleResumeProfile());

      ResumeProfileStorage.uidOverride = 'user-b';
      expect(await ResumeProfileStorage.hasProfile(), isFalse);

      ResumeProfileStorage.uidOverride = 'user-a';
      expect(await ResumeProfileStorage.hasProfile(), isTrue);
    });

    test('clearFor apaga só a conta indicada', () async {
      await ResumeProfileStorage.save(sampleResumeProfile());

      await ResumeProfileStorage.clearFor('user-b');
      expect(await ResumeProfileStorage.hasProfile(), isTrue);

      await ResumeProfileStorage.clearFor('user-a');
      expect(await ResumeProfileStorage.hasProfile(), isFalse);
    });

    test('dados corrompidos são tratados como sem perfil', () async {
      SharedPreferences.setMockInitialValues({'resume_profile_user-a': 'isso não é json'});

      expect(await ResumeProfileStorage.load(), isNull);
      expect(await ResumeProfileStorage.hasProfile(), isFalse);
    });
  });
}
