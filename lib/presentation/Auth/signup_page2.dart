import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Services/auth_services.dart';
import '../../Utils/dimentions.dart';
import '../../Widgets/custom_button.dart';
import '../../Widgets/custom_text_form_field.dart';
import '../../Widgets/gradiant_scaffold.dart';
import '../../Widgets/Dialogs/thanks_dialog_widget.dart';
import '../../data/location_loader.dart';
import '../Screens/main_layout.dart';

class UserDataScreen extends StatefulWidget {
  final String firstName;
  final String secondName;
  final String email;
  final String password;
  final String userId;

  const UserDataScreen({
    super.key,
    required this.secondName,
    required this.firstName,
    required this.email,
    required this.password,
    required this.userId,
  });

  @override
  State<UserDataScreen> createState() => _UserDataScreenState();
}

class _UserDataScreenState extends State<UserDataScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _supabase = Supabase.instance.client;

  Map<String, dynamic>? locationData;
  String? _errorMessage;
  bool _isLoading = true;
  String? selectedGovernorate;
  String? selectedCenter;
  String? selectedVillage;

  final List<String> bloodTypes = [
    "-B",
    "+B",
    "-A",
    "+A",
    "+O",
    "-O",
    "-AB",
    "+AB",
  ];
  String? selectedType;
  final auth = AuthService();

  @override
  void initState() {
    super.initState();
    _loadLocationDataWithTimeout();
  }

  Future<void> _loadLocationDataWithTimeout() async {
    try {
      final rawData = await LocationLoader.loadLocationData().timeout(
        const Duration(seconds: 20),
        onTimeout: () => throw TimeoutException(
          'تحميل البيانات استغرق وقتاً طويلاً',
          const Duration(seconds: 10),
        ),
      );

      Map<String, dynamic> transformedData = {};
      if (rawData.containsKey('المحافظات')) {
        for (var govObj in rawData['المحافظات'] as List<dynamic>) {
          String govName = govObj['المحافظة'] as String;
          transformedData[govName] = {
            'المراكز': govObj['المراكز'] as List<dynamic>,
          };
        }
      }

      if (mounted) {
        setState(() {
          locationData = transformedData;
          _isLoading = false;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'فشل في تحميل البيانات: ${e.toString()}';
        });
      }
      print('Error loading location data: $e');
    }
  }

  List<String> get centers {
    if (selectedGovernorate == null || locationData == null) return [];
    final centersList =
        locationData![selectedGovernorate]!['المراكز'] as List<dynamic>;
    return centersList.map((e) => e['name'] as String).toList();
  }

  List<String> get villages {
    if (selectedGovernorate == null ||
        selectedCenter == null ||
        locationData == null)
      return [];
    final centersList =
        locationData![selectedGovernorate]!['المراكز'] as List<dynamic>;
    final center = centersList.firstWhere(
      (c) => c['name'] == selectedCenter,
      orElse: () => null,
    );
    if (center == null) return [];
    return List<String>.from(center['القرى'] ?? []);
  }

  String? validatePhone(value) {
    if (value == null || value.trim().isEmpty) return 'الرجاء إدخال رقم الهاتف';
    final phone = value.trim();
    final egyptPhoneRegex = RegExp(r'^(?:\+201|01)[0-2,5]{1}[0-9]{8}$');
    if (!egyptPhoneRegex.hasMatch(phone)) return 'الرجاء إدخال رقم صحيح';
    return null;
  }

  Future<void> _createAccount() async {
    print('🔥 === SAVE PROFILE ULTIMATE FIX ===');
    String userId = widget.userId;
    print('✅ Passed User ID: $userId');
    final currentUser = _supabase.auth.currentUser;
    if (currentUser != null) {
      print('✅ Current User ID: ${currentUser.id}');
      // Use current user ID if it's valid and different from passed ID
      if (currentUser.id.isNotEmpty && currentUser.id != 'uid') {
        userId = currentUser.id;
      }
    }

    // ✅ Enhanced UUID validation
    final uuidRegex = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    );
    if (userId.isEmpty || userId == 'uid' || !uuidRegex.hasMatch(userId)) {
      print('❌ INVALID UUID: $userId');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'خطأ في نظام المصادقة: UUID غير صالح - يرجى إعادة التسجيل',
          ),
        ),
      );
      return;
    }

    if (selectedGovernorate == null ||
        selectedCenter == null ||
        selectedVillage == null ||
        selectedType == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("يرجى اختيار جميع الحقول")));
      return;
    }

    if (_formKey.currentState!.validate()) {
      try {
        print('✅ Starting profile insertion with UUID: $userId');

        // ✅ البيانات النهائية - تأكد من أن الـ ID هو UUID صالح
        final Map<String, dynamic> data = {
          'id': userId, // ✅ هذا يجب أن يكون UUID صالح
          'email': widget.email,
          'first_name': widget.firstName,
          'second_name': widget.secondName,
          'phone': _phoneController.text.trim(),
          'blood_type': selectedType!,
          'governorate': selectedGovernorate!,
          'center': selectedCenter!,
          'village': selectedVillage!,
          'last_donate': null,
          'fcm_token': '',
        };

        print('📦 Final Data:');
        print('📦 id: ${data['id']} (type: ${data['id'].runtimeType})');
        print('📦 email: ${data['email']}');
        print('📦 first_name: ${data['first_name']}');

        // ✅ Double-check UUID before insertion
        if (data['id'] == 'uid' || data['id'].toString().isEmpty) {
          throw Exception(
            'UUID corruption detected before insertion: ${data['id']}',
          );
        }

        // ✅ الإدراج مع معالجة أفضل للأخطاء
        final response = await _supabase
            .from('users')
            .insert(data)
            .select()
            .single();

        print('🎉 INSERT SUCCESS! Response: $response');

        // ✅ تحقق من تسجيل الدخول
        final session = _supabase.auth.currentSession;
        print('🔐 Current Session: ${session != null}');
        print('👤 Current User ID: ${_supabase.auth.currentUser?.id}');

        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const ThanksDialog(),
          );
          await Future.delayed(const Duration(seconds: 2));
          Navigator.pop(context);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => MainLayout()),
          );
        }
      } catch (e) {
        print('❌ ULTIMATE INSERT ERROR: $e');
        print('❌ Error details: ${e.toString()}');
        print('❌ User ID that caused error: $userId');

        // ✅ عرض رسالة خطأ واضحة ومفيدة
        String errorMessage = 'خطأ غير معروف';
        if (e.toString().contains('uid')) {
          errorMessage = 'خطأ في نظام المستخدم - يرجى إعادة التسجيل من البداية';
        } else if (e.toString().contains('uuid') ||
            e.toString().contains('22P02')) {
          errorMessage = 'خطأ في معرف المستخدم - يرجى إعادة التسجيل';
        } else if (e.toString().contains('auth')) {
          errorMessage = 'خطأ في المصادقة - يرجى إعادة تسجيل الدخول';
        } else if (e.toString().contains('duplicate') ||
            e.toString().contains('unique')) {
          errorMessage = 'هذا الحساب موجود بالفعل';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Widget build(BuildContext context) {
    if (_isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('خطأ: $_errorMessage'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadLocationDataWithTimeout,
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    return GradientScaffold(
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Form(
          key: _formKey,
          child: Padding(
            padding: EdgeInsets.all(Dimensions.screenPadding),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Image.asset(
                    'Assets/Icon/bloodicon.png',
                    height: Dimensions.containerSS,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.7),
                      borderRadius: BorderRadius.circular(Dimensions.radiusL),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(Dimensions.screenPadding),
                      child: Column(
                        children: [
                          Text(
                            "أدخل بياناتك",
                            style: TextStyle(
                              fontSize: Dimensions.fontHero,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: Dimensions.sizedBoxH24),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisSpacing: Dimensions.sizedBoxW16,
                                  mainAxisSpacing: Dimensions.sizedBoxH16,
                                  crossAxisCount: 4,
                                ),
                            itemCount: bloodTypes.length,
                            itemBuilder: (context, index) {
                              final type = bloodTypes[index];
                              final isSelected = selectedType == type;
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => selectedType = type),
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? Colors.red
                                        : Colors.grey.shade200,
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.red.shade700
                                          : Colors.red.withOpacity(.4),
                                      width: 2,
                                    ),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: Colors.red.withOpacity(
                                                0.4,
                                              ),
                                              blurRadius: 8,
                                            ),
                                          ]
                                        : [],
                                  ),
                                  child: Center(
                                    child: Text(
                                      type,
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.black,
                                        fontSize: Dimensions.fontMedium,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: Dimensions.sizedBoxH24),
                          CustomTextFormField(
                            controller: _phoneController,
                            labelText: 'رقم الهاتف',
                            hintText: '01012345678',
                            prefixIcon: Icons.phone,
                            isPassword: false,
                            keyboardType: TextInputType.phone,
                            validator: validatePhone,
                            height: Dimensions.textFieldHeight,
                            borderRadius: Dimensions.textFieldRadius,
                            padding: Dimensions.textFieldPadding,
                            fontSize: Dimensions.textFieldFontSize,
                          ),
                          SizedBox(height: Dimensions.sizedBoxH24),

                          DropdownButtonFormField<String>(
                            validator: (v) =>
                                v == null ? "اختر المحافظة" : null,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  Dimensions.radiusM,
                                ),
                              ),
                            ),
                            hint: const Text("اختر المحافظة"),
                            value: selectedGovernorate,
                            items: locationData?.keys
                                .map(
                                  (gov) => DropdownMenuItem(
                                    value: gov,
                                    child: Text(gov),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) => setState(() {
                              selectedGovernorate = value;
                              selectedCenter = null;
                              selectedVillage = null;
                            }),
                          ),
                          SizedBox(height: Dimensions.sizedBoxH24),

                          DropdownButtonFormField<String>(
                            validator: (v) =>
                                v == null ? "اختر المركز" : null,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  Dimensions.radiusM,
                                ),
                              ),
                            ),
                            hint: const Text("اختر المركز"),
                            value: centers.contains(selectedCenter ?? '')
                                ? selectedCenter
                                : null,
                            items: centers
                                .map(
                                  (center) => DropdownMenuItem(
                                    value: center,
                                    child: Text(center),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) => setState(() {
                              selectedCenter = value;
                              selectedVillage = null;
                            }),
                          ),
                          SizedBox(height: Dimensions.sizedBoxH24),

                          DropdownButtonFormField<String>(
                            validator: (v) =>
                                v == null ? "اختر المنطقة" : null,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  Dimensions.radiusM,
                                ),
                              ),
                            ),
                            hint: const Text("اختر المنطقة"),
                            value: villages.contains(selectedVillage ?? '')
                                ? selectedVillage
                                : null,
                            items: villages
                                .map(
                                  (village) => DropdownMenuItem(
                                    value: village,
                                    child: Text(village),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => selectedVillage = value),
                          ),

                          SizedBox(height: Dimensions.sizedBoxH24),

                          // زر الحفظ
                          CustomButton(
                            onPressed: _createAccount,
                            child: Text(
                              "حفظ",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: Dimensions.fontLarge,
                              ),
                            ),
                          ),
                          SizedBox(height: Dimensions.sizedBoxH24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
