import 'package:flutter/material.dart';
import '../../widgets/forms/text_input.dart';
import '../../widgets/forms/email_input.dart';
import '../../widgets/forms/phone_input.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextInput(
                controller: _firstNameController,
                label: 'First Name',
                validator: (value) =>
                    value!.isEmpty ? 'Enter first name' : null,
              ),
              const SizedBox(height: 12),
              TextInput(
                controller: _lastNameController,
                label: 'Last Name',
                validator: (value) => value!.isEmpty ? 'Enter last name' : null,
              ),
              const SizedBox(height: 12),
              EmailInput(controller: _emailController),
              const SizedBox(height: 12),
              PhoneInput(controller: _phoneController),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // TODO: Save profile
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
