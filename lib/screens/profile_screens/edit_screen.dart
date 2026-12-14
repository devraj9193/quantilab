import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:quantilab_web/utils/navigation_helper.dart';
import '../../dashboard_screen.dart';
import '../../utils/app_config.dart';
import '../../utils/constants.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/common_app_bar_widget.dart';
import '../../widgets/common_widgets.dart';
import '../home_screens/home_screen.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final formKey = GlobalKey<FormState>();
  final pref = AppConfig().preferences!;
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController ageController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController sosMobileController = TextEditingController();
  late bool passwordVisibility;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    passwordVisibility = false;
  }

  bool validEmail(String email) {
    return RegExp(
            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email);
  }

  bool isPhone(String input) =>
      RegExp(r'^(?:[+0]9)?[0-9]{10}$').hasMatch(input);

  bool _isValidAge(String age) {
    if (age.isEmpty) return false;
    int? ageValue = int.tryParse(age);
    return ageValue != null && ageValue >= 1 && ageValue <= 120;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: gWhiteColor,
      appBar: CommonAppBarWidget(
        showLogo: true,
        onBackTap: () {
          Navigator.pop(context);
        },
      ),
      body: SafeArea(
        child: buildForm(),
      ),
    );
  }

  buildForm() {
    return Form(
      key: formKey,
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(left: 5.w, right: 5.w, top: 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Edit Profile',
                style: TextStyles().headingText(),
              ),
              SizedBox(height: 2.h),
              buildTextFieldHeading("First Name"),
              buildTextField(
                controller: firstNameController,
                hintText: "Enter your First name",
                type: TextInputType.name,
                isPassword: false,
                prefixWidget: Icon(
                  Icons.person,
                  color: gHintTextColor,
                  size: 15.dp,
                ),
                validation: (value) {
                  if (value!.isEmpty ||
                      !RegExp(r"^[a-z A-Z]").hasMatch(value)) {
                    return 'Please enter your First Name';
                  } else {
                    return null;
                  }
                },
              ),
              SizedBox(height: 2.h),
              buildTextFieldHeading("Last Name"),
              buildTextField(
                controller: lastNameController,
                hintText: "Enter your Last name",
                type: TextInputType.name,
                isPassword: false,
                prefixWidget: Icon(
                  Icons.person,
                  color: gHintTextColor,
                  size: 15.dp,
                ),
                validation: (value) {
                  if (value!.isEmpty ||
                      !RegExp(r"^[a-z A-Z]").hasMatch(value)) {
                    return 'Please enter your Last Name';
                  } else {
                    return null;
                  }
                },
              ),
              SizedBox(height: 2.h),
              buildTextFieldHeading("Age"),
              buildTextField(
                controller: ageController,
                hintText: "Enter your Age",
                type: TextInputType.number,
                isPassword: false,
                prefixWidget: Icon(
                  Icons.person,
                  color: gHintTextColor,
                  size: 15.dp,
                ),
                validation: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Age is required";
                  } else if (!_isValidAge(value.trim())) {
                    return "Enter a valid age (1-120)";
                  }
                  return null;
                },
              ),
              SizedBox(height: 2.h),
              buildTextFieldHeading("Email"),
              buildTextField(
                controller: emailController,
                hintText: "Email",
                type: TextInputType.emailAddress,
                isPassword: false,
                prefixWidget: Icon(
                  Icons.mail_outline_sharp,
                  color: gHintTextColor,
                  size: 15.dp,
                ),
                suffixWidget: (!RegExp(
                            r"^[a-zA-Z0-9.a-zA-Z0-9!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                        .hasMatch(emailController.value.text))
                    ? emailController.text.isEmpty
                        ? Container(
                            width: 0,
                          )
                        : InkWell(
                            onTap: () {
                              emailController.clear();
                            },
                            child: const Icon(
                              Icons.close,
                              color: gBlackColor,
                              size: 15,
                            ),
                          )
                    : Icon(
                        Icons.check_circle,
                        color: primaryColor,
                        size: 15.dp,
                      ),
                validation: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter your Email ID';
                  } else if (!validEmail(value)) {
                    return 'Please enter your valid Email ID';
                  } else {
                    return null;
                  }
                },
              ),
              SizedBox(height: 2.h),
              buildTextFieldHeading("Mobile No"),
              buildTextField(
                controller: mobileController,
                hintText: "Enter your Mobile No",
                type: TextInputType.phone,
                isPassword: false,
                prefixWidget: Icon(
                  Icons.phone,
                  color: gHintTextColor,
                  size: 15.dp,
                ),
                suffixWidget: (mobileController.text.length != 10 &&
                        mobileController.text.isNotEmpty)
                    ? InkWell(
                        onTap: () {
                          mobileController.clear();
                        },
                        child: const Icon(
                          Icons.cancel_outlined,
                          color: gBlackColor,
                        ),
                      )
                    : (mobileController.text.length == 10)
                        ? Icon(
                            Icons.check_circle_outline,
                            color: primaryColor,
                            size: 2.h,
                          )
                        : const SizedBox(),
                validation: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter your Mobile Number';
                  } else if (!isPhone(value)) {
                    return 'Please enter valid Mobile Number';
                  } else {
                    return null;
                  }
                },
              ),
              SizedBox(height: 2.h),
              buildTextFieldHeading("Address"),
              buildTextField(
                controller: addressController,
                hintText: "Enter your Address",
                type: TextInputType.streetAddress,
                isPassword: false,
                prefixWidget: Icon(
                  Icons.location_on,
                  color: gHintTextColor,
                  size: 15.dp,
                ),
                validation: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please Enter your Address";
                  }
                  return null;
                },
              ),
              SizedBox(height: 2.h),
              buildTextFieldHeading("Password"),
              buildTextField(
                controller: passwordController,
                hintText: "Password",
                type: TextInputType.visiblePassword,
                isPassword: !passwordVisibility,
                prefixWidget: Icon(
                  Icons.lock_outline_sharp,
                  color: gHintTextColor,
                  size: 15.dp,
                ),
                suffixWidget: InkWell(
                  onTap: () {
                    setState(() {
                      passwordVisibility = !passwordVisibility;
                    });
                  },
                  child: Icon(
                    passwordVisibility
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: passwordVisibility ? primaryColor : gHintTextColor,
                    size: 15.dp,
                  ),
                ),
                validation: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter the Password';
                  }
                  if (!RegExp('[a-zA-Z]')
                      // RegExp(
                      //         r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{6,20}$')
                      .hasMatch(value)) {
                    return 'Password may contains alpha numeric';
                  }
                  if (value.length < 6 || value.length > 20) {
                    return 'Password must me 6 to 20 characters';
                  }
                  if (!RegExp('[a-zA-Z]')
                      // RegExp(
                      //         r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{6,20}$')
                      .hasMatch(value)) {
                    return 'Password must contains \n '
                        '1-symbol 1-alphabet 1-number';
                  }
                  return null;
                },
              ),
              SizedBox(height: 2.h),
              Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 2.h, bottom: 2.h),
                  child: ButtonWidget(
                    text: "Submit",
                    onPressed: isLoading
                        ? () {}
                        : () {
                            if (firstNameController.text.trim().isEmpty ||
                                lastNameController.text.trim().isEmpty ||
                                emailController.text.trim().isEmpty ||
                                mobileController.text.trim().isEmpty ||
                                addressController.text.trim().isEmpty ||
                                passwordController.text.trim().isEmpty ||
                                sosMobileController.text.trim().isEmpty) {
                              AppConfig().showSnackBar(
                                  context, "All fields are required",
                                  isError: true);
                              return;
                            }
                            if (formKey.currentState!.validate()) {
                              NavigationHelper.push(context,
                                  const DashboardScreen(initialIndex: 1));
                              // onSubmit();
                            }
                          },
                    isLoading: isLoading,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void onSubmit() async {
    print("--- Edit User ---");

    setState(() {
      isLoading = true;
    });

    try {
      Map m = {
        'first_name': firstNameController.text,
        'last_name': lastNameController.text,
        'email': emailController.text,
        'password': passwordController.text,
        'address': addressController.text,
        'age': ageController.text,
        'mobile': mobileController.text,
        'sos_number': sosMobileController.text,
      };

      print("Map $m");

      // final res = await supabase.from('users').insert(m);
      //
      // print("response : $res");

      NavigationHelper.push(context,
          const DashboardScreen(initialIndex: 1));
      AppConfig()
          .showSnackBar(context, "Registered Successfully", isError: false);
      setState(() {
        isLoading = false;
      });
    } catch (error) {
      setState(() {
        isLoading = false;
      });
      AppConfig()
          .showSnackBar(context, 'Unexpected error occurred', isError: true);
    }
    setState(() {
      isLoading = false;
    });
  }
}
