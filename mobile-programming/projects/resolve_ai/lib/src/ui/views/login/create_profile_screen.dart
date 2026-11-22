import 'package:flutter/material.dart';
import 'package:resolve_ai/src/core/app_colors.dart';
import 'package:resolve_ai/src/core/constants.dart';
import 'package:resolve_ai/src/models/account.dart';
import 'package:resolve_ai/src/ui/view_models/login_view_model.dart';
import 'package:resolve_ai/src/ui/widgets/role_option_card.dart';

class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({
    super.key,
    required this.loginViewModel,
  });

  final LoginViewModel loginViewModel;

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  UserRole? _selectedRole;
  bool _showRoleError = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    widget.loginViewModel.clearError();
    final formValid = _formKey.currentState!.validate();
    final roleValid = _selectedRole != null;
    if (!roleValid) {
      setState(() {
        _showRoleError = true;
      });
    }
    if (!formValid || !roleValid) {
      return;
    }

    final success = await widget.loginViewModel.createAccount(
      name: _nameController.text,
      emailOrRegistration: _emailController.text,
      password: _passwordController.text,
      role: _selectedRole!,
    );

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perfil criado. Abrindo chamados...'),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfacePaper,
      appBar: AppBar(
        title: const Text('Criar perfil'),
      ),
      body: ListenableBuilder(
        listenable: widget.loginViewModel,
        builder: (context, _) {
          final isLoading = widget.loginViewModel.isLoading;
          final error = widget.loginViewModel.error;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Configure seu acesso',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.6,
                            height: 1.2,
                            color: AppColors.textGraphite,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Informe seus dados e como você vai usar o Resolve aí.',
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: AppColors.textSteel,
                          ),
                        ),
                        const SizedBox(height: 24),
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
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => widget.loginViewModel.clearError(),
                          decoration: const InputDecoration(
                            hintText: 'Ex.: Ricardo Alves',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Digite seu nome completo para continuar.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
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
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => widget.loginViewModel.clearError(),
                          decoration: const InputDecoration(
                            hintText: 'ricardo.alves@empresa.com',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Digite seu e-mail ou matrícula para continuar.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Senha',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textGraphite,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          onChanged: (_) => widget.loginViewModel.clearError(),
                          decoration: InputDecoration(
                            hintText: 'Crie uma senha',
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 20,
                                color: AppColors.textSteel,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Digite uma senha para continuar.';
                            }
                            if (value.trim().length <
                                AppConstants.minPasswordLength) {
                              return 'A senha deve ter pelo menos ${AppConstants.minPasswordLength} caracteres.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Tipo de perfil',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textGraphite,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (var i = 0; i < UserRole.values.length; i++) ...[
                          RoleOptionCardWidget(
                            role: UserRole.values[i],
                            isSelected: _selectedRole == UserRole.values[i],
                            onTap: () {
                              setState(() {
                                _selectedRole = UserRole.values[i];
                                _showRoleError = false;
                              });
                            },
                          ),
                          if (i < UserRole.values.length - 1)
                            const SizedBox(height: 10),
                        ],
                        if (_showRoleError) ...[
                          const SizedBox(height: 6),
                          const Text(
                            'Escolha um tipo de perfil para continuar.',
                            style: TextStyle(
                              color: AppColors.danger,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        if (error != null) ...[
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
                              error,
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
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: SafeArea(
                  top: false,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _handleSubmit,
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.onCobalt,
                            ),
                          )
                        : const Text('Criar perfil'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
