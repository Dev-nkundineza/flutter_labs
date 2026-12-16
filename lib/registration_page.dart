import 'package:material_ui/material_ui.dart';
import 'students_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  // ----- 1. The name tag for our form -----
  final _formKey = GlobalKey<FormState>();

  // ----- 2. Remote controls for the text boxes -----
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  // ----- 3. The STATE: things that can change -----
  final List<String> _courses = [
    'Mobile Apps',
    'Web Development',
    'Databases',
    'Networking',
  ];
  String _selectedCourse = 'Mobile Apps';
  String _level = 'Basic';
  double _age = 20;
  bool _wantsNewsletter = true;
  bool _isSaving = false;

  // Clean up the remote controls when the page is closed
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

 void _clearForm() {
    _formKey.currentState!.reset();
    _nameController.clear();
    _emailController.clear();
    setState(() {
      _selectedCourse = _courses.first;
      _level = 'Basic';
      _age = 20;
      _wantsNewsletter = true;
    });
  }

  // Save the student to Firestore
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // 1. Show the spinner
    setState(() {
      _isSaving = true;
    });

    try {
      // 2. Put a new "paper" in the "students" drawer
      await FirebaseFirestore.instance.collection('students').add({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'course': _selectedCourse,
        'level': _level,
        'age': _age.round(),
        'newsletter': _wantsNewsletter,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 3. Tell the user it worked
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student saved successfully!')),
      );
      _clearForm();
    } catch (error) {
      // Something went wrong (for example no internet)
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save: $error')),
      );
    } finally {
      // 4. Hide the spinner, whatever happened
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ----- 5. A small helper to draw section titles -----
  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  // ----- 6. The screen -----
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Registration'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt),
            tooltip: 'See all students',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StudentsPage()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name
              _sectionTitle('Full name'),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'e.g. Alice Uwase',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null; // null means "all good"
                },
              ),

              // Email
              _sectionTitle('Email'),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'you@example.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (value) {
                  if (value == null || !value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),

              // Age slider
              _sectionTitle('Age: ${_age.round()}'),
              Slider(
                value: _age,
                min: 16,
                max: 60,
                divisions: 44,
                label: _age.round().toString(),
                onChanged: (newValue) {
                  setState(() {
                    _age = newValue;
                  });
                },
              ),

              // Course dropdown
              _sectionTitle('Course'),
              DropdownButtonFormField<String>(
                initialValue: _selectedCourse,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.school_outlined),
                ),
                items: _courses
                    .map((course) => DropdownMenuItem(
                          value: course,
                          child: Text(course),
                        ))
                    .toList(),
                onChanged: (newValue) {
                  setState(() {
                    _selectedCourse = newValue!;
                  });
                },
              ),

              // Level selector
              _sectionTitle('Your level'),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'Basic', label: Text('Basic')),
                    ButtonSegment(value: 'Medium', label: Text('Medium')),
                    ButtonSegment(value: 'Pro', label: Text('Pro')),
                  ],
                  selected: {_level},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _level = selection.first;
                    });
                  },
                ),
              ),

              // Newsletter switch
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Send me the newsletter'),
                value: _wantsNewsletter,
                onChanged: (newValue) {
                  setState(() {
                    _wantsNewsletter = newValue;
                  });
                },
              ),

              // Save button
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  // null disables the button while saving
                  onPressed: _isSaving ? null : _submit,
                  child: _isSaving
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(strokeWidth: 3),
                        )
                      : const Text('Save student', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}