import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

// ─────────────────────────────────────────
// CONSTANTS
// ─────────────────────────────────────────
const Color kBackground = Color(0xFFFDE8C8);
const Color kOrange = Color(0xFFF5A623);
const Color kBlueText = Color(0xFF3D6EBF);
const Color kHint = Color(0xFFBFA980);

InputDecoration kInputDecoration(String hint,
    {Widget? prefixIcon, Widget? suffixIcon, String? errorText}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: kHint, fontSize: 16),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    errorText: errorText,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: errorText != null
          ? const BorderSide(color: Colors.redAccent, width: 1.5)
          : BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kOrange, width: 1.5)),
    errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5)),
    focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5)),
  );
}

bool isValidEmail(String email) =>
    RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$').hasMatch(email);

// ─────────────────────────────────────────
// QUESTION BANK
// ─────────────────────────────────────────
const List<Map<String, String>> kAllQuestions = [
  // Social Communication
  {'q': 'Do you like playing with other kids? 🧒', 'cat': 'Social'},
  {'q': 'Do you look at people when they talk to you? 👀', 'cat': 'Social'},
  {'q': 'Do you smile back when someone smiles at you? 😊', 'cat': 'Social'},
  {'q': 'Do you call your friends to play? 📞', 'cat': 'Social'},
  {'q': 'Do you understand when someone is sad? 😢', 'cat': 'Social'},
  {'q': 'Do you share your toys with others? 🧸', 'cat': 'Social'},
  {'q': 'Do you like talking to new kids? 🗣️', 'cat': 'Social'},
  {'q': 'Do you enjoy group games? 🎮', 'cat': 'Social'},
  {'q': 'Do you answer when someone calls your name? 📣', 'cat': 'Social'},
  {'q': 'Do you ask others to join you? 🤝', 'cat': 'Social'},
  {'q': 'Do you like hugging people? 🤗', 'cat': 'Social'},
  {'q': 'Do you understand jokes? 😄', 'cat': 'Social'},
  {'q': 'Do you look at faces when talking? 👤', 'cat': 'Social'},
  {'q': 'Do you tell others how you feel? 💬', 'cat': 'Social'},
  {'q': 'Do you notice when someone is angry? 😠', 'cat': 'Social'},
  {'q': 'Do you like making friends? 👫', 'cat': 'Social'},
  {'q': 'Do you play pretend with others? 🎭', 'cat': 'Social'},
  {'q': 'Do you follow conversations easily? 💭', 'cat': 'Social'},
  {'q': 'Do you like being with people? 👨‍👩‍👧', 'cat': 'Social'},
  {'q': 'Do you wave back when someone waves at you? 👋', 'cat': 'Social'},
  {'q': 'Do you like drawing or coloring with friends? 🎨', 'cat': 'Social'},
  {'q': 'Do you feel happy when you help someone? 💛', 'cat': 'Social'},
  // Language
  {'q': 'Do you speak in full sentences? 🗨️', 'cat': 'Language'},
  {'q': 'Do you understand what others say? 👂', 'cat': 'Language'},
  {'q': 'Do you repeat words again and again? 🔁', 'cat': 'Language'},
  {'q': 'Do you ask questions? ❓', 'cat': 'Language'},
  {'q': 'Do you tell stories? 📖', 'cat': 'Language'},
  {'q': 'Do you use your hands when talking? 🙌', 'cat': 'Language'},
  {'q': 'Do you understand simple instructions? 📋', 'cat': 'Language'},
  {'q': 'Do you like talking a lot? 💬', 'cat': 'Language'},
  {'q': 'Do you mix up words? 🔀', 'cat': 'Language'},
  {'q': 'Do you answer questions clearly? ✅', 'cat': 'Language'},
  {'q': 'Do you use gestures to explain things? 🤲', 'cat': 'Language'},
  {'q': 'Do you talk about your day? 📅', 'cat': 'Language'},
  {'q': 'Do you say what you need? 🙋', 'cat': 'Language'},
  {'q': 'Do you repeat what others say? 🔄', 'cat': 'Language'},
  {'q': 'Do you understand new words easily? 📚', 'cat': 'Language'},
  {'q': 'Do you ask for help with words? 🆘', 'cat': 'Language'},
  {'q': 'Do you talk with friends easily? 🤙', 'cat': 'Language'},
  {'q': 'Do you describe things well? 🖊️', 'cat': 'Language'},
  {'q': 'Do you understand long sentences? 📝', 'cat': 'Language'},
  {'q': 'Do you enjoy singing songs? 🎵', 'cat': 'Language'},
  {'q': 'Do you like reading books? 📕', 'cat': 'Language'},
  // Repetitive Behaviors
  {
    'q': 'Do you like doing the same thing again and again? 🔁',
    'cat': 'Repetitive'
  },
  {'q': 'Do you flap your hands? 🙌', 'cat': 'Repetitive'},
  {'q': 'Do you rock your body? 🪨', 'cat': 'Repetitive'},
  {'q': 'Do you like lining up toys? 🧩', 'cat': 'Repetitive'},
  {'q': 'Do you get upset if things change? 😤', 'cat': 'Repetitive'},
  {'q': 'Do you watch the same video many times? 📺', 'cat': 'Repetitive'},
  {'q': 'Do you repeat the same game? 🎲', 'cat': 'Repetitive'},
  {'q': 'Do you spin objects? 🌀', 'cat': 'Repetitive'},
  {'q': 'Do you focus on one toy for a long time? 🧸', 'cat': 'Repetitive'},
  {'q': 'Do you like strict routines? ⏰', 'cat': 'Repetitive'},
  {'q': 'Do you get angry if plans change? 😡', 'cat': 'Repetitive'},
  {'q': 'Do you repeat words many times? 🔂', 'cat': 'Repetitive'},
  {'q': 'Do you like organizing things? 🗂️', 'cat': 'Repetitive'},
  {'q': 'Do you play the same way every time? 🎮', 'cat': 'Repetitive'},
  {'q': 'Do you follow the same path daily? 🛤️', 'cat': 'Repetitive'},
  {'q': 'Do you like only one topic a lot? 🔍', 'cat': 'Repetitive'},
  {'q': 'Do you do the same movement often? 🔃', 'cat': 'Repetitive'},
  {'q': 'Do you get stuck on one idea? 💡', 'cat': 'Repetitive'},
  {'q': 'Do you repeat actions again and again? ↩️', 'cat': 'Repetitive'},
  {'q': 'Do you feel upset with small changes? 😟', 'cat': 'Repetitive'},
  {
    'q': 'Do you like puzzles and solving the same ones? 🧩',
    'cat': 'Repetitive'
  },
  // Emotional Regulation
  {'q': 'Do you feel scared in new places? 😨', 'cat': 'Emotional'},
  {'q': 'Do you get upset easily? 😢', 'cat': 'Emotional'},
  {'q': 'Do you cry when things change? 😭', 'cat': 'Emotional'},
  {'q': 'Do you feel nervous around people? 😰', 'cat': 'Emotional'},
  {'q': 'Do you get angry quickly? 😡', 'cat': 'Emotional'},
  {'q': 'Do you calm down fast? 😌', 'cat': 'Emotional'},
  {'q': 'Do you feel worried often? 😟', 'cat': 'Emotional'},
  {'q': 'Do you have strong reactions? ⚡', 'cat': 'Emotional'},
  {'q': 'Do you feel stressed in loud places? 🔊', 'cat': 'Emotional'},
  {'q': 'Do you get frustrated easily? 😤', 'cat': 'Emotional'},
  {'q': 'Do you need help to calm down? 🤝', 'cat': 'Emotional'},
  {'q': 'Do you feel shy with strangers? 🙈', 'cat': 'Emotional'},
  {'q': 'Do you feel safe at school? 🏫', 'cat': 'Emotional'},
  {'q': 'Do you get overwhelmed easily? 🌊', 'cat': 'Emotional'},
  {'q': 'Do you feel afraid of small things? 😱', 'cat': 'Emotional'},
  {'q': 'Do you recover quickly after being upset? 💪', 'cat': 'Emotional'},
  {'q': 'Do you feel anxious when waiting? ⏳', 'cat': 'Emotional'},
  {'q': 'Do you get upset without knowing why? 🤔', 'cat': 'Emotional'},
  {'q': 'Do you feel relaxed most of the time? 😎', 'cat': 'Emotional'},
  {'q': 'Do you feel uncomfortable in crowds? 👥', 'cat': 'Emotional'},
  {'q': 'Do you feel happy at school? 😃', 'cat': 'Emotional'},
  // Sensory & Adaptive
  {'q': 'Do loud sounds bother you? 🔔', 'cat': 'Sensory'},
  {'q': 'Do you like bright lights? 💡', 'cat': 'Sensory'},
  {'q': 'Do you avoid certain clothes? 👕', 'cat': 'Sensory'},
  {'q': 'Do you like touching things? ✋', 'cat': 'Sensory'},
  {'q': 'Do you enjoy spinning? 🌀', 'cat': 'Sensory'},
  {'q': 'Do you eat different foods? 🍎', 'cat': 'Sensory'},
  {'q': 'Do you dress yourself? 👗', 'cat': 'Sensory'},
  {'q': 'Do you wash your hands alone? 🙌', 'cat': 'Sensory'},
  {'q': 'Do you brush your teeth alone? 🦷', 'cat': 'Sensory'},
  {'q': 'Do you like certain textures? 🤲', 'cat': 'Sensory'},
  {'q': 'Do you feel bothered by smells? 👃', 'cat': 'Sensory'},
  {'q': 'Do you like soft or rough things? 🐑', 'cat': 'Sensory'},
  {'q': 'Do you eat by yourself? 🍽️', 'cat': 'Sensory'},
  {'q': 'Do you follow daily routines? ☀️', 'cat': 'Sensory'},
  {'q': 'Do you sleep well? 😴', 'cat': 'Sensory'},
  {'q': 'Do you use the toilet alone? 🚽', 'cat': 'Sensory'},
  {'q': 'Do you like noisy places? 🎉', 'cat': 'Sensory'},
  {'q': 'Do you cover your ears often? 👂', 'cat': 'Sensory'},
  {'q': 'Do you like moving a lot? 🏃', 'cat': 'Sensory'},
  {'q': 'Do you feel okay in busy places? 🏙️', 'cat': 'Sensory'},
  {'q': 'Do you like dancing? 💃', 'cat': 'Sensory'},
  {'q': 'Do you like watching cartoons? 📺', 'cat': 'Sensory'},
  {'q': 'Do you enjoy running and jumping? 🏃', 'cat': 'Sensory'},
  {'q': 'Do you like animals? 🐶', 'cat': 'Social'},
  {'q': 'Do you ask questions about how things work? ⚙️', 'cat': 'Language'},
  {'q': 'Do you like giving gifts to friends? 🎁', 'cat': 'Social'},
];

