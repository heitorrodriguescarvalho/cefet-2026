import 'dart:io';

import 'package:flutter/material.dart';
import 'package:resolve_ai/src/core/app_colors.dart';
import 'package:resolve_ai/src/core/constants.dart';
import 'package:resolve_ai/src/data/repositories/account_repository.dart';
import 'package:resolve_ai/src/data/repositories/ticket_repository.dart';
import 'package:resolve_ai/src/models/account.dart';
import 'package:resolve_ai/src/models/ticket.dart';
import 'package:resolve_ai/src/ui/view_models/ticket_details_view_model.dart';
import 'package:resolve_ai/src/ui/views/ticket_details/widgets/progress_stepper.dart';
import 'package:resolve_ai/src/ui/views/ticket_details/widgets/selection_bottom_sheet.dart';
import 'package:resolve_ai/src/ui/widgets/priority_label.dart';
import 'package:resolve_ai/src/ui/widgets/status_badge.dart';

class TicketDetailsScreen extends StatefulWidget {
  const TicketDetailsScreen({
    super.key,
    required this.ticketId,
    required this.currentAccount,
  });

  final String ticketId;
  final Account currentAccount;

  @override
  State<TicketDetailsScreen> createState() => _TicketDetailsScreenState();
}

class _TicketDetailsScreenState extends State<TicketDetailsScreen> {
  late final TicketDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final ticketRepository = TicketRepository();
    final accountRepository = AccountRepository();
    _viewModel = TicketDetailsViewModel(
      ticketRepository: ticketRepository,
      accountRepository: accountRepository,
    );
    _viewModel.loadTicket(widget.ticketId);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _popWithResult() {
    Navigator.pop(context, _viewModel.hasChanges);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _openAssignSheet() async {
    final ticket = _viewModel.ticket;
    if (ticket == null) return;

    final options = _viewModel.technicians
        .map(
          (tech) => SelectionOption(
            value: tech.name,
            label: tech.name,
            subtitle: tech.emailOrRegistration,
          ),
        )
        .toList();

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surfacePaper,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SelectionBottomSheetWidget(
        title: 'Atribuir técnico',
        hint: 'Escolha quem vai assumir este chamado.',
        options: options,
        initialValue: options.any((o) => o.value == ticket.assigneeName)
            ? ticket.assigneeName
            : null,
        emptyMessage: 'Nenhum técnico cadastrado no momento.',
      ),
    );

    if (selected == null || !mounted) return;
    final success = await _viewModel.assignTechnician(selected);
    if (!mounted) return;
    if (success) {
      _showSnack('Responsável atualizado para $selected.');
    }
  }

  Future<void> _openStatusSheet() async {
    final ticket = _viewModel.ticket;
    if (ticket == null) return;

    final options = TicketStatus.values
        .map(
          (status) => SelectionOption(
            value: status.value,
            label: status.label,
          ),
        )
        .toList();

    final selectedValue = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surfacePaper,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SelectionBottomSheetWidget(
        title: 'Alterar status',
        hint: 'Selecione o estágio atual do atendimento.',
        options: options,
        initialValue: ticket.status.value,
      ),
    );

