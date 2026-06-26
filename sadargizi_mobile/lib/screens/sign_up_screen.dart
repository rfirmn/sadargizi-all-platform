import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:project_capstone_1/providers/user_auth_provider.dart';
import 'package:project_capstone_1/providers/user_provider.dart';
import 'package:project_capstone_1/screens/home_user_screen.dart';
import 'package:project_capstone_1/screens/login_screen.dart';
import 'package:project_capstone_1/widgets/form_widget.dart';
import 'package:project_capstone_1/services/api_service.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmedPasswordController =
      TextEditingController();

  String? _gender;
  String? _activity;
  DateTime? _birthDate;

  bool _obscurePassword = true;
  bool _obscureConfirmedPassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmedPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text.trim() !=
        _confirmedPasswordController.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password tidak cocok.')),
      );
      return;
    }

    if (_gender == null || _activity == null || _birthDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon lengkapi semua data profil.')),
      );
      return;
    }

    if (_heightController.text.isEmpty || _weightController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon isi tinggi dan berat badan.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider =
          Provider.of<UserAuthProvider>(context, listen: false);
      final userProvider = Provider.of<UserProvider>(context, listen: false);

      // Step 1: Register (POST /auth/register)
      await authProvider.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Step 2: Simpan profil kesehatan (PUT /auth/profile)
      await userProvider.updateProfile(
        gender: _gender,
        birthDate: _birthDate,
        heightCm: double.tryParse(_heightController.text.trim()),
        weightKg: double.tryParse(_weightController.text.trim()),
        activity: _activity,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeUserScreen()),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: const Color(0xFFC70039),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBE19D),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                Center(
                  child: Image.asset(
                    'assets/images/illustrations/Create-Account-4-Streamline-Milano.png',
                    height: 190,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 40),

                const Text(
                  "Create Account",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F1724),
                  ),
                ),
                const SizedBox(height: 40),

                // NAMA
                CustomTextField(
                  hint: "Nama",
                  controller: _nameController,
                ),

                // JENIS KELAMIN
                CustomDropdownField(
                  hint: "Jenis Kelamin",
                  value: _gender,
                  items: const ["Laki-laki", "Perempuan"],
                  onChanged: (value) {
                    setState(() {
                      _gender = value;
                    });
                  },
                ),

                // TANGGAL LAHIR
                CustomDatePickerField(
                  hint: "Tanggal Lahir",
                  selectedDate: _birthDate,
                  onDateSelected: (picked) {
                    setState(() {
                      _birthDate = picked;
                    });
                  },
                ),

                // TINGGI
                CustomTextField(
                  hint: "Tinggi (cm)",
                  controller: _heightController,
                  keyboardType: TextInputType.number,
                ),

                // BERAT
                CustomTextField(
                  hint: "Berat (kg)",
                  controller: _weightController,
                  keyboardType: TextInputType.number,
                ),

                // AKTIVITAS HARIAN
                CustomDropdownFieldDetailed(
                  hint: "Aktivitas Harian",
                  value: _activity,
                  items: const [
                    {"value": "Sedentari", "label": "Sedentari (minim aktivitas)"},
                    {"value": "Ringan", "label": "Ringan (olahraga 1–2 kali/minggu)"},
                    {"value": "Sedang", "label": "Sedang (olahraga 3–5 kali/minggu)"},
                    {"value": "Berat", "label": "Berat (olahraga 6–7 kali/minggu)"},
                    {"value": "Sangat Berat", "label": "Sangat Berat (olahraga intens 2 kali sehari)"},
                  ],
                  onChanged: (value) {
                    setState(() {
                      _activity = value;
                    });
                  },
                ),

                // EMAIL
                CustomTextField(
                  hint: "Email",
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                ),

                // PASSWORD
                CustomTextField(
                  hint: "Password",
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),

                // CONFIRMED PASSWORD
                CustomTextField(
                  hint: "Confirmed Password",
                  controller: _confirmedPasswordController,
                  obscureText: _obscureConfirmedPassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmedPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmedPassword = !_obscureConfirmedPassword;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // SIGN UP BUTTON
                _isLoading
                    ? const CircularProgressIndicator()
                    : SizedBox(
                        child: ElevatedButton(
                          onPressed: _handleSignUp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6B7B48),
                            elevation: 10,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 14,
                            ),
                          ),
                          child: const Text(
                            "Sign Up",
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ),
                const SizedBox(height: 20),

                // LOGIN LINK
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Already have an account? "),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        "Login",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
