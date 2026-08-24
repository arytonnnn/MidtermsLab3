import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sign Up Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      home: const SignUpScreen(),
    );
  }
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Dropdown: course
  String? _selectedCourse;
  final List<String> _courses = const [
    'BSIT',
    'BSCS',
    'BSN',
    'BSBA',
  ];

  // Radio: gender
  String _gender = 'Male';

  // Slider: notification volume
  double _notificationVolume = 50;

  // Date picker: birthdate
  DateTime? _birthDate;

  // Checkbox: terms
  bool _agreedToTerms = false;
  bool _showTermsError = false;

  // Gesture feedback state
  Color _gestureBoxColor = Colors.grey.shade400;
  String _gestureMessage = 'Tap, double tap, or long-press to sign up';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2005, 10, 5),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      helpText: 'Select your birthdate',
    );
    if (picked != null) {
      setState(() {
        _birthDate = picked;
      });
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

  // ---------- Gesture handlers ----------

  void _handleSingleTap() {
    if (!_validateForm()) return;
    setState(() {
      _gestureBoxColor = Colors.green;
      _gestureMessage = '👆 Single Tap Detected!';
    });
  }

  void _handleDoubleTap() {
    if (!_validateForm()) return;
    setState(() {
      _gestureBoxColor = Colors.orange;
      _gestureMessage = '👏 Double Tap Detected!';
    });
  }

  void _handleLongPress() {
    if (!_validateForm()) return;
    setState(() {
      _gestureBoxColor = Colors.red;
      _gestureMessage = '✋ Long Press Detected! Submitting...';
    });
    _submitForm();
  }

  // ---------- Validation ----------

  bool _validateForm() {
    final isFormValid = _formKey.currentState?.validate() ?? false;

    setState(() {
      _showTermsError = !_agreedToTerms;
    });

    if (_birthDate == null) {
      _showSnackBar('Please select your birthdate.');
      return false;
    }
    if (!_agreedToTerms) {
      _showSnackBar('You must agree to the Terms and Conditions.');
      return false;
    }
    return isFormValid;
  }

  void _submitForm() {
    _showSnackBar('🎉 Account created for ${_nameController.text}!');
  }


  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sign Up',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Fill in your details to create an account',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 24),

                // ---- Full name ----
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Full name cannot be empty.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ---- Email ----
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email address cannot be empty.';
                    }
                    final emailRegex =
                        RegExp(r'^[\w\.\-]+@[\w\-]+\.[a-zA-Z]{2,}$');
                    if (!emailRegex.hasMatch(value.trim())) {
                      return 'Enter a valid email address (e.g., name@example.com).';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ---- Password ----
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password cannot be empty.';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters long.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // ---- Course dropdown ----
                const Text('Course', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedCourse,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                  hint: const Text('Select your course'),
                  items: _courses
                      .map((course) => DropdownMenuItem(
                            value: course,
                            child: Text(course),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCourse = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select a course.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // ---- Gender radio ----
                const Text('Gender', style: TextStyle(fontWeight: FontWeight.w600)),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Male'),
                        value: 'Male',
                        groupValue: _gender,
                        onChanged: (value) => setState(() => _gender = value!),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Female'),
                        value: 'Female',
                        groupValue: _gender,
                        onChanged: (value) => setState(() => _gender = value!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ---- Notification volume slider ----
                Text(
                  'Notification Volume: ${_notificationVolume.round()}%',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Slider(
                  value: _notificationVolume,
                  min: 0,
                  max: 100,
                  divisions: 20,
                  label: '${_notificationVolume.round()}%',
                  onChanged: (value) {
                    setState(() => _notificationVolume = value);
                  },
                ),
                const SizedBox(height: 12),

                // ---- Birthdate picker ----
                const Text('Birthdate', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pickBirthDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(
                      _birthDate == null
                          ? 'Select your birthdate'
                          : _formatDate(_birthDate!),
                      style: TextStyle(
                        color: _birthDate == null
                            ? Colors.grey.shade600
                            : Colors.black87,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ---- Terms checkbox ----
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _agreedToTerms,
                  title: const Text('I agree to the Terms and Conditions'),
                  onChanged: (value) {
                    setState(() {
                      _agreedToTerms = value ?? false;
                      if (_agreedToTerms) _showTermsError = false;
                    });
                  },
                ),
                if (_showTermsError)
                  const Padding(
                    padding: EdgeInsets.only(left: 12, bottom: 8),
                    child: Text(
                      'You must accept the Terms and Conditions.',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 28),

                // ---- Gesture-driven Sign Up button ----
                GestureDetector(
                  onTap: _handleSingleTap,
                  onDoubleTap: _handleDoubleTap,
                  onLongPress: _handleLongPress,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: _gestureBoxColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _gestureMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Tap = Sign Up  •  Double Tap = Confirm  •  Long Press = Submit',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
