import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyASBUTYEXdaQdw5DV3_1kL4NojKkFp3EVs',
        appId: '1:957943539788:android:d001c02d430283d55dece9',
        messagingSenderId: '957943539788',
        projectId: 'toki-lite-1d591',
        storageBucket: 'toki-lite-1d591.firebasestorage.app',
      ),
    );
  } catch (e) {
    debugPrint('Firebase error: $e');
  }
  
    ErrorWidget.builder = (FlutterErrorDetails details) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF5),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: SingleChildScrollView(
            child: Text(
              'Error:\n${details.exception}',
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  };
  
  runApp(const TokiLiteApp());
}

class TokiLiteApp extends StatelessWidget {
  const TokiLiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toki Lite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFC107),
          primary: const Color(0xFFF5A623),
          surface: const Color(0xFFFFFDF5),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFDF5),
      ),
      home: Firebase.apps.isEmpty
          ? const LanguageScreen()
          : StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasData) {
                  return ProfileCheckScreen(user: snapshot.data!);
                }
                return const LanguageScreen();
              },
            ),
    );
  }
}


class ProfileCheckScreen extends StatelessWidget {
  final User user;
  const ProfileCheckScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(user.uid).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          return HomePage(
            isHindi: (data['language'] ?? 'hi') == 'hi',
            userName: data['name'] ?? 'User',
            gender: data['gender'] ?? 'male',
          );
        }
        return const GenderSetupScreen(isHindi: true);
      },
    );
  }
}
class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String selectedLang = 'hi';

  @override
  Widget build(BuildContext context) {
    final isHindi = selectedLang == 'hi';
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3C4),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFFFFC107), width: 2),
                ),
                child: const Icon(
                  Icons.mic_rounded,
                  size: 48,
                  color: Color(0xFFD98200),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Toki Lite',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF332900),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isHindi ? 'अपनी भाषा चुनें' : 'Choose your language',
                style: const TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 36),
              _langTile('hi', 'हिंदी', 'Hindi'),
              const SizedBox(height: 14),
              _langTile('en', 'English', 'अंग्रेज़ी'),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC107),
                    foregroundColor: const Color(0xFF332900),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LoginScreen(isHindi: isHindi),
                      ),
                    );
                  },
                  child: Text(
                    isHindi ? 'आगे बढ़ें' : 'Continue',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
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

  Widget _langTile(String code, String title, String subtitle) {
    final isSelected = selectedLang == code;
    return InkWell(
      onTap: () => setState(() => selectedLang = code),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF3C4) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isSelected ? const Color(0xFFF5A623) : const Color(0xFFEAE2C8),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.language_rounded,
              color: isSelected ? const Color(0xFFD98200) : Colors.grey,
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF332900),
                  ),
                ),
                Text(subtitle, style: const TextStyle(color: Colors.black54)),
              ],
            ),
            const Spacer(),
            if (isSelected)
              const Icon(Icons.check_circle_rounded, color: Color(0xFFD98200)),
          ],
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  final bool isHindi;
  const LoginScreen({super.key, required this.isHindi});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = FirebaseAuth.instance;
  bool isPhoneMode = true;
  bool isSignUp = false;
  bool isLoading = false;
  bool hidePassword = true;
  String? _verificationId;

  final phoneCtrl = TextEditingController();
  final otpCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: const Color(0xFF332900)),
    );
  }
  Future<void> _sendRealOTP() async {
    final phone = phoneCtrl.text.trim();
    if (phone.length != 10) {
      _showMsg(widget.isHindi
          ? 'सही 10 अंकों का मोबाइल नंबर डालें'
          : 'Enter a valid 10-digit mobile number');
      return;
    }
    setState(() => isLoading = true);
    await _auth.verifyPhoneNumber(
      phoneNumber: '+91$phone',
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
        if (mounted) setState(() => isLoading = false);
      },
      verificationFailed: (FirebaseAuthException e) {
        setState(() => isLoading = false);
        _showMsg(e.message ?? 'OTP failed');
      },
      codeSent: (String verId, int? resendToken) {
        setState(() {
          _verificationId = verId;
          isLoading = false;
        });
        _showMsg(widget.isHindi
            ? 'आपके नंबर पर असली OTP भेज दिया गया है'
            : 'Real OTP sent to your number');
      },
      codeAutoRetrievalTimeout: (String verId) {
        _verificationId = verId;
      },
    );
  }

  Future<void> _verifyRealOTP() async {
    if (_verificationId == null || otpCtrl.text.trim().length < 6) {
      _showMsg(widget.isHindi ? 'सही 6 अंकों का OTP डालें' : 'Enter 6-digit OTP');
      return;
    }
    setState(() => isLoading = true);
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otpCtrl.text.trim(),
      );
      await _auth.signInWithCredential(credential);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => GenderSetupScreen(isHindi: widget.isHindi),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      _showMsg(e.message ?? 'Invalid OTP');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _emailLoginOrSignup() async {
    final email = emailCtrl.text.trim();
    final pass = passCtrl.text.trim();
    if (!email.contains('@') || pass.length < 6) {
      _showMsg(widget.isHindi
          ? 'सही Gmail और कम से कम 6 अंकों का पासवर्ड डालें'
          : 'Enter valid email & min 6-char password');
      return;
    }
    setState(() => isLoading = true);
    try {
      if (isSignUp) {
        await _auth.createUserWithEmailAndPassword(
          email: email,
          password: pass,
        );
      } else {
        await _auth.signInWithEmailAndPassword(email: email, password: pass);
      }
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ProfileCheckScreen(user: _auth.currentUser!),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      _showMsg(e.message ?? 'Login failed');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = emailCtrl.text.trim();
    if (!email.contains('@')) {
      _showMsg(widget.isHindi
          ? 'पहले ऊपर अपना असली Gmail लिखें'
          : 'First enter your Gmail above');
      return;
    }
    try {
      await _auth.sendPasswordResetEmail(email: email);
      _showMsg(widget.isHindi
          ? 'आपके Gmail पर पासवर्ड बदलने का असली लिंक भेज दिया गया है'
          : 'Password reset link sent to your Gmail');
    } on FirebaseAuthException catch (e) {
      _showMsg(e.message ?? 'Error sending reset email');
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.isHindi;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                h ? 'लॉगिन करें' : 'Welcome back',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF332900),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                h
                    ? 'असली मोबाइल OTP या अपने Gmail से जुड़ें'
                    : 'Real Mobile OTP or Gmail Login',
                style: const TextStyle(fontSize: 15, color: Colors.black54),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3C4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => isPhoneMode = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isPhoneMode
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              h ? 'मोबाइल OTP' : 'Mobile OTP',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => isPhoneMode = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: !isPhoneMode
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: Text(
                              'Gmail / Email',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEAE2C8)),
                ),
                child: isPhoneMode ? _buildPhoneForm(h) : _buildEmailForm(h),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneForm(bool h) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          h ? 'मोबाइल नंबर' : 'Mobile Number',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: phoneCtrl,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          decoration: InputDecoration(
            prefixText: '+91  ',
            hintText: '9876543210',
            counterText: '',
            filled: true,
            fillColor: const Color(0xFFFFFDF5),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        if (_verificationId != null) ...[
          const SizedBox(height: 16),
          Text(
            h ? '6 अंकों का OTP डालें' : 'Enter 6-digit OTP',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: otpCtrl,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              hintText: '123456',
              counterText: '',
              filled: true,
              fillColor: const Color(0xFFFFFDF5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFC107),
              foregroundColor: const Color(0xFF332900),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: isLoading
                ? null
                : (_verificationId == null ? _sendRealOTP : _verifyRealOTP),
            child: isLoading
                ? const CircularProgressIndicator()
                : Text(
                    _verificationId == null
                        ? (h ? 'असली OTP भेजें' : 'Send OTP')
                        : (h ? 'वेरिफाई करें और लॉगिन करें' : 'Verify & Login'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmailForm(bool h) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          h ? 'असली Gmail / Email पता' : 'Gmail / Email Address',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'example@gmail.com',
            prefixIcon: const Icon(Icons.email_outlined),
            filled: true,
            fillColor: const Color(0xFFFFFDF5),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          h ? 'पासवर्ड' : 'Password',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: passCtrl,
          obscureText: hidePassword,
          decoration: InputDecoration(
            hintText: '••••••••',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                hidePassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () => setState(() => hidePassword = !hidePassword),
            ),
            filled: true,
            fillColor: const Color(0xFFFFFDF5),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _resetPassword,
            child: Text(
              h ? 'पासवर्ड भूल गए / बदलें?' : 'Forgot / Change Password?',
              style: const TextStyle(color: Color(0xFFD98200)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFC107),
              foregroundColor: const Color(0xFF332900),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: isLoading ? null : _emailLoginOrSignup,
            child: isLoading
                ? const CircularProgressIndicator()
                : Text(
                    isSignUp
                        ? (h ? 'नया अकाउंट बनाएं' : 'Create Account')
                        : (h ? 'लॉगिन करें' : 'Login'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: () => setState(() => isSignUp = !isSignUp),
            child: Text(
              isSignUp
                  ? (h
                      ? 'पहले से अकाउंट है? लॉगिन करें'
                      : 'Already have an account? Login')
                  : (h
                      ? 'नया अकाउंट बनाना चाहते हैं? साइन अप करें'
                      : 'New user? Create Account'),
              style: const TextStyle(color: Color(0xFF332900)),
            ),
          ),
        ),
      ],
    );
  }
}
class GenderSetupScreen extends StatefulWidget {
  final bool isHindi;
  const GenderSetupScreen({super.key, required this.isHindi});

  @override
  State<GenderSetupScreen> createState() => _GenderSetupScreenState();
}

class _GenderSetupScreenState extends State<GenderSetupScreen> {
  String selectedGender = '';
  bool isSaving = false;
  final nameCtrl = TextEditingController();

  Future<void> _saveToFirestore() async {
    final name = nameCtrl.text.trim();
    if (name.isEmpty || selectedGender.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isHindi
              ? 'कृपया नाम लिखें और Male/Female चुनें'
              : 'Enter name and select gender'),
        ),
      );
      return;
    }
    setState(() => isSaving = true);
    final user = FirebaseAuth.instance.currentUser!;
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': name,
      'gender': selectedGender,
      'language': widget.isHindi ? 'hi' : 'en',
      'phone': user.phoneNumber ?? '',
      'email': user.email ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomePage(
            isHindi: widget.isHindi,
            userName: name,
            gender: selectedGender,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.isHindi;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          h ? 'प्रोफ़ाइल सेटअप' : 'Profile Setup',
          style: const TextStyle(
            color: Color(0xFF332900),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              h ? 'आपका नाम' : 'Your Name',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                hintText: h ? 'अपना असली नाम लिखें' : 'Enter your real name',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              h ? 'अपना जेंडर चुनें' : 'Select Gender',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _genderCard(
                    'male',
                    Icons.male_rounded,
                    h ? 'पुरुष (Male)' : 'Male',
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _genderCard(
                    'female',
                    Icons.female_rounded,
                    h ? 'महिला (Female)' : 'Female',
                  ),
                ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFC107),
                  foregroundColor: const Color(0xFF332900),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: isSaving ? null : _saveToFirestore,
                child: isSaving
                    ? const CircularProgressIndicator()
                    : Text(
                        h ? 'सेव करें और शुरू करें' : 'Save & Continue',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _genderCard(String value, IconData icon, String label) {
    final isSelected = selectedGender == value;
    return InkWell(
      onTap: () => setState(() => selectedGender = value),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF3C4) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color:
                isSelected ? const Color(0xFFF5A623) : const Color(0xFFEAE2C8),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 46,
              color: isSelected ? const Color(0xFFD98200) : Colors.grey,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isSelected ? const Color(0xFF332900) : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final bool isHindi;
  final String userName;
  final String gender;

  const HomePage({
    super.key,
    required this.isHindi,
    required this.userName,
    required this.gender,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF3C4),
        title: const Text(
          'Toki Lite',
          style: TextStyle(
            color: Color(0xFF332900),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF332900)),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            isHindi ? 'नमस्ते, $userName' : 'Welcome, $userName',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF332900),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isHindi ? 'लाइव वॉयस रूम' : 'Live Voice Rooms',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF332900),
            ),
          ),
          const SizedBox(height: 12),
          _roomCard(
            isHindi ? 'दोस्ती और मस्ती रूम' : 'Friendship & Fun',
            '124',
          ),
          _roomCard(
            isHindi ? 'शायरी और संगीत' : 'Shayari & Music',
            '89',
          ),
        ],
      ),
    );
  }

  Widget _roomCard(String title, String listeners) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFEAE2C8)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: const CircleAvatar(
          radius: 26,
          backgroundColor: Color(0xFFFFF3C4),
          child: Icon(Icons.headset_mic_rounded, color: Color(0xFFD98200)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(isHindi ? '$listeners लोग जुड़े हैं' : '$listeners live'),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFFC107),
            foregroundColor: const Color(0xFF332900),
            elevation: 0,
          ),
          onPressed: () {},
          child: Text(isHindi ? 'जुड़ें' : 'Join'),
        ),
      ),
    );
  }
}


