import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/app/di.dart';
import 'package:greenhub/features/session/session_cubit.dart';
import 'package:greenhub/features/session/session_state.dart';
import 'package:greenhub/features/shared/network/network_cubit.dart';
import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:greenhub/features/shared/theme/app_theme.dart';
import 'package:greenhub/features/shared/widgets/network_banner.dart';
import 'package:material_ui/material_ui.dart';

/// Корінь застосунку: глобальні кубіти + навігація за станом сесії.
class GreenHubApp extends StatelessWidget {
  const GreenHubApp({super.key});

  static final _navigator = GlobalKey<NavigatorState>();
  static final _messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  Widget build(BuildContext context) {
    final session = getIt<SessionCubit>();
    final routes = AppRoutes.table();
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: session),
        BlocProvider.value(value: getIt<NetworkCubit>()),
      ],
      child: BlocListener<SessionCubit, SessionState>(
        listenWhen: (a, b) => a.status != b.status,
        listener: _onSessionChanged,
        child: MaterialApp(
          title: 'GreenHub',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          navigatorKey: _navigator,
          scaffoldMessengerKey: _messenger,
          initialRoute: session.state.isAuthenticated
              ? AppRoutes.dashboard
              : AppRoutes.login,
          routes: routes,
          onGenerateInitialRoutes: (name) => [
            MaterialPageRoute<void>(
              builder: routes[name] ?? routes[AppRoutes.login]!,
              settings: RouteSettings(name: name),
            ),
          ],
          builder: (_, child) =>
              NetworkBanner(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }

  /// Вхід → головний екран; вихід або прострочена сесія → екран входу.
  static void _onSessionChanged(BuildContext context, SessionState state) {
    if (state.status == SessionStatus.unknown) return;
    _navigator.currentState?.pushNamedAndRemoveUntil(
      state.isAuthenticated ? AppRoutes.dashboard : AppRoutes.login,
      (_) => false,
    );
    final notice = state.notice;
    if (notice != null) {
      _messenger.currentState?.showSnackBar(
        SnackBar(
          content: Text(notice.message),
          backgroundColor: notice.isError ? AppColors.danger : null,
        ),
      );
    }
  }
}
