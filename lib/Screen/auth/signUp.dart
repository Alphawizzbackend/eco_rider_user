import 'dart:convert';
import 'dart:io';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:eco_rider_user/Screen/auth/loginScreen.dart';
import 'package:eco_rider_user/Screen/privecy/privecy.dart';
import 'package:eco_rider_user/Screen/termcondition/termCondition.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiConstants.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/Colors.dart';
import '../../Helper/customeTost.dart';
import '../../Helper/extension.dart';
import '../../Helper/loadingwidget.dart';
import '../../Model/cityModel.dart';
import '../../Widget/custom_app_button.dart';
import '../../Widget/responsive_layout.dart';
import '../../Helper/responsive.dart';
import 'custumScreen.dart';

class SignUpScr extends StatefulWidget {
  String? mobile;

  /// Proof that the OTP for [mobile] was entered.
  String? signupToken;
  SignUpScr({super.key, this.mobile, this.signupToken});

  @override
  State<SignUpScr> createState() => _SignUpScrState();
}

class _SignUpScrState extends State<SignUpScr> with SafeSetState {
  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  final confirmPasswordC = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  TextEditingController citySearchController = TextEditingController();

  dynamic _selectecity;
  String? selectCityId;

  @override
  void dispose() {
    citySearchController.dispose();
    super.dispose();
  }

