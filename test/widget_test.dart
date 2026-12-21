import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ibnsina_app/core/network/api_client.dart';
import 'package:ibnsina_app/core/network/api_exception.dart';
import 'package:ibnsina_app/core/network/token_storage.dart';
import 'package:ibnsina_app/core/utils/formatters.dart';
import 'package:ibnsina_app/core/utils/validators.dart';
import 'package:ibnsina_app/main.dart';
import 'package:ibnsina_app/models/category.dart';
import 'package:ibnsina_app/models/user.dart';
import 'package:ibnsina_app/providers/auth_provider.dart';
import 'package:ibnsina_app/services/auth_service.dart';
import 'package:ibnsina_app/services/category_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemoryTokenStorage extends TokenStorage {
  String? _access;
  String? _refresh;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
  }

  @override
  Future<String?> getAccessToken() async => _access;

  @override
  Future<String?> getRefreshToken() async => _refresh;

  @override
  Future<void> clearTokens() async {
    _access = null;
    _refresh = null;
  }
}

class _FakeCategoryService extends CategoryService {
  _FakeCategoryService(this.items)
      : super(ApiClient(tokenStorage: _InMemoryTokenStorage()));

  final List<Category> items;

  @override
  Future<List<Category>> getAll() async => items;
}

class _FakeAuthService extends AuthService {
  _FakeAuthService({this.meError, this.meUser})
      : super(ApiClient(tokenStorage: _InMemoryTokenStorage()));

  final ApiException? meError;
  final User? meUser;

  @override
  Future<User> getMe() async {
    if (meError != null) throw meError!;
    return meUser!;
  }
}

void main() {
  setUpAll(() {
    // Prevent network font fetches during headless widget tests.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('Formatters.price uses EGP prefix and two decimals', () {
    expect(Formatters.price(38), 'EGP 38.00');
    expect(Formatters.price(215.5), 'EGP 215.50');
  });

  test('Validators match backend password and optional phone rules', () {
    expect(Validators.registerPassword('Passw0rd!'), isNull);
    expect(Validators.registerPassword('weakpass'), isNotNull);
    expect(Validators.registerPassword('NoSpecial1'), isNotNull);

    expect(Validators.optionalPhone(''), isNull);
    expect(Validators.optionalPhone('+20 100-123-4567'), isNull);
    expect(Validators.optionalPhone('1234'), isNotNull);
  });

  testWidgets('First launch shows Onboarding -> Login -> Guest CustomerShell',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _InMemoryTokenStorage();
    final apiClient = ApiClient(tokenStorage: storage);
    final authProvider = AuthProvider(
      authService: _FakeAuthService(),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    await authProvider.init();

    final categoryService = _FakeCategoryService(const [
      Category(id: 1, name: 'Pain Relief', description: 'Tablets and syrups'),
    ]);

    await tester.pumpWidget(
      IbnSinaApp(
        authProvider: authProvider,
        categoryService: categoryService,
      ),
    );
    await tester.pumpAndSettle();

    // Onboarding slide 1 appears on first launch
    expect(find.text('Medicines and health products, delivered'), findsOneWidget);

    // Skip onboarding -> lands on Login
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    // Skip Login -> lands on Guest CustomerShell with live categories
    await tester.tap(find.text('Skip and browse products'));
    await tester.pumpAndSettle();
    expect(find.text('Browsing as guest'), findsOneWidget);
    expect(find.text('Pain Relief'), findsOneWidget);
  });

  testWidgets(
      'Startup offline error keeps tokens and offers Retry / Continue as guest',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
    final storage = _InMemoryTokenStorage();
    await storage.saveTokens(
      accessToken: 'stored-access',
      refreshToken: 'stored-refresh',
    );
    final apiClient = ApiClient(tokenStorage: storage);
    final authProvider = AuthProvider(
      authService: _FakeAuthService(
        meError: const ApiException(
          message: 'Cannot reach the server.',
        ),
      ),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    await authProvider.init();

    await tester.pumpWidget(
      IbnSinaApp(
        authProvider: authProvider,
        categoryService: _FakeCategoryService(const []),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Could not restore your session'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);

    // Stored tokens must remain intact on non-401 network errors
    expect(await storage.getRefreshToken(), 'stored-refresh');

    // Tapping Continue as guest opens CustomerShell without wiping tokens
    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    expect(find.text('Browsing as guest'), findsOneWidget);
    expect(await storage.getRefreshToken(), 'stored-refresh');
  });

  testWidgets('Admin session lands on AdminShell and switches to shopping',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
    final storage = _InMemoryTokenStorage();
    await storage.saveTokens(
      accessToken: 'admin-access',
      refreshToken: 'admin-refresh',
    );
    final apiClient = ApiClient(tokenStorage: storage);
    final authProvider = AuthProvider(
      authService: _FakeAuthService(
        meUser: User(
          id: 1,
          fullName: 'IbnSina Admin',
          email: 'admin@ibnsina.com',
          role: 'Admin',
          createdAt: DateTime.utc(2026, 12, 1),
        ),
      ),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    await authProvider.init();

    await tester.pumpWidget(
      IbnSinaApp(
        authProvider: authProvider,
        categoryService: _FakeCategoryService(const []),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Admin Portal'), findsOneWidget);
    expect(find.text('IbnSina Admin'), findsOneWidget);

    await tester.tap(find.text('Switch to shopping'));
    await tester.pumpAndSettle();
    expect(find.text('Back to admin'), findsOneWidget);
  });
}