const List<String> kAnswerLabels = ['Never', 'Sometimes', 'Often', 'Always'];
const List<String> kAnswerEmojis = ['😶', '🙂', '😊', '🌟'];
const List<Color> kAnswerColors = [
  Color(0xFFFF6B6B),
  Color(0xFFFFD93D),
  Color(0xFF6BCB77),
  Color(0xFF4D96FF),
];

// ─────────────────────────────────────────
// LOCAL DATABASE
// ─────────────────────────────────────────
class LocalDB {
  static const _usersKey = 'users';
  static const _loggedInKey = 'loggedInEmail';
  static const _answersKey = 'child_answers';

  static Future<bool> registerUser({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    final List users = raw != null ? jsonDecode(raw) : [];
    if (users.any((u) => u['email'] == email)) return false;
    users.add(
        {'name': name, 'email': email, 'password': password, 'role': role});
    await prefs.setString(_usersKey, jsonEncode(users));
    return true;
  }

  static Future<Map<String, dynamic>?> loginUser({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null) return null;
    final List users = jsonDecode(raw);
    try {
      final user = users
          .firstWhere((u) => u['email'] == email && u['password'] == password);
      await prefs.setString(_loggedInKey, email);
      return Map<String, dynamic>.from(user);
    } catch (_) {
      return null;
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loggedInKey);
  }

  static Future<Map<String, dynamic>?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_loggedInKey);
    if (email == null) return null;
    final raw = prefs.getString(_usersKey);
    if (raw == null) return null;
    final List users = jsonDecode(raw);
    try {
      final user = users.firstWhere((u) => u['email'] == email);
      return Map<String, dynamic>.from(user);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveChildAnswers({
    required String childName,
    required List<Map<String, dynamic>> answers,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_answersKey);
    final Map<String, dynamic> all = raw != null ? jsonDecode(raw) : {};
    final existing = (all[childName] as List?) ?? [];
    existing.add({
      'date': DateTime.now().toIso8601String(),
      'answers': answers,
    });
    all[childName] = existing;
    await prefs.setString(_answersKey, jsonEncode(all));
  }
}

// ─────────────────────────────────────────
// APP
// ─────────────────────────────────────────
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ammel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(),
      home: const SplashScreen(),
    );
  }
}

