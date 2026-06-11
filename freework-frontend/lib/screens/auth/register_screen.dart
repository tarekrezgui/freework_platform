import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme.dart';
import '../../providers/auth_provider.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _numTelController = TextEditingController();
  final TextEditingController _adresseController = TextEditingController();
  
  String _selectedRole = 'client';
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeTerms = false;

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _numTelController.dispose();
    _adresseController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    // Validation
    if (_nomController.text.isEmpty) {
      _showSnackBar('Please enter your full name');
      return;
    }
    
    if (_emailController.text.isEmpty) {
      _showSnackBar('Please enter your email');
      return;
    }
    
    if (!_emailController.text.contains('@')) {
      _showSnackBar('Please enter a valid email');
      return;
    }
    
    if (_passwordController.text.isEmpty) {
      _showSnackBar('Please enter a password');
      return;
    }
    
    if (_passwordController.text.length < 6) {
      _showSnackBar('Password must be at least 6 characters');
      return;
    }
    
    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackBar('Passwords do not match');
      return;
    }
    
    if (!_agreeTerms) {
      _showSnackBar('Please agree to the terms and conditions');
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    final success = await authProvider.register(
      nom: _nomController.text,
      email: _emailController.text,
      motDePasse: _passwordController.text,
      role: _selectedRole,
      prenom: _prenomController.text.isNotEmpty ? _prenomController.text : null,
      numTel: _numTelController.text.isNotEmpty ? _numTelController.text : null,
      adresse: _adresseController.text.isNotEmpty ? _adresseController.text : null,
    );

    if (success) {
      if (mounted) {
        _showSnackBar('Registration successful!', isError: false);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    } else {
      if (mounted) {
        _showSnackBar(authProvider.error ?? 'Registration failed');
      }
    }
  }

  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? FreeWorkDZTheme.kError : FreeWorkDZTheme.kSuccess,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    return Scaffold(
      backgroundColor: FreeWorkDZTheme.kBg,
      appBar: AppBar(
        title: Text(
          'Create Account',
          style: FreeWorkDZTheme.heading2Style.copyWith(color: FreeWorkDZTheme.kSurface),
        ),
        backgroundColor: FreeWorkDZTheme.kIndigoDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: FreeWorkDZTheme.kSurface),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Role Selection
            Container(
              margin: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'I want to join as',
                    style: FreeWorkDZTheme.bodyLStyle.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildRoleChip('client', 'Client'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildRoleChip('freelancer', 'Freelancer'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Full Name
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
                hintText: 'Enter your full name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              style: FreeWorkDZTheme.bodyLStyle,
            ),
            const SizedBox(height: 16),
            
            // First Name (Optional)
            TextField(
              controller: _prenomController,
              decoration: const InputDecoration(
                labelText: 'First Name',
                hintText: 'Enter your first name (optional)',
                prefixIcon: Icon(Icons.person_outline),
              ),
              style: FreeWorkDZTheme.bodyLStyle,
            ),
            const SizedBox(height: 16),
            
            // Email
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email *',
                hintText: 'Enter your email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              keyboardType: TextInputType.emailAddress,
              style: FreeWorkDZTheme.bodyLStyle,
            ),
            const SizedBox(height: 16),
            
            // Phone Number (Optional)
            TextField(
              controller: _numTelController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                hintText: 'Enter your phone number (optional)',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              keyboardType: TextInputType.phone,
              style: FreeWorkDZTheme.bodyLStyle,
            ),
            const SizedBox(height: 16),
            
            // Address (Optional)
            TextField(
              controller: _adresseController,
              decoration: const InputDecoration(
                labelText: 'Address',
                hintText: 'Enter your address (optional)',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              style: FreeWorkDZTheme.bodyLStyle,
            ),
            const SizedBox(height: 16),
            
            // Password
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: 'Password *',
                hintText: 'Minimum 6 characters',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: FreeWorkDZTheme.kText2,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
              obscureText: _obscurePassword,
              style: FreeWorkDZTheme.bodyLStyle,
            ),
            const SizedBox(height: 16),
            
            // Confirm Password
            TextField(
              controller: _confirmPasswordController,
              decoration: InputDecoration(
                labelText: 'Confirm Password *',
                hintText: 'Confirm your password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                    color: FreeWorkDZTheme.kText2,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),
              ),
              obscureText: _obscureConfirmPassword,
              style: FreeWorkDZTheme.bodyLStyle,
            ),
            const SizedBox(height: 24),
            
            // Terms and Conditions
            Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: _agreeTerms,
                    onChanged: (value) {
                      setState(() {
                        _agreeTerms = value ?? false;
                      });
                    },
                    activeColor: FreeWorkDZTheme.kIndigo,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: 'I agree to the ',
                      style: FreeWorkDZTheme.bodyMStyle,
                      children: [
                        TextSpan(
                          text: 'Terms of Service',
                          style: FreeWorkDZTheme.bodyMStyle.copyWith(
                            color: FreeWorkDZTheme.kIndigo,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: ' and ',
                          style: FreeWorkDZTheme.bodyMStyle,
                        ),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: FreeWorkDZTheme.bodyMStyle.copyWith(
                            color: FreeWorkDZTheme.kIndigo,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Register Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: authProvider.isLoading ? null : _handleRegister,
                style: FreeWorkDZTheme.primaryButtonStyle,
                child: authProvider.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Create Account'),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Login Link
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Already have an account?",
                  style: FreeWorkDZTheme.bodyMStyle,
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  },
                  child: Text(
                    'Sign In',
                    style: FreeWorkDZTheme.bodyMStyle.copyWith(
                      color: FreeWorkDZTheme.kIndigo,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
  
  Widget _buildRoleChip(String value, String label) {
    final isSelected = _selectedRole == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRole = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? FreeWorkDZTheme.kIndigo : FreeWorkDZTheme.kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? FreeWorkDZTheme.kIndigo : FreeWorkDZTheme.kIndigoPale,
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: FreeWorkDZTheme.bodyLStyle.copyWith(
              color: isSelected ? Colors.white : FreeWorkDZTheme.kText2,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}