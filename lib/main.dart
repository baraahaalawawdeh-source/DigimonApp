import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'api/digimon_api.dart';
import 'controller/digimon_controller.dart';
import 'screens/digimon_home_screen.dart';

void main() {
  runApp(const DigimonApp());
}

class DigimonApp extends StatelessWidget {
  const DigimonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => DigimonController(api: DigimonApi()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Digimon Simple Task',
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: Colors.black,
          useMaterial3: true,
          fontFamily: 'BubblegumSans',
        ),
        home: const DigimonHomeScreen(),
      ),
    );
  }
}