// ─────────────────────────────────────────
// SPLASH
// ─────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    await Future.delayed(const Duration(milliseconds: 600));
    final user = await LocalDB.getLoggedInUser();
    if (!mounted) return;
    if (user != null && user['role'] == 'Parent') {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const ParentHomeScreen()));
    } else {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: kBackground,
        body: Center(child: CircularProgressIndicator(color: kOrange)),
      );
}

// ─────────────────────────────────────────
// LOGIN
// ─────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _passVisible = false;
  String? _emailError;
  String? _loginError;
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _loginError = null;
      _emailError = isValidEmail(_emailCtrl.text.trim())
          ? null
          : 'Enter a valid email (e.g. name@example.com)';
    });
    if (_emailError != null) return;
    setState(() => _loading = true);
    final user = await LocalDB.loginUser(
        email: _emailCtrl.text.trim(), password: _passCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (user == null) {
      setState(() => _loginError = 'Incorrect email or password');
      return;
    }
    if (user['role'] == 'Parent') {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const ParentHomeScreen()));
    } else {
      setState(() =>
          _loginError = 'Doctor accounts are pending approval. Please wait.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints:
                BoxConstraints(minHeight: MediaQuery.of(context).size.height),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 200),
                  const Center(
                    child: Text('Ammel',
                        style: TextStyle(
                            fontSize: 52,
                            fontWeight: FontWeight.w900,
                            color: Colors.black)),
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (_) {
                      if (_emailError != null)
                        setState(() => _emailError =
                            isValidEmail(_emailCtrl.text.trim())
                                ? null
                                : _emailError);
                    },
                    decoration: kInputDecoration('Email Address',
                        prefixIcon:
                            const Icon(Icons.mail_outline, color: kHint),
                        errorText: _emailError),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passCtrl,
                    obscureText: !_passVisible,
                    onChanged: (_) => setState(() => _loginError = null),
                    decoration: kInputDecoration('Password',
                        suffixIcon: IconButton(
                          icon: Icon(
                              _passVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: kHint),
                          onPressed: () =>
                              setState(() => _passVisible = !_passVisible),
                        )),
                  ),
                  if (_loginError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(_loginError!,
                          style: const TextStyle(
                              color: Colors.redAccent, fontSize: 13)),
                    ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text('Forget password?',
                          style: TextStyle(color: kBlueText, fontSize: 14)),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _loading ? null : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kOrange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Text('Log In',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w500)),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Don't have an account? ",
                          style:
                              TextStyle(color: Colors.black87, fontSize: 14)),
                      GestureDetector(
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SignUpScreen())),
                        child: const Text('Sign Up',
                            style: TextStyle(
                                color: kBlueText,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// SIGN UP
// ─────────────────────────────────────────
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _passVisible = false;
  String? _emailError;
  String? _regError;
  String? _role;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() {
      _regError = null;
      _emailError = isValidEmail(_emailCtrl.text.trim())
          ? null
          : 'Enter a valid email (e.g. name@example.com)';
    });
    if (_role == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select Parent or Doctor')));
      return;
    }
    if (_emailError != null) return;
    if (_nameCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all fields')));
      return;
    }
    setState(() => _loading = true);
    final ok = await LocalDB.registerUser(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        role: _role!);
    if (!mounted) return;
    setState(() => _loading = false);
    if (!ok) {
      setState(() => _regError = 'An account with this email already exists');
      return;
    }
    if (_role == 'Doctor') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const DoctorUploadScreen()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account created! Please log in.')));
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
    }
  }

  Widget _roleBtn(String role) {
    final sel = _role == role;
    return GestureDetector(
      onTap: () => setState(() => _role = role),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 120,
        height: 80,
        decoration: BoxDecoration(
          color: sel ? kOrange : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Text(role,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: sel ? Colors.white : kHint)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                IconButton(
                    icon: const Icon(Icons.chevron_left, size: 32),
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.pop(context)),
                const SizedBox(height: 12),
                const Center(
                    child: Text('Ammel',
                        style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: Colors.black))),
                const SizedBox(height: 16),
                const Text(
                  'Join our community of parents and healthcare professionals dedicated to nurturing the next generation',
                  style: TextStyle(
                      fontSize: 15, color: Colors.black87, height: 1.5),
                ),
                const SizedBox(height: 32),
                TextField(
                    controller: _nameCtrl,
                    decoration: kInputDecoration('Full Name')),
                const SizedBox(height: 16),
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) {
                    if (_emailError != null)
                      setState(() => _emailError =
                          isValidEmail(_emailCtrl.text.trim())
                              ? null
                              : _emailError);
                  },
                  decoration:
                      kInputDecoration('Email Address', errorText: _emailError),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passCtrl,
                  obscureText: !_passVisible,
                  decoration: kInputDecoration('Password',
                      suffixIcon: IconButton(
                        icon: Icon(
                            _passVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: kHint),
                        onPressed: () =>
                            setState(() => _passVisible = !_passVisible),
                      )),
                ),
                if (_regError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(_regError!,
                        style: const TextStyle(
                            color: Colors.redAccent, fontSize: 13)),
                  ),
                const SizedBox(height: 24),
                const Text("i'm a :",
                    style: TextStyle(fontSize: 16, color: Colors.black87)),
                const SizedBox(height: 12),
                Row(children: [
                  _roleBtn('Parent'),
                  const SizedBox(width: 16),
                  _roleBtn('Doctor'),
                ]),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _create,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kOrange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Text('Create Account',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w500)),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// DOCTOR UPLOAD
