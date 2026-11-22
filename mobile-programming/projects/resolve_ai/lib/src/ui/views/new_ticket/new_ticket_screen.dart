import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:resolve_ai/src/core/app_colors.dart';
import 'package:resolve_ai/src/core/constants.dart';
import 'package:resolve_ai/src/models/ticket.dart';
import 'package:resolve_ai/src/ui/view_models/login_view_model.dart';
import 'package:resolve_ai/src/ui/view_models/new_ticket_view_model.dart';
import 'package:resolve_ai/src/ui/views/new_ticket/widgets/photo_attachment_list.dart';

class NewTicketScreen extends StatefulWidget {
  const NewTicketScreen({
    super.key,
    required this.newTicketViewModel,
    required this.loginViewModel,
    required this.onTicketCreated,
    required this.onBack,
  });

  final NewTicketViewModel newTicketViewModel;
  final LoginViewModel loginViewModel;
  final VoidCallback onTicketCreated;
  final VoidCallback onBack;

  @override
  State<NewTicketScreen> createState() => _NewTicketScreenState();
}

class _NewTicketScreenState extends State<NewTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imagePicker = ImagePicker();

  bool _showCategoryError = false;
  bool _showPriorityError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.newTicketViewModel.loadCategories();
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _showAddCategorySheet() async {
    final createdName = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surfacePaper,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _AddCategorySheet(
        onSubmit: widget.newTicketViewModel.addCategory,
      ),
    );

    if (createdName != null && mounted) {
      setState(() {
        _showCategoryError = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Categoria "$createdName" adicionada.'),
          ),
        );
    }
  }

  Future<void> _showPhotoSourceSheet() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.surfacePaper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: AppColors.borderStrong,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const Text(
                  'Anexar foto do local',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textGraphite,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.cobalt,
                  ),
                  title: const Text(
                    'Tirar foto com a câmera',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textGraphite,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
                const Divider(height: 1, color: AppColors.borderLight),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.cobalt,
                  ),
                  title: const Text(
                    'Escolher da galeria',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textGraphite,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null || !mounted) return;

    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (picked != null && mounted) {
        widget.newTicketViewModel.addPhotoPath(picked.path);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não foi possível selecionar a imagem: $e'),
        ),
      );
    }
  }

  Future<void> _handleSubmit() async {
    final vm = widget.newTicketViewModel;
    final isFormValid = _formKey.currentState!.validate();
    final hasCategory = vm.selectedCategory != null;
    final hasPriority = vm.selectedPriority != null;

    setState(() {
      _showCategoryError = !hasCategory;
      _showPriorityError = !hasPriority;
    });

    if (!isFormValid || !hasCategory || !hasPriority) {
      return;
    }

    final requesterName =
        widget.loginViewModel.currentAccount?.name ?? 'Usuário';
    final created = await vm.submitTicket(
      title: _titleController.text,
      location: _locationController.text,
      description: _descriptionController.text,
      requesterName: requesterName,
    );

    if (!mounted) return;
    if (created != null) {
      _titleController.clear();
      _locationController.clear();
      _descriptionController.clear();
      setState(() {
        _showCategoryError = false;
        _showPriorityError = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Chamado ${created.id} aberto. Voltando para a lista...'),
        ),
      );
      widget.onTicketCreated();
    }
  }

  Color _selectedPriorityColor(TicketPriority priority) {
    return switch (priority) {
      TicketPriority.critical => AppColors.priorityCritical,
      TicketPriority.high => AppColors.priorityHigh,
      TicketPriority.medium => AppColors.cobalt,
      TicketPriority.low => AppColors.cobalt,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfacePaper,
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          tooltip: 'Voltar',
          icon: const Icon(Icons.chevron_left, size: 26),
        ),
        title: const Text('Abrir chamado'),
      ),
      body: ListenableBuilder(
        listenable: widget.newTicketViewModel,
        builder: (context, _) {
          final vm = widget.newTicketViewModel;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Título do problema',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textGraphite,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _titleController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'Ex.: Vazamento na tubulação',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Digite um título para o chamado.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Categoria',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textGraphite,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final category in vm.categories)
                              _OptionPill(
                                label: category,
                                isSelected: vm.selectedCategory == category,
                                activeColor: AppColors.cobalt,
                                onTap: () {
                                  vm.selectCategory(category);
                                  setState(() {
                                    _showCategoryError = false;
                                  });
                                },
                              ),
                            _AddCategoryChip(
                              onTap: _showAddCategorySheet,
                            ),
                          ],
                        ),
                        if (_showCategoryError) ...[
                          const SizedBox(height: 6),
                          const Text(
                            'Escolha uma categoria.',
                            style: TextStyle(
                              color: AppColors.danger,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        const Text(
                          'Localização',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textGraphite,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _locationController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'Bloco, andar e ambiente',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Informe onde o problema ocorre.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Prioridade',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textGraphite,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final priority in TicketPriority.values)
                              _OptionPill(
                                label: priority.label,
                                isSelected: vm.selectedPriority == priority,
                                activeColor: _selectedPriorityColor(priority),
                                onTap: () {
                                  vm.selectPriority(priority);
                                  setState(() {
                                    _showPriorityError = false;
                                  });
                                },
                              ),
                          ],
                        ),
                        if (_showPriorityError) ...[
                          const SizedBox(height: 6),
                          const Text(
                            'Defina a prioridade do chamado.',
                            style: TextStyle(
                              color: AppColors.danger,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        const Text(
                          'Descrição',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textGraphite,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _descriptionController,
                          minLines: 3,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            hintText:
                                'Conte o que aconteceu e se há risco imediato',
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.trim().length <
                                    AppConstants.minDescriptionLength) {
                              return 'Descreva o problema com pelo menos ${AppConstants.minDescriptionLength} caracteres.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Foto do local (opcional)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textGraphite,
                          ),
                        ),
                        const SizedBox(height: 8),
                        PhotoAttachmentListWidget(
                          photoPaths: vm.photoPaths,
                          onAddTap: _showPhotoSourceSheet,
                          onRemoveAt: vm.removePhotoAt,
                        ),
                        if (vm.error != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.priorityCriticalBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              vm.error!,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.surfacePaper,
                  border: Border(
                    top: BorderSide(color: AppColors.borderLight),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                child: ElevatedButton(
                  onPressed: vm.isLoading ? null : _handleSubmit,
                  child: vm.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onCobalt,
                          ),
                        )
                      : const Text('Abrir chamado'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OptionPill extends StatelessWidget {
  const _OptionPill({
    required this.label,
    required this.isSelected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : AppColors.surfacePaper,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: isSelected ? activeColor : AppColors.borderStrong,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isSelected ? AppColors.onCobalt : AppColors.textGraphite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddCategoryChip extends StatelessWidget {
  const _AddCategoryChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9999),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.cobaltSoft,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(color: AppColors.cobalt),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, size: 16, color: AppColors.cobalt),
            SizedBox(width: 4),
            Text(
              'Nova categoria',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.cobalt,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddCategorySheet extends StatefulWidget {
  const _AddCategorySheet({required this.onSubmit});

  final Future<String?> Function(String name) onSubmit;

  @override
  State<_AddCategorySheet> createState() => _AddCategorySheetState();
}

class _AddCategorySheetState extends State<_AddCategorySheet> {
  final _controller = TextEditingController();
  String? _errorText;
  bool _isSaving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleConfirm() async {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() {
        _errorText = 'Digite um nome para a categoria.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final error = await widget.onSubmit(name);
    if (!mounted) return;

    if (error != null) {
      setState(() {
        _isSaving = false;
        _errorText = error;
      });
      return;
    }

    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(top: 4, bottom: 14),
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              'Nova categoria',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textGraphite,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Digite o nome da categoria para usar neste e nos próximos chamados.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSteel,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() {
                    _errorText = null;
                  });
                }
              },
              onSubmitted: (_) => _handleConfirm(),
              decoration: InputDecoration(
                hintText: 'Ex.: Jardinagem, Pintura, Segurança',
                errorText: _errorText,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isSaving ? null : _handleConfirm,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.onCobalt,
                      ),
                    )
                  : const Text('Adicionar categoria'),
            ),
          ],
        ),
      ),
    );
  }
}
