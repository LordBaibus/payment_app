import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class LoginSecurityPage extends StatefulWidget {
  const LoginSecurityPage({super.key});

  @override
  State<LoginSecurityPage> createState() => _LoginSecurityPageState();
}

class _LoginSecurityPageState extends State<LoginSecurityPage> {
  Box? box;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _initHive();
  }

  /// Async Hive setup to prevent "box not found"
  Future<void> _initHive() async {
    if (!Hive.isBoxOpen("database")) {
      await Hive.openBox("database");
    }
    box = Hive.box("database");

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  /// Icon helper
  Widget _iconBox(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Icon(icon, size: 18, color: CupertinoColors.white),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const CupertinoPageScaffold(
        child: Center(child: CupertinoActivityIndicator()),
      );
    }

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text("Login & Security"),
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
                  value: box!.get("biometrics", defaultValue: false),
                  onChanged: (value) {
                    box!.put("biometrics", value);
                    setState(() {});
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
