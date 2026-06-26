import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:project_capstone_1/providers/user_provider.dart';
import 'package:project_capstone_1/screens/home_user_screen.dart';
import 'package:project_capstone_1/widgets/form_widget.dart';
import 'package:project_capstone_1/services/api_service.dart';

/// Screen untuk melengkapi profil kesehatan setelah Google Sign-In.
/// CATATAN: Google Sign-In sudah dihapus. Screen ini dipertahankan
/// untuk skenario di mana user perlu update profil setelah register.
class CompleteSignupScreen extends StatefulWidget {
  const CompleteSignupScreen({super.key});

  @override
  State<CompleteSignupScreen> createState() => _CompleteSignupScreenState();
}

class _CompleteSignupScreenState extends State<CompleteSignupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  // State Variables
  String? _gender;
  String? _activity;
  DateTime? _birthDate;
  bool _isLoading = false;

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _saveCompleteProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (_gender == null || _activity == null || _birthDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Mohon lengkapi semua data.")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);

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
        SnackBar(content: Text("Terjadi kesalahan: ${e.message}")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Complete Profile"),
        backgroundColor: const Color(0xFFFBE19D),
      ),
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
                    height: 180,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 30),

                const Text(
                  "Lengkapi Data Diri",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F1724),
                  ),
                ),
                const SizedBox(height: 30),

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

                const SizedBox(height: 30),

                // SAVE BUTTON
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _saveCompleteProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B7B48),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 14),
                        ),
                        child: const Text("Simpan",
                            style:
                                TextStyle(fontSize: 16, color: Colors.white)),
                      ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
