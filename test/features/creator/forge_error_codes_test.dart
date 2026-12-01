import 'package:everlore/features/creator/data/creator_repository.dart';
import 'package:everlore/core/network/api_client.dart';
import 'package:everlore/features/creator/state/forge_world_cubit.dart';
import 'package:everlore/features/creator/state/my_worlds_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

const _rest = 'The forge needs rest — only 5 worlds may be crafted per day.';
const _member = 'Only Premium and Creator wielders may forge worlds.';

void main() {
  late ForgeWorldCubit forge;
  late MyWorldsCubit mine;
  setUp(() {
    forge = ForgeWorldCubit();
    mine = MyWorldsCubit(
      fetchPage: ({int page = 1, int limit = 20, String search = ''}) async =>
          const CreatorWorldPage(worlds: [], total: 0, page: 1),
    );
  });
  tearDown(() async {
    await forge.close();
    await mine.close();
  });

  group('by code (message may be in any language)', () {
    test('forge', () {
      expect(
        forge.friendlyError(
          ApiException(
            statusCode: 429,
            message: 'A forja precisa descansar.',
            code: kForgeRateLimitedCode,
          ),
        ),
        _rest,
      );
      expect(
        forge.friendlyError(
          ApiException(
            statusCode: 403,
            message: 'Forjar exige uma assinatura.',
            code: kForgeMembershipCode,
          ),
        ),
        _member,
      );
      // A code the app does not word itself passes the server's text through.
      expect(
        forge.friendlyError(
          ApiException(
            statusCode: 400,
            message: 'Texto do servidor',
            code: 'other',
          ),
        ),
        'Texto do servidor',
      );
    });
    test('my worlds', () {
      expect(
        mine.friendlyError(
          ApiException(
            statusCode: 429,
            message: 'qualquer',
            code: kForgeRateLimitedCode,
          ),
        ),
        _rest,
      );
      expect(
        mine.friendlyError(
          ApiException(
            statusCode: 400,
            message: 'Texto do servidor',
            code: 'other',
          ),
        ),
        'Texto do servidor',
      );
    });
  });

  group('no code: today\'s English match still works', () {
    test('forge', () {
      expect(
        forge.friendlyError(
          ApiException(
            statusCode: 429,
            message: 'Template creation rate limit hit',
          ),
        ),
        _rest,
      );
      expect(
        forge.friendlyError(
          ApiException(
            statusCode: 403,
            message: 'Forging needs a Premium or Creator membership.',
          ),
        ),
        _member,
      );
    });
    test('my worlds', () {
      expect(
        mine.friendlyError(
          ApiException(
            statusCode: 429,
            message: 'Template creation rate limit hit',
          ),
        ),
        _rest,
      );
    });
  });
}