// ─────────────────────────────────────────
class DoctorUploadScreen extends StatelessWidget {
  const DoctorUploadScreen({super.key});

  Widget _uploadTile(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          const Icon(Icons.upload_file, size: 32, color: kOrange),
          const SizedBox(width: 16),
          Expanded(
              child: Text(label,
                  style: const TextStyle(color: kHint, fontSize: 15))),
          const Icon(Icons.arrow_forward_ios, color: kHint, size: 20),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Center(
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: kOrange, width: 4)),
                  child: const Center(
                      child: Icon(Icons.medical_services,
                          size: 80, color: kOrange)),
                ),
              ),
              const SizedBox(height: 36),
              const Text('Please Doctor Enter :',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.black)),
              const SizedBox(height: 28),
              const Text('Upload your image:',
                  style: TextStyle(fontSize: 16, color: Colors.black87)),
              const SizedBox(height: 10),
              _uploadTile('Tap to upload photo'),
              const SizedBox(height: 24),
              const Text('Upload your medical certificate :',
                  style: TextStyle(fontSize: 16, color: Colors.black87)),
              const SizedBox(height: 10),
              _uploadTile('Tap to upload certificate'),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const ThankYouScreen()),
                      (r) => false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: const Text('Enter',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// THANK YOU
// ─────────────────────────────────────────
class ThankYouScreen extends StatelessWidget {
  const ThankYouScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const Text('Thank you for following the instructions',
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      height: 1.3)),
              const SizedBox(height: 48),
              const Text(
                  'We will send an email to confirm the creation of an account for a qualified doctor',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      height: 1.4)),
              const Spacer(),
              Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (r) => false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 18),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: const Text('Return To Login Page',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                ),
              ),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// MODEL
