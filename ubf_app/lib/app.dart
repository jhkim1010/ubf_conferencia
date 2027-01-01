import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'core/utils/api_client.dart';
import 'core/providers/locale_provider.dart';
import 'core/utils/join_link.dart';
import 'core/utils/join_query_cleanup.dart';
import 'l10n/app_localizations.dart';
import 'features/dashboard/screens/cancelled_screen.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/profile_setup_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/home/screens/my_home_screen.dart';
import 'features/program/screens/become_leader_screen.dart';
import 'features/program/screens/ledger_screen.dart';
import 'features/program/screens/create_program_screen.dart';
import 'features/program/screens/program_created_screen.dart';
import 'features/registration/screens/registration_flow_screen.dart';
import 'features/registration/screens/summary_screen.dart';
import 'features/dashboard/screens/dashboard_screen.dart';
import 'features/dashboard/screens/readiness_screen.dart';
import 'features/dashboard/screens/meal_restrictions_screen.dart';
import 'features/library/screens/library_screen.dart';
import 'features/cards/screens/my_card_screen.dart';
import 'features/cards/screens/qr_show_screen.dart';
import 'features/cards/screens/qr_scan_screen.dart';
import 'features/cards/screens/friends_screen.dart';
import 'features/cards/screens/friend_detail_screen.dart';
import 'features/cards/screens/card_privacy_screen.dart';
import 'features/dashboard/screens/discounts_screen.dart';
import 'features/schedule/screens/schedule_screen.dart';
import 'features/sos/screens/sos_screen.dart';
import 'features/program/screens/immigration_card_screen.dart';
import 'features/program/screens/edit_program_screen.dart';
import 'features/program/screens/program_admins_screen.dart';
import 'features/dashboard/screens/announce_screen.dart';
import 'features/program/screens/my_programs_screen.dart';
import 'features/setup/screens/setup_screen.dart';
import 'features/assignment/screens/assignment_screen.dart';
import 'features/transport/screens/dispatch_screen.dart';
import 'features/transport/screens/my_transport_screen.dart';
import 'features/transport/screens/tour_flights_screen.dart';

class UbfApp extends ConsumerStatefulWidget {
  const UbfApp({super.key});

  @override
  ConsumerState<UbfApp> createState() => _UbfAppState();
}

