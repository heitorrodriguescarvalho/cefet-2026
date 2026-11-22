import 'package:flutter/material.dart';
import 'package:resolve_ai/src/core/app_colors.dart';
import 'package:resolve_ai/src/models/account.dart';
import 'package:resolve_ai/src/ui/view_models/login_view_model.dart';
import 'package:resolve_ai/src/ui/widgets/role_option_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.loginViewModel,
  });

  final LoginViewModel loginViewModel;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  UserRole _selectedRole = UserRole.requester;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _syncControllersWithAccount();
  }

  void _syncControllersWithAccount() {
    final account = widget.loginViewModel.currentAccount;
    if (account == null) return;
    _nameController.text = account.name;
    _emailController.text = account.emailOrRegistration;
    _selectedRole = account.role;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _handleSave() async {
    widget.loginViewModel.clearError();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final success = await widget.loginViewModel.updateProfile(
      name: _nameController.text,
      emailOrRegistration: _emailController.text,
      role: _selectedRole,
    );

    if (!mounted) return;
    if (success) {
      setState(() {
        _isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perfil atualizado com sucesso.'),
        ),
      );
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfacePaper,
        title: const Text(
          'Sair da conta',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textGraphite,
          ),
        ),
        content: const Text(
          'Deseja encerrar sua sessão atual no Resolve aí?',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSteel,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.danger,
            ),
            child: const Text('Sair'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await widget.loginViewModel.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPlaster,
      appBar: AppBar(
        centerTitle: false,
        title: const Text(
          'Perfil',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: AppColors.textGraphite,
          ),
        ),
        actions: [
          if (!_isEditing)
            TextButton(
              onPressed: () {
                _syncControllersWithAccount();
                widget.loginViewModel.clearError();
                setState(() {
                  _isEditing = true;
                });
              },
              child: const Text('Editar'),
            )
          else
            TextButton(
              onPressed: () {
                _syncControllersWithAccount();
                widget.loginViewModel.clearError();
                setState(() {
                  _isEditing = false;
                });
              },
              child: const Text('Cancelar'),
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.loginViewModel,
        builder: (context, _) {
          final vm = widget.loginViewModel;
          final account = vm.currentAccount;

          if (vm.isLoading && account == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.cobalt),
            );
          }

          if (account == null) {
            return const Center(
              child: Text(
                'Nenhum perfil carregado.',
                style: TextStyle(color: AppColors.textSteel),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile summary card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surfacePaper,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.cobalt,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _initials(account.name),
                          style: const TextStyle(
                            color: AppColors.onCobalt,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              account.name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textGraphite,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              account.emailOrRegistration,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSteel,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: account.isTechnician
                                    ? AppColors.cobaltSoft
                                    : AppColors.surfaceSubtle,
                                borderRadius: BorderRadius.circular(9999),
                              ),
                              child: Text(
                                account.role.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: account.isTechnician
                                      ? AppColors.cobalt
                                      : AppColors.statusOpenFg,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Details or edit form
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surfacePaper,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: _isEditing
                      ? Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Editar perfil',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textGraphite,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Nome completo',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textGraphite,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  hintText: 'Ex.: Ricardo Alves',
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Digite seu nome completo.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'E-mail ou matrícula',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textGraphite,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  hintText: 'maria.oliveira@empresa.com',
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Digite seu e-mail ou matrícula.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Tipo de perfil',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textGraphite,
                                ),
                              ),
                              const SizedBox(height: 8),
                              for (
                                var i = 0;
                                i < UserRole.values.length;
                                i++
                              ) ...[
                                RoleOptionCardWidget(
                                  role: UserRole.values[i],
                                  isSelected:
                                      _selectedRole == UserRole.values[i],
                                  onTap: () {
                                    setState(() {
                                      _selectedRole = UserRole.values[i];
                                    });
                                  },
                                ),
                                if (i < UserRole.values.length - 1)
                                  const SizedBox(height: 10),
                              ],
                              if (vm.error != null) ...[
                                const SizedBox(height: 14),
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
                              const SizedBox(height: 18),
                              ElevatedButton(
                                onPressed: vm.isLoading ? null : _handleSave,
                                child: vm.isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.onCobalt,
                                        ),
                                      )
                                    : const Text('Salvar alterações'),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Permissões do perfil',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSteel,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              account.role.description,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: AppColors.textGraphite,
                              ),
                            ),
                          ],
                        ),
                ),

                const SizedBox(height: 16),

                // Logout action
                OutlinedButton.icon(
                  onPressed: vm.isLoading ? null : _handleLogout,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                    minimumSize: const Size(double.infinity, 46),
                  ),
                  icon: const Icon(Icons.logout, size: 18),
                  label: const Text('Sair da conta'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
