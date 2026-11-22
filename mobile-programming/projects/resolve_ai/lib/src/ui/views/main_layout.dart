import 'package:flutter/material.dart';
import 'package:resolve_ai/src/core/app_colors.dart';
import 'package:resolve_ai/src/ui/view_models/login_view_model.dart';
import 'package:resolve_ai/src/ui/view_models/new_ticket_view_model.dart';
import 'package:resolve_ai/src/ui/view_models/ticket_list_view_model.dart';
import 'package:resolve_ai/src/ui/views/new_ticket/new_ticket_screen.dart';
import 'package:resolve_ai/src/ui/views/profile/profile_screen.dart';
import 'package:resolve_ai/src/ui/views/ticket_list/ticket_list_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({
    super.key,
    required this.loginViewModel,
    required this.ticketListViewModel,
    required this.newTicketViewModel,
  });

  final LoginViewModel loginViewModel;
  final TicketListViewModel ticketListViewModel;
  final NewTicketViewModel newTicketViewModel;

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      TicketListScreen(
        ticketListViewModel: widget.ticketListViewModel,
        loginViewModel: widget.loginViewModel,
        onOpenNewTicket: () => _selectTab(1),
      ),
      NewTicketScreen(
        newTicketViewModel: widget.newTicketViewModel,
        loginViewModel: widget.loginViewModel,
        onTicketCreated: _handleTicketCreated,
        onBack: () => _selectTab(0),
      ),
      ProfileScreen(
        loginViewModel: widget.loginViewModel,
      ),
    ];
  }

  void _selectTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _handleTicketCreated() {
    widget.ticketListViewModel.loadTickets();
    _selectTab(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.borderLight),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _selectTab,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined),
              activeIcon: Icon(Icons.assignment),
              label: 'Chamados',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline),
              activeIcon: Icon(Icons.add_circle),
              label: 'Abrir',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
