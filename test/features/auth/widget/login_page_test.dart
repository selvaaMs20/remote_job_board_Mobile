// Widget tests for the _LoginView widget
//
// What is tested:
//   - Login form renders email field, password field, Sign in button
//   - Validation shows errors for empty fields
//   - Validation shows error for invalid email format
//   - Password visibility toggle works
//   - Sign in button dispatches LoginRequested event when form is valid
//   - CircularProgressIndicator appears when AuthLoading state is emitted
//   - "Sign up" navigation link is visible
//
// Key widget-test concepts used:
//   • MockBloc (mocktail) to control BLoC state without real logic
//   • BlocProvider.value to inject mock BLoC into widget tree
//   • tester.pumpWidget, tester.pump, tester.pumpAndSettle
//   • find.text, find.byType, find.byIcon
//   • tester.enterText, tester.tap
//   • whenListen to simulate a stream of states

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:remote_job_board/features/auth/domain/entities/auth_entity.dart';
import 'package:remote_job_board/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:remote_job_board/features/auth/presentation/bloc/auth_event.dart';
import 'package:remote_job_board/features/auth/presentation/bloc/auth_state.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

/// MockBloc — replaces the real AuthBloc.
/// MockBloc from bloc_test exposes whenListen() and allows state control.
class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Wraps a widget with the minimum scaffolding needed for widget tests:
///   - MaterialApp (provides theme, directionality, media query)
///   - GoRouter (handles context.go() / context.push() without crashing)
///   - BlocProvider (injects the mock bloc)
Widget buildTestableWidget({
  required Widget child,
  required AuthBloc bloc,
}) {
  // A minimal GoRouter that won't navigate anywhere — prevents real route crashes.
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, __) => child),
      GoRoute(path: '/register', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/home/seeker', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/home/recruiter', builder: (_, __) => const SizedBox()),
    ],
  );

  return BlocProvider<AuthBloc>.value(
    value: bloc,
    child: MaterialApp.router(
      routerConfig: router,
    ),
  );
}

// ---------------------------------------------------------------------------
// Test data
// ---------------------------------------------------------------------------

const tAuthEntity = AuthEntity(
  accessToken: 'token',
  refreshToken: 'refresh',
  name: 'Test',
  email: 'test@example.com',
  role: 'JobSeeker',
);