    if (selectedValue == null || !mounted) return;
    final nextStatus = TicketStatus.fromValue(selectedValue);
    final success = await _viewModel.updateStatus(nextStatus);
    if (!mounted) return;
    if (success) {
      _showSnack('Status alterado para ${nextStatus.label}.');
    }
  }

  Future<void> _handleStartService() async {
    final success = await _viewModel.startService(widget.currentAccount.name);
    if (!mounted) return;
    if (success) {
      _showSnack('Atendimento iniciado.');
    }
  }

  Future<void> _handleCompleteTicket() async {
    final success = await _viewModel.completeTicket();
    if (!mounted) return;
    if (success) {
      _showSnack('Chamado concluído.');
    }
  }

  Future<void> _handleReopenTicket() async {
    final success = await _viewModel.reopenTicket();
    if (!mounted) return;
    if (success) {
      _showSnack('Chamado reaberto.');
    }
  }

  void _openPhotoPreview(String photoPath) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppColors.textGraphite,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.file(
                File(photoPath),
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const SizedBox(
                  height: 220,
                  child: Center(
                    child: Text(
                      'Não foi possível exibir esta imagem.',
                      style: TextStyle(color: AppColors.surfacePaper),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.textGraphite.withValues(
                    alpha: 0.7,
                  ),
                ),
                icon: const Icon(Icons.close, color: AppColors.surfacePaper),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _priorityBandColor(TicketPriority priority) {
    return switch (priority) {
      TicketPriority.critical => AppColors.priorityCritical,
      TicketPriority.high => AppColors.priorityHigh,
      TicketPriority.medium => Colors.transparent,
      TicketPriority.low => Colors.transparent,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isTechnician = widget.currentAccount.isTechnician;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _popWithResult();
        }
      },
      child: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final ticket = _viewModel.ticket;

          return Scaffold(
            backgroundColor: AppColors.backgroundPlaster,
            appBar: AppBar(
              leading: IconButton(
                onPressed: _popWithResult,
                tooltip: 'Voltar para chamados',
                icon: const Icon(Icons.chevron_left, size: 26),
              ),
              title: Text(
                ticket?.id ?? widget.ticketId,
                style: const TextStyle(
                  fontFamily: AppConstants.monoFontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSteel,
                ),
              ),
              actions: isTechnician && ticket != null
                  ? [
                      IconButton(
                        onPressed: _viewModel.isLoading
                            ? null
                            : _openAssignSheet,
                        tooltip: 'Atribuir técnico',
                        icon: const Icon(Icons.person_outline, size: 20),
                      ),
                      IconButton(
                        onPressed: _viewModel.isLoading
                            ? null
                            : _openStatusSheet,
                        tooltip: 'Alterar status',
                        icon: const Icon(Icons.sync, size: 20),
                      ),
                    ]
                  : null,
            ),
            body: _buildBody(isTechnician),
          );
        },
      ),
    );
  }

  Widget _buildBody(bool isTechnician) {
    if (_viewModel.isLoading && _viewModel.ticket == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.cobalt),
      );
    }

    if (_viewModel.error != null && _viewModel.ticket == null) {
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
                Text(
                  _viewModel.error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSteel,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => _viewModel.loadTicket(widget.ticketId),
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_viewModel.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
            decoration: BoxDecoration(
              color: AppColors.surfacePaper,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Chamado não encontrado',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textGraphite,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Este chamado não está disponível no armazenamento local.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSteel,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: _popWithResult,
                  child: const Text('Voltar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final ticket = _viewModel.ticket!;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Hero band
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfacePaper,
                    border: Border(
                      left: BorderSide(
                        color: _priorityBandColor(ticket.priority),
                        width: 4,
                      ),
                      bottom: const BorderSide(color: AppColors.borderLight),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          StatusBadgeWidget(status: ticket.status),
                          PriorityLabelWidget(
                            priority: ticket.priority,
                            includePrefix: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        ticket.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          letterSpacing: -0.4,
                          color: AppColors.textGraphite,
                        ),
                      ),
                      const SizedBox(height: 18),
                      ProgressStepperWidget(status: ticket.status),
                    ],
                  ),
                ),

                // Dados do chamado
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surfacePaper,
                    border: Border.symmetric(
                      horizontal: BorderSide(color: AppColors.borderLight),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dados do chamado',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSteel,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _SpecItem(
                              label: 'Localização',
                              value: ticket.location,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _SpecItem(
                              label: 'Responsável',
                              value: ticket.assigneeName,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _SpecItem(
                              label: 'Solicitante',
                              value: ticket.requesterName,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _SpecItem(
                              label: 'Aberto em',
                              value: ticket.formattedCreatedAt,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _SpecItem(
                        label: 'Categoria',
                        value: ticket.category,
                      ),
                    ],
                  ),
                ),

                // Descrição
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surfacePaper,
                    border: Border.symmetric(
                      horizontal: BorderSide(color: AppColors.borderLight),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Descrição',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSteel,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        ticket.description,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: AppColors.textGraphite,
                        ),
                      ),
                    ],
                  ),
                ),

                // Fotos anexadas
                if (ticket.photoPaths.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.surfacePaper,
                      border: Border.symmetric(
                        horizontal: BorderSide(color: AppColors.borderLight),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fotos do local',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSteel,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (var i = 0; i < ticket.photoPaths.length; i++)
                              InkWell(
                                onTap: () =>
                                    _openPhotoPreview(ticket.photoPaths[i]),
                                borderRadius: BorderRadius.circular(10),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    width: 88,
                                    height: 88,
                                    decoration: BoxDecoration(
                                      color: AppColors.backgroundPlaster,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: AppColors.borderStrong,
                                      ),
                                    ),
                                    child: Image.file(
                                      File(ticket.photoPaths[i]),
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Center(
                                        child: Text(
                                          'Foto ${i + 1}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSteel,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                if (_viewModel.error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.priorityCriticalBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _viewModel.error!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Bottom action bar (role-restricted)
        _buildBottomBar(ticket, isTechnician),
      ],
    );
  }

  Widget _buildBottomBar(Ticket ticket, bool isTechnician) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surfacePaper,
        border: Border(
          top: BorderSide(color: AppColors.borderLight),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SafeArea(
        top: false,
        child: isTechnician
            ? _buildTechnicianActions(ticket)
            : const Row(
                children: [
                  Icon(
                    Icons.visibility_outlined,
                    size: 18,
                    color: AppColors.textSteel,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Modo solicitante: apenas técnicos podem atualizar o atendimento.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSteel,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildTechnicianActions(Ticket ticket) {
    final isBusy = _viewModel.isLoading;

    if (ticket.status == TicketStatus.open) {
      return Row(
        children: [
          OutlinedButton(
            onPressed: isBusy ? null : _openAssignSheet,
            child: const Text('Atribuir'),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              onPressed: isBusy ? null : _handleStartService,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 46),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Iniciar atendimento'),
            ),
          ),
        ],
      );
    }

    if (ticket.status == TicketStatus.done) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: isBusy ? null : _handleReopenTicket,
          child: const Text('Reabrir chamado'),
        ),
      );
    }

    return Row(
      children: [
        OutlinedButton(
          onPressed: isBusy ? null : _openStatusSheet,
          child: const Text('Alterar status'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton(
            onPressed: isBusy ? null : _handleCompleteTicket,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: AppColors.onCobalt,
              minimumSize: const Size(0, 46),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Concluir chamado'),
          ),
        ),
      ],
    );
  }
}

class _SpecItem extends StatelessWidget {
  const _SpecItem({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSteel,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.35,
            color: AppColors.textGraphite,
          ),
        ),
      ],
    );
  }
}
