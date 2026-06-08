import 'dart:convert';
import 'dart:io';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:eco_rider_user/Api%20services/api_services/apiConstants.dart';
import 'package:eco_rider_user/Screen/homepage/homePage.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/Colors.dart';
import '../../Helper/loadingwidget.dart';
import '../../Model/cityModel.dart';
import '../../Widget/custom_app_button.dart';

class UpdateProfile extends StatefulWidget {
  const UpdateProfile({Key? key}) : super(key: key);

  @override
  State<UpdateProfile> createState() => _UpdateProfileState();
}

class _UpdateProfileState extends State<UpdateProfile> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await getCity();
    await getuserdata();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: const Icon(
            Icons.arrow_back_ios_rounded,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.primary,
        title: const Text(
          "My Profile",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(left: 15, right: 15),
          child: Form(
            key: _formKey,
            child: Column(children: [
              const SizedBox(height: 10),
              Stack(
                children: [
                  userImg != null
                      ? CircleAvatar(
                          backgroundColor: AppColors.primary,
                          radius: 75,
                          child: CircleAvatar(
                            backgroundImage: FileImage(File(userImg!.path)),
                            radius: 70,
                          ),
                        )
                      : CircleAvatar(
                          backgroundColor: AppColors.primary,
                          radius: 75,
                          child: CircleAvatar(
                            backgroundImage: NetworkImage(imagepath.toString()),
                            radius: 70,
                          ),
                        ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: () {
                        showAlertDialog(context, 'profile');
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.edit,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: ownernameController,
                readOnly: true,
                onTap: () {
                  showEditDialog(context, 'Owner Name', ownernameController);
                },
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.person,
                    color: AppColors.tabtextColor,
                  ),
                  suffixIcon: const Icon(
                    Icons.edit,
                    color: AppColors.tabtextColor,
                    size: 20,
                  ),
                  hintText: 'Owner Name *',
                  hintStyle: const TextStyle(fontSize: 13),
                  contentPadding: const EdgeInsets.symmetric(vertical: 5),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.red, width: 1),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                        color: AppColors.tabtextColor, width: 1),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.red, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: AppColors.tabtextColor),
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please Enter Owner Name';
                  }
                  if (value.length < 3) {
                    return 'Name must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 9),
              TextFormField(
                controller: emailC,
                readOnly: true,
                onTap: () {
                  showEditDialog(context, 'Email', emailC, isEmail: true);
                },
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.email,
                    color: AppColors.tabtextColor,
                  ),
                  suffixIcon: const Icon(
                    Icons.edit,
                    color: AppColors.tabtextColor,
                    size: 20,
                  ),
                  hintText: 'Email *',
                  hintStyle: const TextStyle(fontSize: 13),
                  contentPadding: const EdgeInsets.symmetric(vertical: 5),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.red, width: 1),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                        color: AppColors.tabtextColor, width: 1),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.red, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: AppColors.tabtextColor),
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter email';
                  }
                  String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
                  RegExp regExp = RegExp(emailPattern);
                  if (!regExp.hasMatch(value)) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 9),
              TextFormField(
                readOnly: true,
                maxLength: 10,
                controller: mobilecontroller,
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
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.red, width: 1),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                        color: AppColors.tabtextColor, width: 1),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.red, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: AppColors.tabtextColor),
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please Enter Mobile Number';
                  }
                  if (value.length < 10) {
                    return 'Please Enter Valid Mobile Number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 9),
              InkWell(
                onTap: () {
                  showGenderDialog(context);
                },
                child: Container(
                  height: 50,
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                        MediaQuery.of(context).size.width / 2),
                    border: Border.all(width: 1, color: AppColors.blackTemp),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.person_outline,
                        color: AppColors.tabtextColor,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _selectvehiclecat ?? 'Select Gender',
                          style: TextStyle(
                            color: _selectvehiclecat == null
                                ? AppColors.tabtextColor
                                : Colors.black,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(right: 12),
                        child: Icon(
                          Icons.edit,
                          color: AppColors.tabtextColor,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_selectvehiclecat == null)
                const Padding(
                  padding: EdgeInsets.only(left: 15, top: 5),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Please select gender',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                ),
              const SizedBox(height: 9),
              // DOB Picker
              GestureDetector(
                onTap: _pickDob,
                child: Container(
                  height: 50,
                  width: MediaQuery.of(context).size.width,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                        width: 1,
                        color: dobError ? Colors.red : AppColors.tabtextColor),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        color: AppColors.tabtextColor,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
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
                      ),
                      const Icon(
                        Icons.edit,
                        color: AppColors.tabtextColor,
                        size: 20,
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
              const SizedBox(height: 9),
              // City Dropdown
              Container(
                height: 50,
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                      width: 1,
                      color: cityUpdateError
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
                              cityUpdateError = false;
                            });
                          },
                          items: cityModel?.data.map((dynamic location) {
                                return DropdownMenuItem<String>(
                                  value: location.id?.toString() ?? '',
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 10),
                                    child: Text(
                                      location.name?.toString() ?? 'Unknown',
                                      style: const TextStyle(fontSize: 13),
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
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  hintText: 'Search city...',
                                  hintStyle: const TextStyle(fontSize: 12),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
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
                                final cityData = cityModel?.data.firstWhere(
                                  (city) => city.id?.toString() == item.value,
                                );
                                if (cityData == null) return false;
                                final cityName =
                                    cityData.name?.toString().toLowerCase() ??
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
                              thumbVisibility: MaterialStateProperty.all(true),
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
              if (cityUpdateError)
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
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          if (_selectvehiclecat == null) {
                            Fluttertoast.showToast(msg: "Please select gender");
                            return;
                          }
                          if (_selectedDob == null) {
                            setState(() {
                              dobError = true;
                            });
                            Fluttertoast.showToast(
                                msg: 'Please select date of birth');
                            return;
                          }
                          if (selectCityId == null || selectCityId!.isEmpty) {
                            setState(() {
                              cityUpdateError = true;
                            });
                            Fluttertoast.showToast(msg: 'Please select city');
                            return;
                          }
                          updateProfile();
                        }
                      },
                      child: !isLoading
                          ? CustomButton(textt: "Update Profile")
                          : LoadingWidget(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
            ]),
          ),
        ),
      ),
    );
  }

  bool isLoading = false;
  var getdataa;
  var imagepath, licenseFront, licesneBack;
  String? _selectvehiclecat;
  List<String> selectvehicle_List = ['Male', 'Female', 'Others'];
  final emailC = TextEditingController();
  TextEditingController ownernameController = TextEditingController();
  TextEditingController mobilecontroller = TextEditingController();
  TextEditingController registrationCtr = TextEditingController();
  TextEditingController citySearchController = TextEditingController();

  CityModel? cityModel;
  String? selectCityId;
  DateTime? _selectedDob;
  bool dobError = false;
  bool cityUpdateError = false;

  Future<void> getCity() async {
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
      }
    }
  }

  Future<void> _pickDob() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? DateTime(2000, 1, 1),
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

  Future<void> getprivecy() async {
    setState(() {
      isLoading = true;
    });

    var headers = {
      'Cookie': 'ci_session=6c0fcaf4599389035573c1a4171e5a8fb5c97331'
    };
    var request =
        http.MultipartRequest('POST', Uri.parse('${baseUrl}apiprivacy_policy'));
    request.headers.addAll(headers);

    http.StreamedResponse response = await request.send();

    if (response.statusCode == 200) {
      var result = await response.stream.bytesToString();
      var finalresult = jsonDecode(result);

      if (finalresult['status'] == true) {
        setState(() {
          getdataa = finalresult['data'][0]['description'];
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } else {
      print(response.reasonPhrase);
    }
  }

  Future<void> getuserdata() async {
    setState(() {
      isLoading = true;
    });

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');

    var param = {
      'user_id': userId.toString(),
    };

    print("get data $param");

    final getDta = await apiBaseHelper.postAPICall(getprofileurl, param);
    bool error = getDta['status'];

    if (error == true) {
      String getGender = getDta['data']['gender'] ?? "";
      String capitalizedA = "";
      if (getGender.isNotEmpty) {
        capitalizedA =
            "${getGender[0].toUpperCase()}${getGender.substring(1)}";
      }

      if (selectvehicle_List.contains(capitalizedA)) {
        _selectvehiclecat = capitalizedA;
      } else {
        _selectvehiclecat = null;
      }

      // Parse DOB
      final String dobStr = getDta['data']['dob']?.toString() ?? "";
      if (dobStr.isNotEmpty) {
        try {
          final parts = dobStr.split('-');
          if (parts.length == 3) {
            _selectedDob = DateTime(
              int.parse(parts[0]),
              int.parse(parts[1]),
              int.parse(parts[2]),
            );
          }
        } catch (_) {}
      }

      final cityIdFromApi = getDta['data']['city_id']?.toString();
      // Only set selectCityId if the id actually exists in the loaded city list
      final validCityId = (cityModel != null &&
              cityModel!.data.any((c) => c.id == cityIdFromApi))
          ? cityIdFromApi
          : null;

      setState(() {
        ownernameController.text = getDta['data']['username'] ?? "";
        emailC.text = getDta['data']['email'] ?? "";
        registrationCtr.text = getDta['data']['rc_number'] ?? "";
        mobilecontroller.text = getDta['data']['mobile'] ?? "";
        imagepath = getDta['data']['image_path'] ?? "";
        licenseFront = getDta['data']['license_front_image'] ?? "";
        licesneBack = getDta['data']['license_back_image'] ?? "";
        selectCityId = validCityId;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  File? userImg, licenseFrontImg, licenseBackImg;

  Future<void> pickImage(ImageSource source, String type) async {
    final pickedFile = await ImagePicker().pickImage(
      source: source,
      maxHeight: 100,
      maxWidth: 100,
      imageQuality: 50,
    );
    if (pickedFile != null) {
      setState(() {
        if (type == 'profile') {
          userImg = File(pickedFile.path);
          print('============${userImg!.path}');
        }
        if (type == 'license_front') {
          licenseFrontImg = File(pickedFile.path);
          print('============${licenseFrontImg!.path}');
        }
        if (type == 'license_back') {
          licenseBackImg = File(pickedFile.path);
          print('============${licenseBackImg!.path}');
        }
      });
    }
  }

  // showAlertDialog(BuildContext context, String type) {
  //   AlertDialog alert = AlertDialog(
  //     actions: [
  //       Padding(
  //         padding: const EdgeInsets.only(right: 25),
  //         child: Container(
  //           height: 250,
  //           color: Colors.transparent,
  //           child: Container(
  //             decoration: const BoxDecoration(
  //               color: Colors.white,
  //               borderRadius: BorderRadius.only(
  //                 topLeft: Radius.circular(10.0),
  //                 topRight: Radius.circular(10.0),
  //               ),
  //             ),
  //             child: Column(
  //               children: [
  //                 const SizedBox(height: 10),
  //                 Container(
  //                   height: 5,
  //                   width: 150,
  //                   decoration: BoxDecoration(
  //                     borderRadius: BorderRadius.circular(75),
  //                     color: Colors.grey,
  //                   ),
  //                 ),
  //                 const SizedBox(height: 30),
  //                 const Text(
  //                   'Select Any One Option',
  //                   style: TextStyle(
  //                       fontSize: 17,
  //                       color: Colors.black,
  //                       fontWeight: FontWeight.bold),
  //                 ),
  //                 const SizedBox(height: 20),
  //                 InkWell(
  //                   onTap: () {
  //                     print(type);
  //                     Navigator.of(context).pop();
  //                     pickImage(ImageSource.gallery, type);
  //                   },
  //                   child: Card(
  //                     elevation: 5,
  //                     child: Container(
  //                       width: 200,
  //                       height: 50,
  //                       decoration: BoxDecoration(
  //                           borderRadius: BorderRadius.circular(8)),
  //                       child: const Center(child: Text('Select From Gallery')),
  //                     ),
  //                   ),
  //                 ),
  //                 const SizedBox(height: 30),
  //                 InkWell(
  //                   onTap: () {
  //                     print(type);
  //                     Navigator.of(context).pop();
  //                     pickImage(ImageSource.camera, type);
  //                   },
  //                   child: Card(
  //                     elevation: 5,
  //                     child: Container(
  //                       width: 200,
  //                       height: 50,
  //                       decoration: BoxDecoration(
  //                           borderRadius: BorderRadius.circular(8)),
  //                       child: const Center(child: Text('Select From Camera')),
  //                     ),
  //                   ),
  //                 )
  //               ],
  //             ),
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  //
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return alert;
  //     },
  //   );
  // }
  showAlertDialog(BuildContext context, String type) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return SafeArea(
          top: false,
          bottom: true,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25.0),
                topRight: Radius.circular(25.0),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                // Drag Handle
                Container(
                  height: 5,
                  width: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.grey.shade300,
                  ),
                ),
                const SizedBox(height: 25),

                // Title
                const Text(
                  'Choose Image Source',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Select an option to upload image',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 30),

                // Gallery Option
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                    pickImage(ImageSource.gallery, type);
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: Colors.blue.shade200,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.photo_library_rounded,
                            color: Colors.blue.shade700,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Gallery',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue.shade900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Choose from your photos',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.blue.shade700,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Camera Option
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                    pickImage(ImageSource.camera, type);
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: Colors.green.shade200,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.green.shade700,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Camera',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Take a new photo',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.green.shade700,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Cancel Button
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> updateProfile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');

    setState(() {
      isLoading = true;
    });

    var headers = {
      'Cookie': 'ci_session=954d3e2ef52b8cdb356371983e0cc1c32abf1538'
    };
    var request = http.MultipartRequest(
        'POST', Uri.parse('${baseUrl}update_userprofile'));
    request.fields.addAll({
      'user_id': userId.toString(),
      'user_fullname': ownernameController.text.toString(),
      'user_email': emailC.text.toString(),
      'gender': _selectvehiclecat.toString().toLowerCase(),
      'rc_number': registrationCtr.text,
      'city_id': selectCityId.toString(),
      'dob': _selectedDob != null
          ? '${_selectedDob!.year}-${_selectedDob!.month.toString().padLeft(2, '0')}-${_selectedDob!.day.toString().padLeft(2, '0')}'
          : '',
    });

    print('upadhfddddddddd:_____${request.fields}______');

    if (userImg != null) {
      request.files
          .add(await http.MultipartFile.fromPath('user_image', userImg!.path));
      print(request.files);
      print('userimage:_____${request.files}______');
    }
    if (licenseFrontImg != null) {
      request.files.add(await http.MultipartFile.fromPath(
          'license_front_image', licenseFrontImg!.path));
      print('PrintData:_____${request.fields}______');
    }
    if (licenseBackImg != null) {
      request.files.add(await http.MultipartFile.fromPath(
          'license_back_image', licenseBackImg!.path));
      print(request.files);
    }

    request.headers.addAll(headers);

    http.StreamedResponse response = await request.send();

    if (response.statusCode == 200) {
      print("rdsdsd ${response.statusCode} ");
      var result = await response.stream.bytesToString();
      var finalresult = jsonDecode(result);
      print("fjajak ${finalresult}");

      if (finalresult['status'] == true) {
        setState(() {
          isLoading = false;
        });
        Fluttertoast.showToast(msg: finalresult['message'].toString());
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomeScr()),
        );
      } else {
        setState(() {
          isLoading = false;
        });
        Fluttertoast.showToast(msg: finalresult['message'].toString());
      }
    } else {
      setState(() {
        isLoading = false;
      });
      print(response.reasonPhrase);
      Fluttertoast.showToast(msg: "Something went wrong");
    }
  }

  void showEditDialog(
      BuildContext context, String fieldName, TextEditingController controller,
      {bool isEmail = false}) {
    final editController = TextEditingController(text: controller.text);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text('Edit $fieldName'),
          content: TextFormField(
            controller: editController,
            autofocus: true,
            keyboardType:
                isEmail ? TextInputType.emailAddress : TextInputType.text,
            decoration: InputDecoration(
              hintText: 'Enter $fieldName',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                if (editController.text.isEmpty) {
                  Fluttertoast.showToast(msg: 'Please enter $fieldName');
                  return;
                }
                if (!isEmail && editController.text.length < 3) {
                  Fluttertoast.showToast(
                      msg: 'Name must be at least 3 characters');
                  return;
                }
                if (isEmail) {
                  String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
                  RegExp regExp = RegExp(emailPattern);
                  if (!regExp.hasMatch(editController.text)) {
                    Fluttertoast.showToast(
                        msg: 'Please enter a valid email address');
                    return;
                  }
                }
                setState(() {
                  controller.text = editController.text;
                });
                Navigator.pop(context);
              },
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void showGenderDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text('Select Gender'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: selectvehicle_List.map((gender) {
              return ListTile(
                title: Text(gender),
                leading: Radio<String>(
                  value: gender,
                  groupValue: _selectvehiclecat,
                  activeColor: AppColors.primary,
                  onChanged: (String? value) {
                    setState(() {
                      _selectvehiclecat = value;
                    });
                    Navigator.pop(context);
                  },
                ),
                onTap: () {
                  setState(() {
                    _selectvehiclecat = gender;
                  });
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
