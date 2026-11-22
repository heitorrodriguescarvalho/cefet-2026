import 'package:flutter/material.dart';
import 'package:resolve_ai/src/core/app_colors.dart';
import 'package:resolve_ai/src/core/constants.dart';
import 'package:resolve_ai/src/ui/view_models/login_view_model.dart';
import 'package:resolve_ai/src/ui/view_models/ticket_list_view_model.dart';
import 'package:resolve_ai/src/ui/views/ticket_details/ticket_details_screen.dart';
import 'package:resolve_ai/src/ui/views/ticket_list/widgets/ticket_tile.dart';

class TicketListScreen extends StatefulWidget {
  const TicketListScreen({
    super.key,
    required this.ticketListViewModel,
    required this.loginViewModel,
    required this.onOpenNewTicket,
  });

  final TicketListViewModel ticketListViewModel;
  final LoginViewModel loginViewModel;
  final VoidCallback onOpenNewTicket;

  @override
  State<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends State<TicketListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.ticketListViewModel.loadTickets();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _searchController.clear();
    widget.ticketListViewModel.resetFilters();
  }

  Future<void> _openTicketDetails(String ticketId) async {
    final account = widget.loginViewModel.currentAccount;
    if (account == null) return;

    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TicketDetailsScreen(
          ticketId: ticketId,
          currentAccount: account,
        ),
      ),
    );

    if (updated == true && mounted) {
      await widget.ticketListViewModel.loadTickets();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPlaster,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: widget.ticketListViewModel,
          builder: (context, _) {
            final vm = widget.ticketListViewModel;

            return Column(
              children: [
                // Top AppBar matching ticket-list.html
                Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: const BoxDecoration(
                    color: AppColors.surfacePaper,
                    border: Border(
                      bottom: BorderSide(color: AppColors.borderLight),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'Chamados',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: AppColors.textGraphite,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        vm.countLabel,
                        style: const TextStyle(
                          fontFamily: AppConstants.monoFontFamily,
                          fontSize: 12,
                          color: AppColors.textSteel,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        height: 34,
                        child: ElevatedButton.icon(
                          onPressed: widget.onOpenNewTicket,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 34),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            textStyle: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Abrir'),
                        ),
                      ),
                    ],
                  ),
                ),

                // Search & Filter Controls
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: const BoxDecoration(
                    color: AppColors.surfacePaper,
                    border: Border(
                      bottom: BorderSide(color: AppColors.borderLight),
                    ),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 42,
                        child: TextField(
                          controller: _searchController,
                          onChanged: vm.setSearchQuery,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textGraphite,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.backgroundPlaster,
                            hintText: 'Buscar por título, local ou código',
                            hintStyle: const TextStyle(
                              fontSize: 14,
                              color: AppColors.searchPlaceholder,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              size: 18,
                              color: AppColors.textSteel,
                            ),
                            suffixIcon: vm.searchQuery.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      vm.setSearchQuery('');
                                    },
                                    icon: const Icon(
                                      Icons.close,
                                      size: 16,
                                      color: AppColors.textSteel,
                                    ),
                                  )
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 0,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: const BorderSide(
                                color: AppColors.borderLight,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: const BorderSide(
                                color: AppColors.cobalt,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 32,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: TicketFilter.values.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 6),
                          itemBuilder: (context, index) {
                            final filter = TicketFilter.values[index];
                            final isSelected = vm.selectedFilter == filter;
                            return InkWell(
                              onTap: () => vm.setFilter(filter),
                              borderRadius: BorderRadius.circular(9999),
                              child: Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.cobalt
                                      : AppColors.surfacePaper,
                                  borderRadius: BorderRadius.circular(9999),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.cobalt
                                        : AppColors.borderStrong,
                                  ),
                                ),
                                child: Text(
                                  filter.label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.onCobalt
                                        : AppColors.textSteel,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Content states: loading / error / empty / content
                Expanded(
                  child: _buildBody(vm),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(TicketListViewModel vm) {
    if (vm.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.cobalt),
      );
    }

    if (vm.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            decoration: BoxDecoration(
              color: AppColors.surfacePaper,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: AppColors.danger,
                  size: 32,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Erro ao carregar chamados',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textGraphite,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  vm.error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSteel,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: vm.loadTickets,
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (vm.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
            decoration: BoxDecoration(
              color: AppColors.surfacePaper,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  vm.hasActiveFilters
                      ? 'Nenhum chamado encontrado'
                      : 'Nenhum chamado aberto',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textGraphite,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  vm.hasActiveFilters
                      ? 'Tente ajustar a busca ou limpar o filtro atual.'
                      : 'Abra o primeiro chamado de manutenção predial.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSteel,
                  ),
                ),
                const SizedBox(height: 16),
                if (vm.hasActiveFilters)
                  OutlinedButton(
                    onPressed: _resetFilters,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: const Text('Limpar filtros'),
                  )
                else
                  ElevatedButton.icon(
                    onPressed: widget.onOpenNewTicket,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Abrir chamado'),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.cobalt,
      onRefresh: vm.loadTickets,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfacePaper,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderLight),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < vm.filteredTickets.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.borderLight,
                  ),
                TicketTileWidget(
                  ticket: vm.filteredTickets[i],
                  onTap: () => _openTicketDetails(vm.filteredTickets[i].id),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
