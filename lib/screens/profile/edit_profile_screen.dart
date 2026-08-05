import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _usernameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _ageCtrl;
  late TextEditingController _heightCtrl;
  final _passwordCtrl = TextEditingController(); // Optional update

  late String _gender;
  late String _goal;
  late String _activityLevel;
  
  bool _isLoading = false;

  final _goals = [
    {'value': 'fat_loss', 'label': 'Fat Loss', 'icon': Icons.trending_down, 'color': AppTheme.caloriesOrange},
    {'value': 'muscle_gain', 'label': 'Muscle Gain', 'icon': Icons.fitness_center, 'color': AppTheme.proteinBlue},
    {'value': 'maintenance', 'label': 'Maintenance', 'icon': Icons.balance, 'color': AppTheme.accentTeal},
  ];

  final _activities = [
    {'value': 'sedentary', 'label': 'Sedentary', 'desc': 'Little or no exercise'},
    {'value': 'light', 'label': 'Light', 'desc': '1-3 days/week'},
    {'value': 'moderate', 'label': 'Moderate', 'desc': '3-5 days/week'},
    {'value': 'very_active', 'label': 'Very Active', 'desc': '6-7 days/week'},
    {'value': 'athlete', 'label': 'Athlete', 'desc': 'Professional level'},
  ];

  @override
  void initState() {
    super.initState();
    final profile = context.read<AuthProvider>().profile!;
    
    _usernameCtrl = TextEditingController(text: profile.username);
    _phoneCtrl = TextEditingController(text: profile.phone);
    _ageCtrl = TextEditingController(text: profile.age.toString());
    _heightCtrl = TextEditingController(text: profile.heightCm.toString());
    
    _gender = profile.gender;
    _goal = profile.goal;
    _activityLevel = profile.activityLevel;
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _phoneCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);

    final success = await context.read<AuthProvider>().updateProfileData(
      username: _usernameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text),
      heightCm: double.tryParse(_heightCtrl.text),
      gender: _gender,
      goal: _goal,
      activityLevel: _activityLevel,
      password: _passwordCtrl.text.isNotEmpty ? _passwordCtrl.text : null,
    );

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.read<AuthProvider>().error ?? 'Update failed'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Personal Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)),
              const SizedBox(height: 16),
              
              _buildTextField('Full Name', _usernameCtrl, Icons.person_outline),
              const SizedBox(height: 12),
              _buildTextField('Phone Number', _phoneCtrl, Icons.phone_outlined, keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              
               Row(
                children: [
                  Expanded(child: _buildTextField('Age', _ageCtrl, Icons.cake_outlined, keyboardType: TextInputType.number)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildTextField('Height (cm)', _heightCtrl, Icons.height, keyboardType: TextInputType.number)),
                ],
              ),
              const SizedBox(height: 20),

              const Text('Gender', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _genderCard('male', 'Male', Icons.male)),
                  const SizedBox(width: 14),
                  Expanded(child: _genderCard('female', 'Female', Icons.female)),
                ],
              ),
              const SizedBox(height: 24),

              const Text('Fitness Goal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)),
              const SizedBox(height: 10),
              ..._goals.map((g) => _buildGoalCard(g)).toList(),
              
              const SizedBox(height: 24),
              const Text('Activity Level', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)),
              const SizedBox(height: 10),
               ..._activities.map((a) => _buildActivityCard(a)).toList(),

              const SizedBox(height: 24),
              const Divider(color: Colors.white24),
              const SizedBox(height: 10),
              
              const Text('Security', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.errorRed)),
              const SizedBox(height: 10),
              const Text('Leave blank to keep current password', style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 8),
              _buildTextField('New Password (Optional)', _passwordCtrl, Icons.lock_outline,  isPassword: true),

              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSave,
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Changes', style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController ctrl, IconData icon, {TextInputType? keyboardType, bool isPassword = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white),
      validator: (val) => val == null || val.isEmpty && !isPassword ? 'Required' : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.textSecondary),
        filled: true,
        fillColor: AppTheme.cardDark,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _genderCard(String value, String label, IconData icon) {
    final selected = _gender == value;
    return GestureDetector(
      onTap: () => setState(() => _gender = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryGreen.withValues(alpha: 0.15) : AppTheme.cardDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppTheme.primaryGreen : Colors.transparent),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? AppTheme.primaryGreen : AppTheme.textSecondary),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: selected ? AppTheme.primaryGreen : AppTheme.textSecondary, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

   Widget _buildGoalCard(Map<String, dynamic> g) {
    final selected = _goal == g['value'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () => setState(() => _goal = g['value'] as String),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected ? (g['color'] as Color).withValues(alpha: 0.12) : AppTheme.cardDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? g['color'] as Color : Colors.transparent),
          ),
          child: Row(
            children: [
              Icon(g['icon'] as IconData, color: g['color'] as Color),
              const SizedBox(width: 12),
              Text(g['label'] as String, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: selected ? g['color'] as Color : Colors.white)),
              const Spacer(),
              if (selected) Icon(Icons.check_circle, color: g['color'] as Color, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivityCard(Map<String, dynamic> a) {
    final selected = _activityLevel == a['value'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () => setState(() => _activityLevel = a['value'] as String),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppTheme.accentTeal.withValues(alpha: 0.12) : AppTheme.cardDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? AppTheme.accentTeal : Colors.transparent),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a['label'] as String, style: TextStyle(fontWeight: FontWeight.w600, color: selected ? AppTheme.accentTeal : Colors.white)),
                    Text(a['desc'] as String, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
              if (selected) const Icon(Icons.check_circle, color: AppTheme.accentTeal, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