class _UbfAppState extends ConsumerState<UbfApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      initialLocation: '/home',
      redirect: (_, state) {
        // 초대 링크(?program=<uuid>)로 들어왔으면 목적지를 기억해 둔다.
        //
        // **인증 검사보다 먼저 본다.** 처음 오는 사람은 반드시 로그인과
        // 프로필 입력을 지나가는데, 그 사이에 주소가 갈아치워지므로
        // 여기서 붙잡지 않으면 목적지를 잃고 결국 UUID 를 손으로 묻게 된다.
        final fromLink = programIdFromQuery(state.uri.queryParameters);
        if (fromLink != null) PendingJoin.remember(fromLink);

        final auth = ref.read(authProvider);
        if (auth.isLoading) return '/loading';

        final loc = state.matchedLocation;

        // 비로그인 → 로그인 화면
        if (!auth.isLoggedIn) {
          return loc == '/login' ? null : '/login';
        }

        // 로그인 + 프로필 미완성 → 프로필 입력 화면
        if (!auth.profileCompleted) {
          return loc == '/profile-setup' ? null : '/profile-setup';
        }

        // 준비가 끝났으면 기억해 둔 수양회로 곧장 보낸다.
        // take() 는 꺼내면서 지운다 — 남겨 두면 이후에 홈으로 가려 할 때마다
        // 등록 화면으로 끌려간다.
        if (PendingJoin.isPending) {
          final id = PendingJoin.take();
          if (id != null) {
            // 다 썼으니 주소에서도 지운다. 남겨 두면 새로고침할 때마다
            // 여기로 다시 끌려온다(웹은 해시 전략이라 쿼리가 계속 남는다).
            clearJoinQuery();
            return '/registration/$id';
          }
        }

        // 로그인 + 프로필 완료 → 불필요한 화면에서 홈으로
        if (loc == '/login' || loc == '/profile-setup' || loc == '/loading') {
          return '/home';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/loading',
          builder: (_, _) =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
        ),
        GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
        GoRoute(
          path: '/profile-setup',
          builder: (_, _) => const ProfileSetupScreen(),
        ),
        GoRoute(
          path: '/become-leader',
          builder: (_, s) =>
              BecomeLeaderScreen(chapterInfo: s.extra as Map<String, dynamic>?),
        ),
        GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
        // 관리자가 참석자로서 보는 홈(2027-01) — 휴대폰 관리자 화면 맨 위 단추.
        GoRoute(path: '/my-home', builder: (_, _) => const MyHomeScreen()),
        GoRoute(
          path: '/leader/create-program',
          builder: (_, _) => const CreateProgramScreen(),
        ),
        GoRoute(
          path: '/leader/programs',
          builder: (_, _) => const MyProgramsScreen(),
        ),
        GoRoute(
          path: '/leader/program/:id/created',
          builder: (_, s) =>
              ProgramCreatedScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/leader/program/:id/dashboard',
          builder: (_, s) =>
              DashboardScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/leader/program/:id/readiness',
          builder: (_, s) =>
              ReadinessScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/leader/program/:id/meals',
          builder: (_, s) =>
              MealRestrictionsScreen(programId: s.pathParameters['id']!),
        ),
        // 자료실. 담당자용(관리 가능)과 참가자용(보기)을 경로로 나눈다 —
        // 화면은 하나지만 권한이 다르고, 참가자에게 관리 버튼이 보이면 안 된다.
        // 수양회 장부(053) — 지원·지출과 남은 돈.
        GoRoute(
          path: '/leader/program/:id/ledger',
          builder: (_, s) => LedgerScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/leader/program/:id/library',
          builder: (_, s) =>
              LibraryScreen(programId: s.pathParameters['id']!, isAdmin: true),
        ),
        GoRoute(
          path: '/program/:id/library',
          builder: (_, s) => LibraryScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/leader/program/:id/discounts',
          builder: (_, s) =>
              DiscountsScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/leader/program/:id/edit',
          builder: (_, s) =>
              EditProgramScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/leader/program/:id/announce',
          builder: (_, s) => AnnounceScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/leader/program/:id/admins',
          builder: (_, s) =>
              ProgramAdminsScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/leader/program/:id/setup',
          builder: (_, s) => SetupScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/leader/program/:id/assign',
          builder: (_, s) => AssignmentScreen(
            programId: s.pathParameters['id']!,
            initialTab: int.tryParse(s.uri.queryParameters['tab'] ?? '') ?? 0,
          ),
        ),
        GoRoute(
          path: '/leader/program/:id/dispatch',
          builder: (_, s) => DispatchScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/leader/program/:id/cancelled',
          builder: (_, s) =>
              CancelledScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/leader/program/:id/tour-flights',
          builder: (_, s) =>
              TourFlightsScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/program/:id/my-transport',
          builder: (_, s) =>
              MyTransportScreen(programId: s.pathParameters['id']!),
        ),
        // QR 나눔(031)
        GoRoute(path: '/cards', builder: (_, _) => const FriendsScreen()),
        GoRoute(path: '/cards/me', builder: (_, _) => const MyCardScreen()),
        GoRoute(path: '/cards/qr', builder: (_, _) => const QrShowScreen()),
        GoRoute(path: '/cards/scan', builder: (_, _) => const QrScanScreen()),
        GoRoute(
          path: '/cards/privacy',
          builder: (_, _) => const CardPrivacyScreen(),
        ),
        GoRoute(
          path: '/cards/friend',
          builder: (_, s) =>
              FriendDetailScreen(row: s.extra! as Map<String, dynamic>),
        ),
        GoRoute(
          path: '/registration/:id',
          builder: (_, s) =>
              RegistrationFlowScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/registration/:id/summary',
          builder: (_, s) => SummaryScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/program/:id/schedule',
          builder: (_, s) => ScheduleScreen(programId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/sos/:programId',
          builder: (_, s) =>
              SosScreen(programId: s.pathParameters['programId']!),
        ),
        GoRoute(
          path: '/program/:id/immigration',
          builder: (_, s) =>
              ImmigrationCardScreen(programId: s.pathParameters['id']!),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // 인증 상태 변화 시 라우터 리다이렉트 재평가
    ref.listen<AuthState>(authProvider, (_, _) => _router.refresh());

    // 서버가 오류 문구를 어느 언어로 줄지(055). 화면이 고른 언어를 그대로
    // 쓴다 — 기기 언어를 보내면, 앱에서 스페인어를 골라 둔 사람에게
    // 한국어 오류가 간다.
    ApiClient.uiLanguage =
        ref.watch(localeProvider)?.languageCode ??
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      theme: AppTheme.lightTheme,
      routerConfig: _router,
      // 화면 양옆에 숨 쉴 자리. 넓은 화면에서 목록이 가장자리에 딱 붙으면
      // 줄 끝의 버튼(편집·삭제)이 잘려 보이거나 가장자리와 구별되지 않는다.
      //
      // **한 곳에서 준다.** 화면마다 padding 을 늘리면 어떤 화면은 16, 어떤
      // 화면은 20 이 되어 창을 옮길 때마다 들쭉날쭉해진다.
      //
      // 배경색을 함께 칠하는 이유는, 여백만 두면 그 자리에 아무것도 없어
      // 화면 밖이 비쳐 보이기 때문이다.
      builder: (context, child) => ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: child,
        ),
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // 앱 안에서 고른 언어(A002). null 이면 아래 localeResolutionCallback 이
      // 기존대로 기기 언어를 따른다 — 한 번도 고르지 않은 사용자는 종전과 동일하다.
      locale: ref.watch(localeProvider),
      // locale 미지정 → 기기 언어를 따른다. 지원(ko/en/es) 언어면 그 언어,
      // 그 외에는 영어로 폴백.
      localeResolutionCallback: (deviceLocale, supported) {
        if (deviceLocale != null) {
          for (final l in supported) {
            if (l.languageCode == deviceLocale.languageCode) return l;
          }
        }
        return const Locale('en');
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