  CityModel? cityModel;
  Future<void> getCity() async {
    try {
      var request =
          http.MultipartRequest('POST', Uri.parse('${baseUrl}apigetCity'));

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        var result = await response.stream.bytesToString();
        var finalResult = jsonDecode(result);
        if (finalResult['status'] == true) {
          setState(() {
            cityModel = CityModel.fromJson(finalResult);
          });
        } else {
          customSnackbar(context, finalResult['message'].toString());
        }
      } else {
        customSnackbar(context, 'Unable to load cities');
      }
    } catch (_) {
      customSnackbar(context, 'Unable to load cities');
    }
  }

  @override
  void initState() {
    super.initState();
    getCity();
    mobilecontroller.text = widget.mobile.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: Stack(
          children: [
            customAuthDegine(context, "assets/images/sign up.png"),
            ResponsiveFillCard(
              type: OverlayCardType.authSignup,
              child: Column(
                  children: [
                    const SizedBox(height: 13),
                    Row(
                      children: [
                        Text(
                          'Sign Up',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 13),
                    const SizedBox(height: 25),
                    TextFormField(
                      controller: ownernameController,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'[a-zA-Z\s]')),
                      ],
                      decoration: InputDecoration(
                        prefixIcon: const Icon(
                          Icons.person,
                          color: AppColors.tabtextColor,
                        ),
                        hintText: 'Owner Name *',
                        hintStyle: const TextStyle(fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(vertical: 5),
                        focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide:
                                const BorderSide(color: Colors.red, width: 2)),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: const BorderSide(
                                color: AppColors.tabtextColor, width: 2)),
                        errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide:
                                const BorderSide(color: Colors.red, width: 2)),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              const BorderSide(color: AppColors.tabtextColor),
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please Enter Owner Name';
                        }
                        if (value.trim().length < 3) {
                          return 'Name must be at least 3 characters';
                        }
                        if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
                          return 'Only alphabets are allowed';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 5),
                    TextFormField(
                      controller: emailC,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(
                          Icons.email,
                          color: AppColors.tabtextColor,
                        ),
                        hintText: 'Email *',
                        hintStyle: const TextStyle(fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(vertical: 5),
                        focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide:
                                const BorderSide(color: Colors.red, width: 2)),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: const BorderSide(
                                color: AppColors.tabtextColor, width: 2)),
                        errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide:
                                const BorderSide(color: Colors.red, width: 2)),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              const BorderSide(color: AppColors.tabtextColor),
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please Enter Email';
                        }
                        String pattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
                        RegExp regex = RegExp(pattern);
                        if (!regex.hasMatch(value)) {
                          return 'Please Enter Valid Email (e.g., example@gmail.com)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      maxLength: 10,
                      controller: mobilecontroller,
                      readOnly: true,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        counterText: "",
                        prefixIcon: const Icon(
                          Icons.call,
                          color: AppColors.tabtextColor,
                        ),
                        hintText: 'Mobile Number',
                        hintStyle: const TextStyle(fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(vertical: 5),
                        focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide:
                                const BorderSide(color: Colors.red, width: 2)),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: const BorderSide(
                                color: AppColors.tabtextColor, width: 2)),
                        errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide:
                                const BorderSide(color: Colors.red, width: 2)),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              const BorderSide(color: AppColors.tabtextColor),
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please Enter Mobile Number';
                        } else if (value.length < 10) {
                          return 'Please Enter Valid Mobile Number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 5),
                    Container(
                      height: 50,
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                            MediaQuery.of(context).size.width / 2),
                        border: Border.all(
                            width: 2,
                            color: genderError
                                ? Colors.red
                                : AppColors.tabtextColor),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.person_outline,
                            color: AppColors.tabtextColor,
                          ),
                          Expanded(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton2(
                                hint: const Padding(
                                  padding: EdgeInsets.only(left: 10),
                                  child: Text(
                                    'Select Gender *',
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: TextStyle(
                                        color: AppColors.tabtextColor,
                                        fontSize: 13),
                                  ),
                                ),
                                value: _selectvehiclecat,
                                onChanged: (newValue) {
                                  setState(() {
                                    _selectvehiclecat = newValue.toString();
                                    genderError = false;
                                  });
                                },
                                items: selectvehicle_List.map((location) {
                                  return DropdownMenuItem(
                                    value: location,
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 10),
                                      child: Text(
                                        location,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (genderError)
                      const Padding(
                        padding: EdgeInsets.only(left: 15, top: 5),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Please Select Gender',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      ),
                    const SizedBox(height: 5),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: _pickDob,
                      child: Container(
                        height: 50,
                        width: MediaQuery.of(context).size.width,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                              MediaQuery.of(context).size.width / 2),
                          border: Border.all(
                              width: 2,
                              color: dobError
                                  ? Colors.red
                                  : AppColors.tabtextColor),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              color: AppColors.tabtextColor,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _selectedDob == null
                                  ? 'Date of Birth *'
                                  : '${_selectedDob!.day.toString().padLeft(2, '0')}-${_selectedDob!.month.toString().padLeft(2, '0')}-${_selectedDob!.year}',
                              style: TextStyle(
                                fontSize: 13,
                                color: _selectedDob == null
                                    ? AppColors.tabtextColor
                                    : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (dobError)
                      const Padding(
                        padding: EdgeInsets.only(left: 15, top: 5),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Please Select Date of Birth',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Container(
                      height: 50,
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                            MediaQuery.of(context).size.width / 2),
                        border: Border.all(
                            width: 2,
                            color: cityError
                                ? Colors.red
                                : AppColors.tabtextColor),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.location_city,
                            color: AppColors.tabtextColor,
                          ),
                          Expanded(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton2<String>(
                                isExpanded: true,
                                hint: const Padding(
                                  padding: EdgeInsets.only(left: 10),
                                  child: Text(
                                    'Select City *',
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: AppColors.tabtextColor,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                value: selectCityId,
                                onChanged: (String? newValue) {
                                  setState(() {
                                    selectCityId = newValue;
                                    cityError = false;
                                  });
                                },
                                items: cityModel?.data.map((dynamic location) {
                                      return DropdownMenuItem<String>(
                                        value: location.id?.toString() ?? '',
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(left: 10),
                                          child: Text(
                                            location.name?.toString() ??
                                                'Unknown',
                                            style:
                                                const TextStyle(fontSize: 13),
                                          ),
                                        ),
                                      );
                                    }).toList() ??
                                    [],
                                dropdownSearchData: DropdownSearchData<String>(
                                  searchController: citySearchController,
                                  searchInnerWidgetHeight: 50,
                                  searchInnerWidget: Container(
                                    height: 50,
                                    padding: const EdgeInsets.only(
                                      top: 8,
                                      bottom: 4,
                                      right: 8,
                                      left: 8,
                                    ),
                                    child: TextFormField(
                                      controller: citySearchController,
                                      decoration: InputDecoration(
                                        isDense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                        hintText: 'Search city...',
                                        hintStyle:
                                            const TextStyle(fontSize: 12),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: const BorderSide(
                                            color: AppColors.tabtextColor,
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  searchMatchFn: (item, searchValue) {
                                    try {
                                      final cityData =
                                          cityModel?.data.firstWhere(
                                        (city) =>
                                            city.id?.toString() == item.value,
                                      );

                                      if (cityData == null) return false;

                                      final cityName = cityData.name
                                              ?.toString()
                                              .toLowerCase() ??
                                          '';
                                      return cityName
                                          .contains(searchValue.toLowerCase());
                                    } catch (e) {
                                      return false;
                                    }
                                  },
                                ),
                                onMenuStateChange: (isOpen) {
                                  if (!isOpen) {
                                    citySearchController.clear();
                                  }
                                },
                                buttonStyleData: const ButtonStyleData(
                                  height: 50,
                                  padding: EdgeInsets.only(left: 10, right: 10),
                                ),
                                iconStyleData: const IconStyleData(
                                  icon: Icon(
                                    Icons.arrow_drop_down,
                                    color: AppColors.tabtextColor,
                                  ),
                                  iconSize: 24,
                                ),
                                dropdownStyleData: DropdownStyleData(
                                  maxHeight: 300,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    color: Colors.white,
                                  ),
                                  elevation: 8,
                                  scrollbarTheme: ScrollbarThemeData(
                                    radius: const Radius.circular(40),
                                    thickness: MaterialStateProperty.all(6),
                                    thumbVisibility:
                                        MaterialStateProperty.all(true),
                                  ),
                                ),
                                menuItemStyleData: const MenuItemStyleData(
                                  height: 40,
                                  padding: EdgeInsets.only(left: 10, right: 10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (cityError)
                      const Padding(
                        padding: EdgeInsets.only(left: 15, top: 5),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Please Select City',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    const SizedBox(height: 8),
                    const SizedBox(height: 5),
                    TextFormField(
                      controller: referalController,
                      keyboardType: TextInputType.text,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(
                          Icons.card_giftcard,
                          color: AppColors.tabtextColor,
                        ),
                        hintText: 'Referral Code (Optional)',
                        hintStyle: const TextStyle(fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(vertical: 5),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: const BorderSide(
                              color: AppColors.tabtextColor, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: const BorderSide(
                              color: AppColors.tabtextColor, width: 2),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: const BorderSide(
                              color: AppColors.tabtextColor, width: 2),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              const BorderSide(color: AppColors.tabtextColor),
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      // No validator for optional field
                    ),
                    const SizedBox(height: 12),
                    // Terms & Conditions + Privacy Policy checkbox
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Checkbox(
                          value: _acceptedTerms,
                          activeColor: AppColors.tabtextColor,
                          onChanged: (val) {
                            setState(() {
                              _acceptedTerms = val ?? false;
                            });
                          },
                        ),
                        Expanded(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'I agree to the ',
                                style: TextStyle(fontSize: 12),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const TermsConditionScrr(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Terms & Conditions',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                              const Text(
                                ' and ',
                                style: TextStyle(fontSize: 12),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const PrivecyScr(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Privacy Policy',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_termsError)
                      const Padding(
                        padding: EdgeInsets.only(left: 15, bottom: 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Please accept Terms & Conditions and Privacy Policy',
                            style: TextStyle(color: Colors.red, fontSize: 11),
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () {
                        if (isLoading) return;
                        signUp();
                      },
                      child: !isLoading
                          ? CustomButton(
                              textt: "Continue",
                            )
                          : LoadingWidget(context),
                    ),
                    const SizedBox(height: 50),
                    InkWell(
                      onTap: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                          (route) => false,
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Already have an account?",
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            " Log In",
                            style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 15,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 100)
                  ],
                ),
            ),
          ],
        ),
      ),
    );
  }

  TextEditingController ownernameController = TextEditingController();
  TextEditingController referalController = TextEditingController();
  TextEditingController registrationNoController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController mobilecontroller = TextEditingController();

  bool isLoading = false;
  bool _acceptedTerms = false;
  bool _termsError = false;
  bool _obscureText = true;
  String? _selectvehiclecat;
  List selectvehicle_List = ['Male', 'Female', 'Others'];
  bool genderError = false;
  bool cityError = false;
  bool dobError = false;
  DateTime? _selectedDob;

  Future<void> _pickDob() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Select Date of Birth',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.tabtextColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDob = picked;
        dobError = false;
      });
    }
  }
  var lat;
  var lang;

  void signUp() {
    setState(() {
      genderError = false;
      cityError = false;
      dobError = false;
      _termsError = false;
    });
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectvehiclecat == null || _selectvehiclecat!.isEmpty) {
      setState(() {
        genderError = true;
      });
      customSnackbar(context, 'Please select gender');
      return;
    }
    if (_selectedDob == null) {
      setState(() {
        dobError = true;
      });
      customSnackbar(context, 'Please select date of birth');
      return;
    }
    if (selectCityId == null || selectCityId!.isEmpty) {
      setState(() {
        cityError = true;
      });
      customSnackbar(context, 'Please select city');
      return;
    }
    if (!_acceptedTerms) {
      setState(() {
        _termsError = true;
      });
      customSnackbar(context, 'Please accept Terms & Conditions and Privacy Policy');
      return;
    }
    setState(() {
      isLoading = true;
    });
    var param = {
      'user_fullname': ownernameController.text.trim(),
      'user_email': emailC.text.trim(),
      'user_phone': mobilecontroller.text.trim(),
      'signup_token': widget.signupToken.toString(),
      'gender': _selectvehiclecat.toString(),
      'dob': '${_selectedDob!.year}-${_selectedDob!.month.toString().padLeft(2, '0')}-${_selectedDob!.day.toString().padLeft(2, '0')}',

      'address': addressController.text.trim(),
      'city_id': selectCityId.toString(),
      'password': passwordC.text,
      'rc_number': registrationNoController.text.trim(),
      'friends_code': referalController.text.trim(),
    };
    List<Map<String, dynamic>> imagefile = [];
    apiBaseHelper
        .postMultipartAPICall(registrationurl, param, imagefile)
        .then((getData) {
      bool error = getData['status'];
      String msg = getData['message'];
      if (error == true) {
        if (!mounted) return;
        customSnackbar(context, msg.toString());
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => LoginPage(),
            ),
            (route) => false);
        setState(() {
          isLoading = false;
        });
      } else {
        customSnackbar(context, msg.toString());
        setState(() {
          isLoading = false;
        });
      }
    }).catchError((error) {
      customSnackbar(context, 'Something went wrong');
      setState(() {
        isLoading = false;
      });
    });
  }
}