// ─────────────────────────────────────────
class Child {
  final String name;
  final DateTime dateOfBirth;
  final String gender;
  Child({required this.name, required this.dateOfBirth, required this.gender});
}

// ─────────────────────────────────────────
// PARENT HOME
// ─────────────────────────────────────────
class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({super.key});
  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  final List<Child> _children = [];
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String? _pinCode;
  bool _drawerOpen = false;

  final List<String> _allDoctors = [
    'Dr. Ahmed Benali',
    'Dr. Sara Meziane',
    'Dr. Karim Hadj',
    'Dr. Leila Bensaid',
    'Dr. Youssef Amrani',
  ];

  List<String> get _filtered => _searchQuery.isEmpty
      ? []
      : _allDoctors
          .where((d) => d.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();

  void _openAddChild() async {
    final child = await Navigator.push<Child>(
        context, MaterialPageRoute(builder: (_) => const AddChildScreen()));
    if (child != null) setState(() => _children.add(child));
  }

  void _openChildMode(Child child) => Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => ChildModeScreen(child: child, pinCode: _pinCode)));

  void _toggleDrawer() => setState(() => _drawerOpen = !_drawerOpen);

  Future<void> _logout() async {
    await LocalDB.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                          onTap: _toggleDrawer,
                          child: const Icon(Icons.settings,
                              color: kOrange, size: 30)),
                      const Icon(Icons.account_circle,
                          color: kOrange, size: 34),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search doctors...',
                      hintStyle: const TextStyle(color: kHint),
                      prefixIcon: const Icon(Icons.search, color: kHint),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none),
                    ),
                  ),
                ),
                if (_filtered.isNotEmpty)
                  Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      children: _filtered
                          .map((d) => ListTile(
                                leading: const Icon(Icons.medical_services,
                                    color: kOrange),
                                title: Text(d),
                                onTap: () {
                                  _searchCtrl.clear();
                                  setState(() => _searchQuery = '');
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              ChatScreen(doctorName: d)));
                                },
                              ))
                          .toList(),
                    ),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ChatScreen(
                                      doctorName: 'Dr. Ahmed Benali'))),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20)),
                            child: Row(
                              children: [
                                const Icon(Icons.chat_bubble_outline, size: 28),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Chat with doctor',
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600)),
                                    Row(
                                      children: [
                                        const Text(
                                            'Doctor name send new messages',
                                            style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.black54)),
                                        const SizedBox(width: 6),
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                              color: Colors.blue,
                                              shape: BoxShape.circle),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ..._children.map((child) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: GestureDetector(
                                onTap: () => _openChildMode(child),
                                child: Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Row(
                                    children: [
                                      Icon(
                                        child.gender == 'Male'
                                            ? Icons.boy
                                            : Icons.girl,
                                        color: child.gender == 'Male'
                                            ? Colors.blue
                                            : Colors.pink,
                                        size: 30,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(child.name,
                                          style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                                ),
                              ),
                            )),
                        GestureDetector(
                          onTap: _openAddChild,
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20)),
                            child: Column(
                              children: [
                                const Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text('x',
                                        style: TextStyle(
                                            fontSize: 18,
                                            color: Colors.black54)),
                                  ],
                                ),
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: const BoxDecoration(
                                      color: Color(0xFFDDDDDD),
                                      shape: BoxShape.circle),
                                  child: const Icon(Icons.add, size: 28),
                                ),
                                const SizedBox(height: 8),
                                const Text('Add child',
                                    style: TextStyle(fontSize: 16)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                      color: const Color(0xFFF5C99A),
                      borderRadius: BorderRadius.circular(30)),
                  child: const Center(
                      child: Icon(Icons.person, color: kOrange, size: 28)),
                ),
              ],
            ),
            if (_drawerOpen) ...[
              GestureDetector(
                  onTap: _toggleDrawer,
                  child: Container(color: Colors.black26)),
              _SettingsDrawer(
                onClose: _toggleDrawer,
                currentPin: _pinCode,
                onPinChanged: (p) => setState(() => _pinCode = p),
                onLogout: _logout,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// SETTINGS DRAWER
// ─────────────────────────────────────────
class _SettingsDrawer extends StatelessWidget {
  final VoidCallback onClose;
  final String? currentPin;
  final Function(String) onPinChanged;
  final VoidCallback onLogout;

  const _SettingsDrawer(
      {required this.onClose,
      required this.currentPin,
      required this.onPinChanged,
      required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      bottom: 0,
      width: MediaQuery.of(context).size.width * 0.65,
      child: Material(
        color: const Color(0xFFFAD9B0),
        borderRadius: const BorderRadius.only(
            topRight: Radius.circular(24), bottomRight: Radius.circular(24)),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  GestureDetector(
                      onTap: onClose,
                      child: const Icon(Icons.chevron_left, size: 28)),
                  const SizedBox(width: 8),
                  const Text('Settings',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  const Icon(Icons.settings, color: kOrange, size: 24),
                ]),
                const SizedBox(height: 24),
                _DItem(title: 'Privacy', onTap: () {}),
                _DItem(
                  title: 'Language',
                  onTap: () {
                    onClose();
                    showDialog(
                        context: context, builder: (_) => const _LangDialog());
                  },
                ),
                _DItem(
                  title: currentPin == null ? 'Set Pin code' : 'Change Pin',
                  onTap: () {
                    onClose();
                    showDialog(
                        context: context,
                        builder: (_) => _PinSetDialog(
                            currentPin: currentPin,
                            onPinChanged: onPinChanged));
                  },
                ),
                _DItem(title: 'Child mode', onTap: () {}),
                _DItem(title: 'Add child', onTap: onClose),
                const Spacer(),
                GestureDetector(
                  onTap: onLogout,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                        color: const Color(0xFFF5C99A),
                        borderRadius: BorderRadius.circular(30)),
                    child: const Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout, color: kOrange, size: 22),
                          SizedBox(width: 8),
                          Text('Disconnect',
                              style: TextStyle(
                                  color: kOrange,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DItem extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  const _DItem({required this.title, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w500)),
              const Icon(Icons.chevron_right, size: 22),
            ],
          ),
        ),
      );
}

class _LangDialog extends StatefulWidget {
  const _LangDialog();
  @override
  State<_LangDialog> createState() => _LangDialogState();
}

class _LangDialogState extends State<_LangDialog> {
  String _sel = 'English';
  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['English', 'Arabic', 'French']
              .map((l) => RadioListTile(
                    title: Text(l),
                    value: l,
                    groupValue: _sel,
                    activeColor: kOrange,
                    onChanged: (v) => setState(() => _sel = v!),
                  ))
              .toList(),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.black54))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
                backgroundColor: kOrange, foregroundColor: Colors.white),
            child: const Text('Save'),
          ),
        ],
      );
}

