import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/p2c_button.dart';
import '../../../core/widgets/p2c_text_field.dart';
import '../../../core/widgets/p2c_card.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _farmNameController = TextEditingController();
  final _farmSizeController = TextEditingController();

  String _selectedRole = 'Consumer';
  bool _agreedToTerms = false;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.status == AuthStateStatus.authenticated) {
        context.go('/home');
      } else if (next.status == AuthStateStatus.error) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(next.error ?? 'Registration failed')));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'I am a...',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _RoleCard(
                      title: 'Consumer',
                      icon: Icons.shopping_basket_outlined,
                      isSelected: _selectedRole == 'Consumer',
                      onTap: () => setState(() => _selectedRole = 'Consumer'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _RoleCard(
                      title: 'Farmer',
                      icon: Icons.agriculture_outlined,
                      isSelected: _selectedRole == 'Farmer',
                      onTap: () => setState(() => _selectedRole = 'Farmer'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              P2CTextField(
                controller: _nameController,
                hintText: 'Full Name',
                prefixIcon: Icons.person_outline,
                validator: (v) => v!.isEmpty ? 'Enter your name' : null,
              ),
              const SizedBox(height: 16),
              P2CTextField(
                controller: _emailController,
                hintText: 'Email Address',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v!.isEmpty ? 'Enter your email' : null,
              ),
              const SizedBox(height: 16),
              P2CTextField(
                controller: _phoneController,
                hintText: 'Phone Number',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (v) => v!.isEmpty ? 'Enter your phone' : null,
              ),
              if (_selectedRole == 'Farmer') ...[
                const SizedBox(height: 16),
                P2CTextField(
                  controller: _farmNameController,
                  hintText: 'Farm Name',
                  prefixIcon: Icons.landscape_outlined,
                  validator: (v) => v!.isEmpty ? 'Enter farm name' : null,
                ),
                const SizedBox(height: 16),
                P2CTextField(
                  controller: _farmSizeController,
                  hintText: 'Farm Size (Acres)',
                  prefixIcon: Icons.square_foot_outlined,
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? 'Enter farm size' : null,
                ),
              ],
              const SizedBox(height: 16),
              P2CTextField(
                controller: _passwordController,
                hintText: 'Password',
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                validator: (v) => v!.length < 6 ? 'Password must be at least 6 chars' : null,
              ),
              const SizedBox(height: 16),
              P2CTextField(
                controller: _confirmController,
                hintText: 'Confirm Password',
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                validator: (v) => v != _passwordController.text ? 'Passwords do not match' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: _agreedToTerms,
                    onChanged: (v) => setState(() => _agreedToTerms = v ?? false),
                  ),
                  const Expanded(
                    child: Text('I agree to the Terms and Conditions', style: TextStyle(fontSize: 14)),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              P2CButton(
                text: 'Register',
                isLoading: authState.status == AuthStateStatus.loading,
                onPressed: _agreedToTerms
                    ? () {
                        if (_formKey.currentState!.validate()) {
                          final data = {
                            'fullName': _nameController.text,
                            'email': _emailController.text,
                            'phone': _phoneController.text,
                            'password': _passwordController.text,
                            'role': _selectedRole,
                            if (_selectedRole == 'Farmer') 'farmName': _farmNameController.text,
                            if (_selectedRole == 'Farmer') 'farmSize': _farmSizeController.text,
                          };
                          ref.read(authProvider.notifier).register(data);
                        }
                      }
                    : null,
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Already have an account? Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return P2CCard(
      color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.1) : Colors.white,
      onTap: onTap,
      child: Column(
        children: [
          Icon(
            icon,
            size: 40,
            color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? Theme.of(context).primaryColor : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
