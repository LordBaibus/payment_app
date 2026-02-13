import 'package:flutter/cupertino.dart';
import 'package:hive/hive.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter/material.dart';
import 'main.dart';


class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      debugShowCheckedModeBanner: false,
      home: AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box("database");

    if (box.get("username") == null) {
      return const Signup();
    }

    return const Login();
  }
}


class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final box = Hive.box("database");
  final LocalAuthentication auth = LocalAuthentication();

  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool hidePassword = true;
  String msg = "";


  Future<void> biometrics() async {
    try {
      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Please authenticate using Biometrics',
        options: const AuthenticationOptions(biometricOnly: true),
      );

      if (didAuthenticate) {
        setState(() {
          _username.text = box.get("username");
          _password.text = box.get("password");
        });
      }
    } catch (e) {
      showCupertinoDialog(
        context: context,
        builder: (context) {
          return CupertinoAlertDialog(
            title: const Text("Biometrics Unsupported"),
            content: Text(e.toString()),
            actions: [
              CupertinoButton(
                child: const Text("Close"),
                onPressed: () => Navigator.pop(context),
              )
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final biometricsEnabled = box.get("biometrics_enabled", defaultValue: false);

    return CupertinoPageScaffold(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Login",
                style: TextStyle(fontWeight: FontWeight.w200, fontSize: 35),
              ),
              const SizedBox(height: 15),

              CupertinoTextField(
                padding: const EdgeInsets.all(9),
                controller: _username,
                prefix: const Icon(CupertinoIcons.person),
                placeholder: "Username",
              ),
              const SizedBox(height: 15),

              CupertinoTextField(
                controller: _password,
                prefix: const Icon(CupertinoIcons.padlock),
                placeholder: "Password",
                obscureText: hidePassword,
                suffix: CupertinoButton(
                  padding: EdgeInsets.zero,
                  child: Icon(
                    hidePassword
                        ? CupertinoIcons.eye
                        : CupertinoIcons.eye_slash,
                  ),
                  onPressed: () => setState(() => hidePassword = !hidePassword),
                ),
              ),
              const SizedBox(height: 25),

              Center(
                child: Column(
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Text('Login'),
                      onPressed: () {
                        if (_username.text.trim() == box.get("username") &&
                            _password.text.trim() == box.get("password")) {
                          Navigator.pushReplacement(
                            context,
                            CupertinoPageRoute(
                              builder: (_) => const MyApp(),
                            ),
                          );
                        } else {
                          setState(() {
                            msg = "Invalid username or password";
                          });
                        }
                      },
                    ),

                    biometricsEnabled
                        ? CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Icon(
                        Icons.fingerprint,
                        size: 30,
                      ),
                      onPressed: biometrics,
                    )
                        : const SizedBox(height: 30),

                    CupertinoButton(
                      child: const Text("Reset Data"),
                      onPressed: () {
                        box.delete("username");
                        box.delete("password");
                        box.delete("biometrics_enabled");
                        box.delete("totalCredit");
                        Navigator.pushReplacement(
                          context,
                          CupertinoPageRoute(
                            builder: (_) => const Signup(),
                          ),
                        );
                      },
                    ),

                    Text(
                      msg,
                      style: const TextStyle(
                          color: CupertinoColors.destructiveRed),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final box = Hive.box("database");

  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  String msg = "";

  void signup() {
    if (_username.text.isEmpty || _password.text.isEmpty) {
      setState(() => msg = "Fields cannot be empty");
      return;
    }
    box.put("username", _username.text.trim());
    box.put("password", _password.text.trim());
    box.put("biometrics_enabled", false);

    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (_) => const Login()),
    );
  }
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Create Account",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w300),
              ),
              const SizedBox(height: 25),
              CupertinoTextField(
                controller: _username,
                prefix: const Icon(CupertinoIcons.person),
                placeholder: "Username",
              ),
              const SizedBox(height: 15),
              CupertinoTextField(
                controller: _password,
                prefix: const Icon(CupertinoIcons.padlock),
                placeholder: "Password",
                obscureText: true,
              ),
              const SizedBox(height: 20),
              CupertinoButton.filled(
                child: const Text("Sign Up"),
                onPressed: signup,
              ),
              Text(
                msg,
                style: const TextStyle(color: CupertinoColors.destructiveRed),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class LoginSecurity extends StatefulWidget {
  const LoginSecurity({super.key});

  @override
  State<LoginSecurity> createState() => _LoginSecurityState();
}

class _LoginSecurityState extends State<LoginSecurity> {
  final box = Hive.box("database");

  @override
  Widget build(BuildContext context) {
    bool biometricsEnabled = box.get("biometrics_enabled", defaultValue: false);

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text("Login and Security"),
      ),
      child: ListView(
        children: [
          CupertinoListSection.insetGrouped(
            children: [
              CupertinoListTile(
                leading: _iconBox(
                  Icons.fingerprint,
                  CupertinoColors.systemOrange,
                ),
                title: const Text("Biometrics"),
                trailing: CupertinoSwitch(
                  value: biometricsEnabled,
                  onChanged: (value) {
                    setState(() {
                      box.put("biometrics_enabled", value);
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _iconBox(IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(6),
      child: Icon(
        icon,
        size: 22,
        color: color,
      ),
    );
  }
}
