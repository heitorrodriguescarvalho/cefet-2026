import 'package:flutter/material.dart';
import 'package:resolve_ai/src/core/app_colors.dart';
import 'package:resolve_ai/src/core/constants.dart';
import 'package:resolve_ai/src/core/theme.dart';
import 'package:resolve_ai/src/data/repositories/account_repository.dart';
import 'package:resolve_ai/src/data/repositories/ticket_repository.dart';
import 'package:resolve_ai/src/ui/view_models/login_view_model.dart';
import 'package:resolve_ai/src/ui/view_models/new_ticket_view_model.dart';
import 'package:resolve_ai/src/ui/view_models/ticket_list_view_model.dart';
import 'package:resolve_ai/src/ui/views/login/login_screen.dart';
import 'package:resolve_ai/src/ui/views/main_layout.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final LoginViewModel _loginViewModel;
  late final TicketListViewModel _ticketListViewModel;
  late final NewTicketViewModel _newTicketViewModel;

  @override
  void initState() {
    super.initState();
    final accountRepository = AccountRepository();
    final ticketRepository = TicketRepository();

    _loginViewModel = LoginViewModel(repository: accountRepository);
    _ticketListViewModel = TicketListViewModel(repository: ticketRepository);
    _newTicketViewModel = NewTicketViewModel(repository: ticketRepository);

    _loginViewModel.loadSession();
  }

  @override
  void dispose() {
    _loginViewModel.dispose();
    _ticketListViewModel.dispose();
    _newTicketViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: ListenableBuilder(
        listenable: _loginViewModel,
        builder: (context, _) {
          if (_loginViewModel.isInitializing) {
            return const Scaffold(
              backgroundColor: AppColors.surfacePaper,
              body: Center(
                child: CircularProgressIndicator(color: AppColors.cobalt),
              ),
            );
          }

          if (!_loginViewModel.isAuthenticated) {
            return LoginScreen(loginViewModel: _loginViewModel);
          }

          return MainLayout(
            loginViewModel: _loginViewModel,
            ticketListViewModel: _ticketListViewModel,
            newTicketViewModel: _newTicketViewModel,
          );
        },
      ),
    );
  }
}
