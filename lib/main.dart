import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'auth.dart';
import 'rfid.dart';
import 'inbox.dart';
import 'home.dart';
import 'help.dart';
import 'account.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox("database");

  runApp(const AuthWrapper());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      debugShowCheckedModeBanner: false,
      theme: const CupertinoThemeData(
        brightness: Brightness.light,
      ),
      home: CupertinoTabScaffold(
        tabBar: CupertinoTabBar(
          height: 65,
          backgroundColor: const Color(0xFF0A1F44),
          activeColor: CupertinoColors.white,
          inactiveColor: CupertinoColors.systemGrey3,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.creditcard_fill),
              label: 'RFID',
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.captions_bubble_fill),
              label: 'Inbox',
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.car_detailed),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.phone_circle_fill),
              label: 'Help',
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.person_alt_circle_fill),
              label: 'Account',
            ),
          ],
        ),

        tabBuilder: (context, index) {
          switch (index) {
            case 0:
              return const RFIDPage();
            case 1:
              return const InboxPage();
            case 2:
              return const HomePage();
            case 3:
              return const HelpPage();
            case 4:
              return const AccountPage();
            default:
              return const HomePage();
          }
        },
      ),
    );
  }
}
