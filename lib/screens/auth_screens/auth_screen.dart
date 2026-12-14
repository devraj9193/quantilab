import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controllers/providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/button_widget.dart';
import '../my_appointment_screens/widgets/reports_widget/custom_date_text_field.dart';
import 'forgot_password_screens/forgot_password_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final formKey = GlobalKey<FormState>();
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();
  bool passwordVisibility = false;

  @override
  void dispose() {
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final provider = Provider.of<AuthProvider>(context);

    return PopScope(
      canPop: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: responsive.isMobile ? 0 : 28.w),
        child: Scaffold(
          backgroundColor: gWhiteColor,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            "assets/images/logo1.png",
                            height: 8.h,
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 4.h),
                            child: Text('Login', style: TextStyles().headingText()),
                          ),
                          _buildForm(provider),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(AuthProvider provider) {
    return Form(
      key: formKey,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextFieldHeading("Email"),
            CustomTextField(
              controller: provider.emailController,
              hintText: "Email",
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              focusNode: emailFocusNode,
              onFieldSubmitted: (_) {
                FocusScope.of(context).requestFocus(passwordFocusNode);
              },
              borderType: TextFieldBorderType.full,
              prefixIcon: Icons.mail_outline_sharp,
              suffixWidget: _buildEmailSuffix(provider),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your Email ID';
                }
                if (!RegExp(
                    r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$")
                    .hasMatch(value)) {
                  return 'Please enter a valid Email ID';
                }
                return null;
              },
            ),
            SizedBox(height: 2.h),
            _buildTextFieldHeading("Password"),
            CustomTextField(
              controller: provider.passwordController,
              hintText: "Password",
              textInputAction: TextInputAction.done,
              focusNode: passwordFocusNode,
              obscureText: !passwordVisibility,
              borderType: TextFieldBorderType.full,
              prefixIcon: Icons.lock_outline_sharp,
              suffixWidget: InkWell(
                onTap: () => setState(() => passwordVisibility = !passwordVisibility),
                child: Icon(
                  passwordVisibility
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: passwordVisibility ? Colors.teal : Colors.grey,
                ),
              ),
              onFieldSubmitted: (_) async {
                if (formKey.currentState!.validate()) {
                  await provider.login(context);
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Please enter a password";
                }
                if (value.length < 6) {
                  return "Password must be at least 6 characters long";
                }
                return null;
              },
            ),
            SizedBox(height: 1.5.h),
            Align(
              alignment: Alignment.bottomRight,
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                ),
                child: Padding(
                  padding: EdgeInsets.only(right: 3.w),
                  child: Text(
                    'Forgot Password?',
                    style: TextStyle(
                      fontFamily: fontMedium,
                      color: buttonColor,
                      fontSize: fontSize15,
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: EdgeInsets.only(top: 5.h, bottom: 5.h),
                child: ButtonWidget(
                  text: "Login",
                  onPressed: provider.isLoading
                      ? () {}
                      : () async {
                    if (formKey.currentState!.validate()) {
                      await provider.login(context);
                    }
                  },
                  isLoading: provider.isLoading,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextFieldHeading(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 1.w, bottom: 1.h),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: fontMedium,
          color: primaryColor,
          fontSize: fontSize16,
        ),
      ),
    );
  }

  Widget _buildEmailSuffix(AuthProvider provider) {
    final text = provider.emailController.text;
    final isValid = RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$").hasMatch(text);

    if (text.isEmpty) return const SizedBox();
    if (!isValid) {
      return InkWell(
        onTap: () => provider.emailController.clear(),
        child: const Icon(Icons.close, color: gBlackColor, size: 15),
      );
    } else {
      return Icon(Icons.check_circle, color: primaryColor, size: 15.dp);
    }
  }
}