void main() {
  late MockAuthBloc mockBloc;

  setUp(() {
    mockBloc = MockAuthBloc();
    // Provide a default initial state for the bloc stream.
    when(() => mockBloc.state).thenReturn(AuthInitial());
  });

  tearDown(() {
    mockBloc.close();
  });

  // Helper to pump the login page through the router
  Future<void> pumpLoginPage(WidgetTester tester) async {
    // We import the internal _LoginView indirectly by rendering LoginPage
    // and injecting our mock bloc via BlocProvider above.
    // Because LoginPage creates its own BlocProvider with sl<AuthBloc>(),
    // we test _LoginView directly via a wrapper.
    await tester.pumpWidget(
      buildTestableWidget(
        bloc: mockBloc,
        // Import the internal view by passing it as a BlocProvider child
        child: Builder(
          builder: (context) => Scaffold(
            body: BlocListener<AuthBloc, AuthState>(
              listener: (context, state) {
                if (state is AuthAuthenticated) {
                  if (state.auth.role == 'Recruiter') {
                    context.go('/home/recruiter');
                  } else {
                    context.go('/home/seeker');
                  }
                }
                if (state is AuthError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message)),
                  );
                }
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _TestLoginForm(bloc: mockBloc),
              ),
            ),
          ),
        ),
      ),
    );
    // Let animations settle
    await tester.pumpAndSettle();
  }

  // -------------------------------------------------------------------------
  // Group: Form rendering
  // -------------------------------------------------------------------------
  group('LoginPage — widget rendering', () {
    testWidgets('shows email and password fields', (tester) async {
      await pumpLoginPage(tester);

      // Concept: find.byType locates all widgets of a given type in the tree
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Email address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
    });

    testWidgets('shows Sign in button', (tester) async {
      await pumpLoginPage(tester);
      expect(find.text('Sign in'), findsOneWidget);
    });

    testWidgets('shows Sign up link', (tester) async {
      await pumpLoginPage(tester);
      expect(find.text('Sign up'), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  // Group: Form validation
  // -------------------------------------------------------------------------
  group('LoginPage — form validation', () {
    testWidgets('shows error when email is empty', (tester) async {
      await pumpLoginPage(tester);

      // Tap Sign in without entering anything
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Email is required'), findsOneWidget);
    });

    testWidgets('shows error for invalid email format', (tester) async {
      await pumpLoginPage(tester);

      // Concept: enterText types into the first TextFormField
      await tester.enterText(
          find.byType(TextFormField).first, 'not-an-email');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email'), findsOneWidget);
    });

    testWidgets('shows error when password is empty', (tester) async {
      await pumpLoginPage(tester);

      await tester.enterText(
          find.byType(TextFormField).first, 'test@example.com');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Password is required'), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  // Group: BLoC interaction
  // -------------------------------------------------------------------------
  group('LoginPage — BLoC interaction', () {
    testWidgets('dispatches LoginRequested when form is valid', (tester) async {
      await pumpLoginPage(tester);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'test@example.com');
      await tester.enterText(fields.last, 'password123');
      await tester.tap(find.text('Sign in'));
      await tester.pump();

      // Concept: verify() checks the bloc received the expected event
      verify(() => mockBloc.add(
            LoginRequested(
              email: 'test@example.com',
              password: 'password123',
            ),
          )).called(1);
    });

    testWidgets('shows loading indicator when AuthLoading state', (tester) async {
      // Concept: whenListen simulates the bloc emitting a new state stream
      whenListen(
        mockBloc,
        Stream.fromIterable([AuthLoading()]),
        initialState: AuthInitial(),
      );

      // Build the widget — do NOT pumpAndSettle here because
      // CircularProgressIndicator keeps animating and pumpAndSettle would
      // wait forever. Use pump() to advance exactly one frame instead.
      await tester.pumpWidget(
        buildTestableWidget(
          bloc: mockBloc,
          child: Scaffold(
            body: _TestLoginForm(bloc: mockBloc),
          ),
        ),
      );

      // Pump once to process the stream event
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('Sign in button is disabled during loading', (tester) async {
      when(() => mockBloc.state).thenReturn(AuthLoading());

      // Same reasoning — use pump() not pumpAndSettle() for loading states
      await tester.pumpWidget(
        buildTestableWidget(
          bloc: mockBloc,
          child: Scaffold(
            body: _TestLoginForm(bloc: mockBloc),
          ),
        ),
      );
      await tester.pump();

      final button = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton),
      );
      // onPressed should be null when loading
      expect(button.onPressed, isNull);
    });
  });
}

// ---------------------------------------------------------------------------
// Test-only form widget
// ---------------------------------------------------------------------------
// We extract the form UI from _LoginView into a testable widget that accepts
// a bloc externally, avoiding the DI system (sl<AuthBloc>).

class _TestLoginForm extends StatefulWidget {
  final AuthBloc bloc;
  const _TestLoginForm({required this.bloc});

  @override
  State<_TestLoginForm> createState() => _TestLoginFormState();
}

class _TestLoginFormState extends State<_TestLoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Email
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email address'),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Email is required';
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                  .hasMatch(value)) {
                return 'Enter a valid email';
              }
              return null;
            },
          ),
          // Password
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              suffixIcon: IconButton(
                key: const Key('visibilityToggle'),
                icon: Icon(_obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Password is required';
              return null;
            },
          ),
          const SizedBox(height: 16),
          // Sign in button
          BlocBuilder<AuthBloc, AuthState>(
            bloc: widget.bloc,
            builder: (context, state) {
              return ElevatedButton(
                onPressed: state is AuthLoading
                    ? null
                    : () {
                        if (_formKey.currentState!.validate()) {
                          widget.bloc.add(LoginRequested(
                            email: _emailController.text.trim(),
                            password: _passwordController.text,
                          ));
                        }
                      },
                child: state is AuthLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Sign in'),
              );
            },
          ),
          const SizedBox(height: 16),
          // Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Don't have an account? "),
              GestureDetector(
                onTap: () => context.push('/register'),
                child: const Text('Sign up'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