class _PinSetDialog extends StatefulWidget {
  final String? currentPin;
  final Function(String) onPinChanged;
  const _PinSetDialog({required this.currentPin, required this.onPinChanged});
  @override
  State<_PinSetDialog> createState() => _PinSetDialogState();
}

class _PinSetDialogState extends State<_PinSetDialog> {
  final _ctrl = TextEditingController();
  String? _err;
  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.currentPin == null ? 'Set Pin Code' : 'Change Pin'),
        content: TextField(
          controller: _ctrl,
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
          decoration: InputDecoration(
              hintText: '4-digit pin',
              errorText: _err,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.black54))),
          ElevatedButton(
            onPressed: () {
              if (_ctrl.text.length == 4) {
                widget.onPinChanged(_ctrl.text);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pin code saved!')));
              } else {
                setState(() => _err = 'Pin must be 4 digits');
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: kOrange, foregroundColor: Colors.white),
            child: const Text('Save'),
          ),
        ],
      );
}

// ─────────────────────────────────────────
// ADD CHILD
// ─────────────────────────────────────────
class AddChildScreen extends StatefulWidget {
  const AddChildScreen({super.key});
  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  String? _gender;
  DateTime? _date;

  Future<void> _pickDate() async {
    final p = await showDatePicker(
      context: context,
      initialDate: DateTime(2018),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
          data: ThemeData()
              .copyWith(colorScheme: const ColorScheme.light(primary: kOrange)),
          child: child!),
    );
    if (p != null)
      setState(() {
        _date = p;
        _dobCtrl.text = '${p.day}/${p.month}/${p.year}';
      });
  }

  void _add() {
    if (_nameCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter the child name')));
      return;
    }
    if (_date == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select date of birth')));
      return;
    }
    if (_gender == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please select gender')));
      return;
    }
    Navigator.pop(context,
        Child(name: _nameCtrl.text, dateOfBirth: _date!, gender: _gender!));
  }

  Widget _gBtn(String g) {
    final sel = _gender == g;
    return GestureDetector(
      onTap: () => setState(() => _gender = g),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 120,
        height: 70,
        decoration: BoxDecoration(
            color: sel ? kOrange : Colors.white,
            borderRadius: BorderRadius.circular(14)),
        child: Center(
          child: Text(g,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: sel ? Colors.white : kHint)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              IconButton(
                  icon: const Icon(Icons.chevron_left, size: 32),
                  padding: EdgeInsets.zero,
                  onPressed: () => Navigator.pop(context)),
              const SizedBox(height: 24),
              const Text('Adding a child',
                  style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Colors.black)),
              const SizedBox(height: 32),
              TextField(
                  controller: _nameCtrl,
                  decoration: kInputDecoration('Full Name')),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _pickDate,
                child: AbsorbPointer(
                  child: TextField(
                    controller: _dobCtrl,
                    decoration: kInputDecoration('Date of birth',
                        suffixIcon: const Icon(Icons.calendar_today,
                            color: kHint, size: 20)),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text('The gender',
                  style: TextStyle(fontSize: 16, color: Colors.black87)),
              const SizedBox(height: 12),
              Row(children: [
                _gBtn('Male'),
                const SizedBox(width: 16),
                _gBtn('Female'),
              ]),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _add,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: const Text('Add',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// CHILD MODE SCREEN
// ─────────────────────────────────────────
class ChildModeScreen extends StatelessWidget {
  final Child child;
  final String? pinCode;
  const ChildModeScreen(
      {super.key, required this.child, required this.pinCode});

  bool get _isBoy => child.gender == 'Male';
  Color get _bg => _isBoy ? const Color(0xFF6EA8E0) : const Color(0xFFE87DC6);
  Color get _bgLight =>
      _isBoy ? const Color(0xFF5B96D1) : const Color(0xFFD96DB5);
  Color get _cardColor =>
      _isBoy ? const Color(0xFF7B9FD4) : const Color(0xFFD97FDB);

  Future<bool> _tryExit(BuildContext context) async {
    if (pinCode == null) return true;
    return await showDialog<bool>(
          context: context,
          builder: (_) => _PinEntryDialog(pinCode: pinCode!),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => _tryExit(context),
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Background
            Container(color: _bg),
            CustomPaint(
              painter: _WavyPainter(color: _bgLight),
            ),
            // Content
            SafeArea(
              child: Column(
                children: [
                  // Top bar
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () async {
                            final ok = await _tryExit(context);
                            if (ok && context.mounted) Navigator.pop(context);
                          },
                          child: const Icon(Icons.settings,
                              color: Colors.white, size: 28),
                        ),
                        const Spacer(),
                        Text(child.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  const Spacer(),

                  // ── Answer my questions BUTTON ──
                  GestureDetector(
                    onTap: () {
                      // Push questionnaire as a full new screen
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => QuestionnaireScreen(child: child),
                      ));
                    },
                    child: Container(
                      width: 220,
                      height: 280,
                      decoration: BoxDecoration(
                        color: _cardColor,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Fun robot face using icons/widgets
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Center(
                              child: Text('🤖', style: TextStyle(fontSize: 52)),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text('Answer my',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600)),
                          const Text('questions',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text('Tap me! 👆',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 13)),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(),
                  const Spacer(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// QUESTIONNAIRE SCREEN
// ─────────────────────────────────────────
class QuestionnaireScreen extends StatefulWidget {
  final Child child;
  const QuestionnaireScreen({super.key, required this.child});
  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen>
    with SingleTickerProviderStateMixin {
  List<Map<String, String>> _questions = [];
  int _current = 0;
  final List<Map<String, dynamic>> _answers = [];
  int? _selected;
  bool _done = false;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  bool get _isBoy => widget.child.gender == 'Male';
  Color get _primary =>
      _isBoy ? const Color(0xFF5B96D1) : const Color(0xFFD96DB5);
  Color get _secondary =>
      _isBoy ? const Color(0xFF7B9FD4) : const Color(0xFFE099D4);

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut);

    // Pick 10 random questions immediately
    final all = List<Map<String, String>>.from(kAllQuestions);
    all.shuffle(Random());
    _questions = all.take(10).toList();

    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void _selectAnswer(int i) => setState(() => _selected = i);

  void _next() {
    if (_selected == null) return;
    _answers.add({
      'question': _questions[_current]['q']!,
      'category': _questions[_current]['cat']!,
      'answer': _selected,
      'label': kAnswerLabels[_selected!],
    });
    if (_current < 9) {
      _animCtrl.reset();
      setState(() {
        _current++;
        _selected = null;
      });
      _animCtrl.forward();
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    await LocalDB.saveChildAnswers(
        childName: widget.child.name, answers: _answers);
    if (mounted) setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_primary, _secondary],
          ),
        ),
        child: SafeArea(
          child: _done ? _buildDone() : _buildQuestion(),
        ),
      ),
    );
  }

  Widget _buildDone() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 24),
            const Text('Great job!',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Your answers have been saved!\nThe doctor will review them soon. 👨‍⚕️',
                textAlign: TextAlign.center,
                style:
                    TextStyle(color: Colors.white, fontSize: 16, height: 1.6),
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Go back',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: _primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion() {
    final q = _questions[_current];
    return FadeTransition(
      opacity: _fadeAnim,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Header row
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child:
                        const Icon(Icons.close, color: Colors.white, size: 22),
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('${_current + 1} / 10',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: (_current + 1) / 10,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                minHeight: 10,
              ),
            ),
            const SizedBox(height: 20),

            // Robot + category
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🤖', style: TextStyle(fontSize: 40)),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(q['cat']!,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Question card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(q['q']!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: _primary,
                      height: 1.4)),
            ),
            const SizedBox(height: 24),

            // Answer scale label
            const Text('How often does this happen?',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 12),

            // Answer choices
            ...List.generate(4, (i) {
              final sel = _selected == i;
              return GestureDetector(
                onTap: () => _selectAnswer(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding:
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  decoration: BoxDecoration(
                    color: sel ? Colors.white : Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: sel ? kAnswerColors[i] : Colors.transparent,
                        width: 3),
                  ),
                  child: Row(
                    children: [
                      // Color dot
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: kAnswerColors[i],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(kAnswerEmojis[i],
                          style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(kAnswerLabels[i],
                                style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: sel ? _primary : Colors.white)),
                            Text('($i)',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: sel
                                        ? _primary.withOpacity(0.6)
                                        : Colors.white60)),
                          ],
                        ),
                      ),
                      if (sel)
                        Icon(Icons.check_circle,
                            color: kAnswerColors[i], size: 26),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 8),

            // Next / Finish button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selected != null ? _next : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _primary,
                  disabledBackgroundColor: Colors.white24,
                  disabledForegroundColor: Colors.white54,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  elevation: 0,
                ),
                child: Text(
                  _selected == null
                      ? 'Pick an answer first 👆'
                      : (_current < 9 ? 'Next question ➜' : 'Finish! 🎉'),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// WAVY PAINTER
// ─────────────────────────────────────────
class _WavyPainter extends CustomPainter {
  final Color color;
  _WavyPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final w = size.width;
    final h = size.height;

    final p1 = Path()
      ..moveTo(0, h * 0.25)
      ..cubicTo(w * 0.3, h * 0.15, w * 0.6, h * 0.35, w, h * 0.22)
      ..lineTo(w, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(p1, p);

    final p2 = Path()
      ..moveTo(0, h * 0.55)
      ..cubicTo(w * 0.25, h * 0.48, w * 0.7, h * 0.62, w, h * 0.5)
      ..cubicTo(w * 0.7, h * 0.62, w * 0.3, h * 0.72, 0, h * 0.65)
      ..close();
    canvas.drawPath(p2, p);

    final p3 = Path()
      ..moveTo(0, h * 0.85)
      ..cubicTo(w * 0.4, h * 0.78, w * 0.7, h * 0.9, w, h * 0.82)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(p3, p);
  }

  @override
  bool shouldRepaint(_WavyPainter o) => o.color != color;
}

// ─────────────────────────────────────────
// PIN ENTRY DIALOG
// ─────────────────────────────────────────
class _PinEntryDialog extends StatefulWidget {
  final String pinCode;
  const _PinEntryDialog({required this.pinCode});
  @override
  State<_PinEntryDialog> createState() => _PinEntryDialogState();
}

class _PinEntryDialogState extends State<_PinEntryDialog> {
  final _ctrl = TextEditingController();
  String? _err;
  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Enter Pin Code'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter your pin to return to parent mode',
                style: TextStyle(color: Colors.black54, fontSize: 13)),
            const SizedBox(height: 16),
            TextField(
              controller: _ctrl,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              autofocus: true,
              decoration: InputDecoration(
                  hintText: '••••',
                  errorText: _err,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10))),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.black54))),
          ElevatedButton(
            onPressed: () {
              if (_ctrl.text == widget.pinCode) {
                Navigator.pop(context, true);
              } else {
                setState(() => _err = 'Wrong pin. Try again');
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: kOrange, foregroundColor: Colors.white),
            child: const Text('Unlock'),
          ),
        ],
      );
}

// ─────────────────────────────────────────
// CHAT SCREEN
// ─────────────────────────────────────────
class ChatScreen extends StatefulWidget {
  final String doctorName;
  const ChatScreen({super.key, required this.doctorName});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<Map<String, dynamic>> _messages = [
    {'text': 'Hello! How can I help you today?', 'isMe': false},
  ];

  void _send() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add({'text': text, 'isMe': true});
      _msgCtrl.clear();
    });
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() => _messages.add({
              'text':
                  'Thank you for your message. I will get back to you soon.',
              'isMe': false,
            }));
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent + 100,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
    _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const CircleAvatar(
                backgroundColor: kOrange,
                radius: 18,
                child: Icon(Icons.medical_services,
                    color: Colors.white, size: 18)),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.doctorName,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black)),
                const Text('Online',
                    style: TextStyle(fontSize: 12, color: Colors.green)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final msg = _messages[i];
                final isMe = msg['isMe'] as bool;
                return Align(
                  alignment:
                      isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.7),
                    decoration: BoxDecoration(
                      color: isMe ? kOrange : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(isMe ? 18 : 4),
                        bottomRight: Radius.circular(isMe ? 4 : 18),
                      ),
                    ),
                    child: Text(msg['text'],
                        style: TextStyle(
                            color: isMe ? Colors.white : Colors.black87,
                            fontSize: 15)),
                  ),
                );
              },
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: const TextStyle(color: kHint),
                      filled: true,
                      fillColor: kBackground,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none),
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _send,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                        color: kOrange, shape: BoxShape.circle),
                    child:
                        const Icon(Icons.send, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
