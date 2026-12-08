import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xmux/app.dart';
import 'package:xmux/business/campus/campus_page.dart';
import 'package:xmux/business/forum/new_thread.dart';
import 'package:xmux/business/init/login_page.dart';
import 'package:xmux/business/redux/action/action.dart';
import 'package:xmux/business/redux/state/state.dart';
import 'package:xmux/business/redux/store.dart';
import 'package:xmux/foundation/router/router.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  test('restores a saved user profile and Moodle assignments', () {
    final course = {
      'id': 42,
      'fullname': 'Mathematics',
      'shortname': 'MAT',
      'assignments': [
        {
          'id': 3,
          'name': 'Homework',
          'duedate': 1700100000,
          'allowsubmissionsfromdate': 1700000000,
          'intro': 'Chapter 2',
          'introattachments': [],
        },
      ],
    };
    final state = AppState.fromJson({
      'user': {
        'campusId': 'abc1234567',
        'password': 'fixture',
        'profile': {'displayName': 'Student'},
      },
      'queries': {
        'assignments': [course],
      },
    });

    expect(state.user.isSignedIn, isTrue);
    expect(state.user.profile.displayName, 'Student');
    expect(state.queries.assignments.single.assignments.single.id, 3);
    final saved = jsonDecode(jsonEncode(state)) as Map<String, dynamic>;
    expect(saved['queries']['assignments'], [course]);
    expect(saved['user']['profile']['displayName'], 'Student');
  });

  testWidgets(
    'preserves Chinese login, campus navigation and Markdown previews',
    (tester) async {
      addTearDown(() => store.dispatch(RestoreAction(AppState())));

      store.dispatch(RestoreAction(AppState()));
      router.go('/campus');
      await tester.pumpWidget(const App());
      await tester
          .element(find.byType(MaterialApp))
          .setLocale(const Locale('zh', 'CN'));
      await tester.pump();
      store.dispatch(InitializedAction());
      await tester.pumpAndSettle();

      final login = find.byType(LoginPage);
      expect(login, findsOneWidget);
      expect(
        MaterialLocalizations.of(tester.element(login)).cancelButtonLabel,
        '取消',
      );
      expect(find.text('登录'), findsOneWidget);
      await tester.tap(find.text('登录'));
      await tester.pumpAndSettle();
      expect(find.text('格式不正确。'), findsOneWidget);

      store.dispatch(
        RestoreAction(
          AppState(
            isInitialized: true,
            user: UserState(campusId: 'abc1234567', password: 'fixture'),
          ),
        ),
      );
      router.go('/campus');
      await tester.pumpAndSettle();
      expect(find.byType(CampusPage), findsOneWidget);
      expect(find.text('GPA 计算器'), findsOneWidget);

      final navigator = Navigator.of(tester.element(find.byType(CampusPage)));
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const NewThreadPage(forumId: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).last,
        '**Preview text**',
      );
      final toggle = find.byType(SwitchListTile);
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(MarkdownBody),
          matching: find.text('Preview text', findRichText: true),
        ),
        findsOneWidget,
      );
    },
  );
}
