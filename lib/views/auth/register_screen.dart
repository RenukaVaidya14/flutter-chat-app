// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
//
// import 'login_screen.dart';
//
// class RegisterScreen extends StatefulWidget {
//   const RegisterScreen({super.key});
//
//   @override
//   State<RegisterScreen> createState() =>
//       _RegisterScreenState();
// }
//
// class _RegisterScreenState
//     extends State<RegisterScreen> {
//
//   final emailController =
//   TextEditingController();
//
//   final passwordController =
//   TextEditingController();
//
//   final confirmPasswordController =
//   TextEditingController();
//
//   bool isLoading = false;
//
//   Future<void> registerUser() async {
//
//     if (passwordController.text.trim() !=
//         confirmPasswordController.text.trim()) {
//
//       ScaffoldMessenger.of(context)
//           .showSnackBar(
//         const SnackBar(
//           content:
//           Text("Passwords do not match"),
//         ),
//       );
//
//       return;
//     }
//
//     try {
//
//       setState(() {
//         isLoading = true;
//       });
//
//       await FirebaseAuth.instance
//           .createUserWithEmailAndPassword(
//         email: emailController.text.trim(),
//         password:
//         passwordController.text.trim(),
//       );
//
//       ScaffoldMessenger.of(context)
//           .showSnackBar(
//         const SnackBar(
//           content:
//           Text("Registration Successful"),
//         ),
//       );
//
//       Navigator.pushReplacement(
//         context,
//
//         MaterialPageRoute(
//           builder: (context) =>
//           const LoginScreen(),
//         ),
//       );
//
//     } on FirebaseAuthException catch (e) {
//
//       ScaffoldMessenger.of(context)
//           .showSnackBar(
//         SnackBar(
//           content: Text(e.message.toString()),
//         ),
//       );
//
//     } finally {
//
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//
//     return Scaffold(
//
//       appBar: AppBar(
//         title: const Text("Register"),
//       ),
//
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//
//         child: Column(
//           mainAxisAlignment:
//           MainAxisAlignment.center,
//
//           children: [
//
//             /// Email
//             TextField(
//               controller: emailController,
//
//               decoration: const InputDecoration(
//                 labelText: "Email",
//                 border: OutlineInputBorder(),
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             /// Password
//             TextField(
//               controller: passwordController,
//               obscureText: true,
//
//               decoration: const InputDecoration(
//                 labelText: "Password",
//                 border: OutlineInputBorder(),
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             /// Confirm Password
//             TextField(
//               controller:
//               confirmPasswordController,
//
//               obscureText: true,
//
//               decoration: const InputDecoration(
//                 labelText: "Confirm Password",
//                 border: OutlineInputBorder(),
//               ),
//             ),
//
//             const SizedBox(height: 30),
//
//             /// Register Button
//             SizedBox(
//               width: double.infinity,
//
//               child: ElevatedButton(
//
//                 onPressed: isLoading
//                     ? null
//                     : registerUser,
//
//                 child: isLoading
//                     ? const CircularProgressIndicator(
//                   color: Colors.white,
//                 )
//                     : const Text("Register"),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() =>
      _RegisterScreenState();
}

class _RegisterScreenState
    extends State<RegisterScreen> {

  final emailController =
  TextEditingController();

  final passwordController =
  TextEditingController();

  final confirmPasswordController =
  TextEditingController();

  bool isLoading = false;

  Future<void> registerUser() async {

    /// Password Match Check
    if (passwordController.text.trim() !=
        confirmPasswordController.text.trim()) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
          Text("Passwords do not match"),
        ),
      );

      return;
    }

    try {

      setState(() {
        isLoading = true;
      });

      /// Create User
      UserCredential userCredential =
      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(

        email: emailController.text.trim(),

        password:
        passwordController.text.trim(),
      );

      /// Save User in Firestore
      await FirebaseFirestore.instance
          .collection("users")
          .doc(userCredential.user!.uid)
          .set({

        "uid": userCredential.user!.uid,

        "email":
        emailController.text.trim(),
      });

      /// Success Message
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
          Text("Registration Successful"),
        ),
      );

      /// Navigate Login Screen
      Navigator.pushReplacement(
        context,

        MaterialPageRoute(
          builder: (context) =>
          const LoginScreen(),
        ),
      );

    } on FirebaseAuthException catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
          Text(e.message.toString()),
        ),
      );

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );

    } finally {

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Register"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [

            /// Email
            TextField(
              controller: emailController,

              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            /// Password
            TextField(
              controller: passwordController,
              obscureText: true,

              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            /// Confirm Password
            TextField(
              controller:
              confirmPasswordController,

              obscureText: true,

              decoration: const InputDecoration(
                labelText: "Confirm Password",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            /// Register Button
            SizedBox(
              width: double.infinity,

              child: ElevatedButton(

                onPressed:
                isLoading ? null : registerUser,

                child: isLoading
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text("Register"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}