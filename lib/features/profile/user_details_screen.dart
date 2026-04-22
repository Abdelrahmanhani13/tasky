import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/widgets/custom_text_field.dart';
import 'package:tasky/providers/user_provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';

class UserDetailsScreen extends StatefulWidget {
  const UserDetailsScreen({super.key});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quoteController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Pre-fill with current values from provider (no rebuild needed)
    final user = context.read<UserProvider>();
    _nameController.text = user.userName;
    _quoteController.text = user.motivationQuote;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Details')),
      body: Padding(
        padding: EdgeInsets.all(AppSizes.p16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                controller: _nameController,
                hintText: 'Enter your name ...',
                textTitle: 'User Name',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              SizedBox(height: AppSizes.h20),
              CustomTextField(
                controller: _quoteController,
                hintText: 'One task at a time. One step closer.',
                textTitle: 'Motivation Quote',
                maxLines: 6,
              ),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff15B86C),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.r100),
                  ),
                  minimumSize: Size.fromHeight(AppSizes.h48),
                  elevation: 0,
                ),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    // Capture navigator before async gap
                    final nav = Navigator.of(context);
                    await context.read<UserProvider>().saveUser(
                          name: _nameController.text.trim(),
                          quote: _quoteController.text.trim(),
                        );
                    if (mounted) nav.pop();
                  }
                },
                child: const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
