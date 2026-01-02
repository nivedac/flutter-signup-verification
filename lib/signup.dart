import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'verification.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  bool showPassword = false;
  bool isChecked = false;
  bool isLoading = false;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ✅ FIXED EMAIL VALIDATION (SAFE)
  bool _isValidEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  Future<void> _signUp() async {
    // 1️⃣ Form validation
    if (!_formKey.currentState!.validate()) return;

    // 2️⃣ Checkbox validation (THIS WAS MISSING)
    if (!isChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please agree to the Terms of Service and Privacy Policy'),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(
          'https://phplaravel-1505866-5773612.cloudwaysapps.com/api/v1/auth/signup/email',
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'X-api-key': 'TGXQtSz2urPsU0IszGdqczlmZXudYXzQ',
        },
        body: jsonEncode({
          'username': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'password': _passwordController.text,
        }),
      );

      // Debug: Print response for troubleshooting
      debugPrint('=== API RESPONSE ===');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');
      debugPrint('====================');

      final responseData = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'User registered successfully, please verify your email',
            ),
          ),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VerificationPage(email: _emailController.text.trim()),
          ),
        );
      } else if (response.statusCode == 401) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid API key.')),
        );
      } else if (response.statusCode == 409) {
        // Handle 409 Conflict - email/username already exists
        String errorMsg = 'Registration failed';
        
        // Check if there are validation errors
        if (responseData['errors'] != null) {
          final errors = responseData['errors'] as Map<String, dynamic>;
          List<String> errorList = [];
          errors.forEach((key, value) {
            if (value is List && value.isNotEmpty) {
              errorList.add(value.first.toString());
            } else if (value is String) {
              errorList.add(value);
            }
          });
          if (errorList.isNotEmpty) {
            errorMsg = errorList.join('\n');
          }
        } else if (responseData['message'] != null) {
          errorMsg = responseData['message'].toString();
        }
        
        _showAlertDialog(errorMsg);
      } else if (response.statusCode == 422) {
        // Handle validation errors from API
        String errorMsg = 'Validation failed';
        if (responseData['errors'] != null) {
          final errors = responseData['errors'] as Map<String, dynamic>;
          List<String> errorList = [];
          errors.forEach((key, value) {
            if (value is List && value.isNotEmpty) {
              errorList.add(value.first.toString());
            } else if (value is String) {
              errorList.add(value);
            }
          });
          if (errorList.isNotEmpty) {
            errorMsg = errorList.join('\n');
          }
        } else if (responseData['message'] != null) {
          errorMsg = responseData['message'].toString();
        }
        _showAlertDialog(errorMsg);
      } else {
        // Handle other errors
        String errorMsg = responseData['message']?.toString() ?? 'Registration failed';
        
        // Check for validation errors in response
        if (responseData['errors'] != null) {
          final errors = responseData['errors'] as Map<String, dynamic>;
          List<String> errorList = [];
          errors.forEach((key, value) {
            if (value is List && value.isNotEmpty) {
              errorList.add(value.first.toString());
            } else if (value is String) {
              errorList.add(value);
            }
          });
          if (errorList.isNotEmpty) {
            errorMsg = errorList.join('\n');
          }
        }
        
        _showAlertDialog('Error ${response.statusCode}: $errorMsg');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Network error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _showAlertDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sign Up"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 56),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Username is required';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Email is required';
                  }
                  if (!_isValidEmail(value.trim())) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _passwordController,
                obscureText: !showPassword,
                decoration: InputDecoration(
                  labelText: "Password",
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      showPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        showPassword = !showPassword;
                      });
                    },
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Password is required';
                  }
                  if (value.length < 8) {
                    return 'Password must be at least 8 characters';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: isChecked,
                    onChanged: (value) {
                      setState(() {
                        isChecked = value!;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(color: Colors.black),
                        children: [
                          TextSpan(text: "By signing up you agree to the "),
                          TextSpan(
                            text:
                                "Terms of \n Service and Privacy Policy",
                            style: TextStyle(color: Colors.greenAccent),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent,
                  ),
                  onPressed: isLoading ? null : _signUp,
                  child: isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        )
                      : const Text(
                          "Sign Up",
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              ),

              const SizedBox(height: 24),

              // Divider with "or" text
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),

                      child: Text(
                        "or with",
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                          
                        ),
                      ),
                  ),
                  
                ],
              ),

              const SizedBox(height: 24),

              // Sign Up with Google button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey.shade400),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    // TODO: Implement Google Sign Up
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Google Sign Up coming soon!'),
                      ),
                    );
                  },
                  icon: Image.asset(
                    'assets/images/image.png',
                    width: 24,
                    height: 24,
                  ),
                  label: const Text(
                    "Sign Up with Google",
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