// class AuthScreen extends StatefulWidget {
//   const AuthScreen({super.key});
//
//   @override
//   State createState() => _AuthScreenState();
// }
//
// class _AuthScreenState extends State<AuthScreen> {
//   final formKey = GlobalKey<FormState>();
//   final pref = AppConfig().preferences!;
//   bool passwordVisibility = false;
//
//   Future<bool> _onWillPop() {
//     AppConfig().showSheet(
//       context,
//       const ExitWidget(),
//       bottomSheetHeight: 45.h,
//       isDismissible: true,
//     );
//     return Future.value(false);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<AuthProvider>(context); // moved to top-level
//
//     return WillPopScope(
//       onWillPop: _onWillPop,
//       child: Scaffold(
//         backgroundColor: gWhiteColor,
//         body: SafeArea(
//           child: LayoutBuilder(
//             builder: (context, constraints) {
//               return SingleChildScrollView(
//                 physics: const BouncingScrollPhysics(),
//                 child: ConstrainedBox(
//                   constraints: BoxConstraints(minHeight: constraints.maxHeight),
//                   child: IntrinsicHeight(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Image.asset(
//                           "assets/images/logo1.png",
//                           height: 8.h,
//                         ),
//                         Padding(
//                           padding: EdgeInsets.symmetric(vertical: 4.h),
//                           child: Text(
//                             'Login',
//                             style: TextStyles().headingText(),
//                           ),
//                         ),
//                         buildForm(provider),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget buildForm(AuthProvider provider) {
//     return Form(
//       key: formKey,
//       child: Padding(
//         padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             buildTextFieldHeading("Email"),
//             CustomTextField(
//               controller: provider.emailController,
//               hintText: "Email",
//               keyboardType: TextInputType.emailAddress,
//               borderType: TextFieldBorderType.full,
//               prefixIcon: Icons.mail_outline_sharp,
//               suffixWidget: (!RegExp(
//                   r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$")
//                   .hasMatch(provider.emailController.text))
//                   ? provider.emailController.text.isEmpty
//                   ? const SizedBox()
//                   : InkWell(
//                 onTap: () => provider.emailController.clear(),
//                 child: const Icon(Icons.close,
//                     color: gBlackColor, size: 15),
//               )
//                   : Icon(Icons.check_circle, color: primaryColor, size: 15.dp),
//               validator: (value) {
//                 if (value!.isEmpty) return 'Please enter your Email ID';
//                 if (!RegExp(
//                     r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$")
//                     .hasMatch(value)) {
//                   return 'Please enter a valid Email ID';
//                 }
//                 return null;
//               },
//               focusNode: provider.emailFocusNode,
//               onFieldSubmitted: (_) {
//                 FocusScope.of(context).requestFocus(provider.passwordFocusNode);
//               },
//             ),
//             SizedBox(height: 2.h),
//             buildTextFieldHeading("Password"),
//             CustomTextField(
//               controller: provider.passwordController,
//               hintText: "Password",
//               fillColor: Colors.transparent,
//               borderType: TextFieldBorderType.full,
//               prefixIcon: Icons.lock_outline_sharp,
//               obscureText: !passwordVisibility,
//               onFieldSubmitted: (_) async {
//                 if (formKey.currentState!.validate()) {
//                   await provider.login(context);
//                 }
//               },
//               suffixWidget: InkWell(
//                 onTap: () {
//                   setState(() {
//                     passwordVisibility = !passwordVisibility;
//                   });
//                 },
//                 child: Icon(
//                   passwordVisibility
//                       ? Icons.visibility_outlined
//                       : Icons.visibility_off_outlined,
//                   color: passwordVisibility ? Colors.teal : Colors.grey,
//                 ),
//               ),
//               validator: (value) {
//                 if (value == null || value.isEmpty) {
//                   return "Please enter a password";
//                 }
//                 if (value.length < 6) {
//                   return "Password must be at least 6 characters long";
//                 }
//                 return null;
//               },
//             ),
//             SizedBox(height: 1.5.h),
//             GestureDetector(
//               onTap: () => Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
//               ),
//               child: Align(
//                 alignment: Alignment.bottomRight,
//                 child: Padding(
//                   padding: EdgeInsets.only(right: 3.w),
//                   child: Text(
//                     'Forgot Password?',
//                     style: TextStyle(
//                         fontFamily: fontMedium,
//                         color: buttonColor,
//                         fontSize: fontSize15),
//                   ),
//                 ),
//               ),
//             ),
//             Center(
//               child: Padding(
//                 padding: EdgeInsets.only(top: 5.h, bottom: 5.h),
//                 child: ButtonWidget(
//                   text: "Login",
//                   onPressed: provider.isLoading
//                       ? () {}
//                       : () async {
//                           if (formKey.currentState!.validate()) {
//                             await provider.login(context);
//                           }
//                         },
//                   isLoading: provider.isLoading,
//                   buttonWidth: 40.w,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget buildTextFieldHeading(String title) {
//     return Padding(
//       padding: EdgeInsets.only(left: 1.w, bottom: 1.h),
//       child: Text(
//         title,
//         style: TextStyle(
//             fontFamily: fontMedium, color: primaryColor, fontSize: fontSize16),
//       ),
//     );
//   }
// }
