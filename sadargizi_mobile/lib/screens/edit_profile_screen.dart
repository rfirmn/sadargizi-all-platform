import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:project_capstone_1/providers/user_provider.dart';
import 'package:project_capstone_1/widgets/form_widget.dart';
import 'package:project_capstone_1/services/api_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _emailController = TextEditingController();

  String? _gender;
  DateTime? _birthDate;
  String? _activity;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    // Baca data dari UserProvider (sudah di-fetch saat login)
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.userProfile;
    if (user == null) return;

    _nameController.text = user.name;
    _emailController.text = user.email;

    final profile = user.profile;
    _gender = profile.gender;
    _birthDate = profile.birthDate;
    _heightController.text = profile.heightCm?.toString() ?? '';
    _weightController.text = profile.weightKg?.toString() ?? '';
    _activity = profile.activity;
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);

      // Update profil kesehatan (PUT /auth/profile)
      await userProvider.updateProfile(
        gender: _gender,
        birthDate: _birthDate,
        heightCm: double.tryParse(_heightController.text.trim()),
        weightKg: double.tryParse(_weightController.text.trim()),
        activity: _activity,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profil berhasil diperbarui!"),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) Navigator.pop(context);
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(e.message), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBE19D),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF6B7B48)),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      Image.asset(
                        'assets/images/illustrations/Reset-Password-3-Streamline-Milano.png',
                        height: 180,
                      ),
                      const SizedBox(height: 30),
                      const Text(
                        "Edit Profile",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F1724),
                        ),
                      ),
                      const SizedBox(height: 30),

                      CustomTextField(
                        hint: "Nama",
                        controller: _nameController,
                        validator: (val) =>
                            val == null || val.isEmpty ? "Nama wajib diisi" : null,
                      ),

                      CustomDropdownField(
                        hint: "Jenis Kelamin",
                        value: _gender,
                        items: const ["Laki-laki", "Perempuan"],
                        onChanged: (val) => setState(() => _gender = val),
                      ),

                      CustomDatePickerField(
                        hint: "Tanggal Lahir",
                        selectedDate: _birthDate,
                        onDateSelected: (date) =>
                            setState(() => _birthDate = date),
                      ),

                      CustomTextField(
                        hint: "Tinggi (cm)",
                        controller: _heightController,
                        keyboardType: TextInputType.number,
                        validator: (val) =>
                            val == null || val.isEmpty ? "Tinggi wajib diisi" : null,
                      ),

                      CustomTextField(
                        hint: "Berat (kg)",
                        controller: _weightController,
                        keyboardType: TextInputType.number,
                        validator: (val) =>
                            val == null || val.isEmpty ? "Berat wajib diisi" : null,
                      ),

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
                        onChanged: (val) => setState(() => _activity = val),
                      ),

                      const SizedBox(height: 25),

                      ElevatedButton(
                        onPressed: _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B7B48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 40),
                        ),
                        child: const Text(
                          "Save",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),

                      const SizedBox(height: 10),

                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade400,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 40),
                        ),
                        child: const Text(
                          "Cancel",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
