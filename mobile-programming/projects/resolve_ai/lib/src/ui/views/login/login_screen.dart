import 'package:flutter/material.dart';
import 'package:resolve_ai/src/core/app_colors.dart';
import 'package:resolve_ai/src/core/constants.dart';
import 'package:resolve_ai/src/ui/view_models/login_view_model.dart';
import 'package:resolve_ai/src/ui/views/login/create_profile_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.loginViewModel});

  final LoginViewModel loginViewModel;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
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

  Future<void> _handleLogin() async {
    widget.loginViewModel.clearError();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final success = await widget.loginViewModel.login(
      emailOrRegistration: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Acesso confirmado. Abrindo chamados...')),
      );
    }
  }

  void _handleRecoverPassword() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Enviamos as instruções de recuperação para seu e-mail.'),
      ),
    );
  }

  void _openCreateProfile() {
    widget.loginViewModel.clearError();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CreateProfileScreen(loginViewModel: widget.loginViewModel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfacePaper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 64,
                ),
                child: IntrinsicHeight(
                  child: ListenableBuilder(
                    listenable: widget.loginViewModel,
                    builder: (context, _) {
                      final isLoading = widget.loginViewModel.isLoading;
                      final error = widget.loginViewModel.error;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.cobalt,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  'R',
                                  style: TextStyle(
                                    color: AppColors.onCobalt,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppConstants.appName,
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.55,
                                      height: 1.15,
                                      color: AppColors.textGraphite,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    AppConstants.appSubtitle,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSteel,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          const Text(
                            'Entrar na sua conta',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.65,
                              height: 1.2,
                              color: AppColors.textGraphite,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'E-mail ou matrícula',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textGraphite,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  onChanged: (_) =>
                                      widget.loginViewModel.clearError(),
                                  decoration: const InputDecoration(
                                    hintText: 'maria.oliveira@empresa.com',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Digite seu e-mail ou matrícula para continuar.';
                                    }

                                    if (!RegExp(
                                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                    ).hasMatch(value.trim())) {
                                      return 'Digite um e-mail válido.';
                                    }

                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Senha',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textGraphite,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _handleLogin(),
                                  onChanged: (_) =>
                                      widget.loginViewModel.clearError(),
                                  decoration: InputDecoration(
                                    hintText: 'Sua senha',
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
                                      return 'Digite sua senha para continuar.';
                                    }

                                    if (value.length < 6) {
                                      return 'A senha deve ter no mínimo 6 caracteres.';
                                    }

                                    return null;
                                  },
                                ),
                                if (error != null) ...[
                                  const SizedBox(height: 12),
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
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  onPressed: isLoading ? null : _handleLogin,
                                  child: isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.onCobalt,
                                          ),
                                        )
                                      : const Text('Entrar'),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    TextButton(
                                      onPressed: isLoading
                                          ? null
                                          : _handleRecoverPassword,
                                      child: const Text('Recuperar senha'),
                                    ),
                                    TextButton(
                                      onPressed: isLoading
                                          ? null
                                          : _openCreateProfile,
                                      child: const Text('Criar perfil'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
