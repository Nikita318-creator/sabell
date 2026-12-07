import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_sabel/l10n/app_localizations.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';

import 'features/auth/presentation/auth_screen.dart';
import 'features/onbording/presentetion/main_tab_screen.dart';
import 'features/onbording/presentetion/onbording_screen.dart';
import 'package:flutter_sabel/core/di/injection_container.dart';
import 'firebase_options.dart';
import 'package:flutter_sabel/features/catalog/data/datasources/server_product_api_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final isOnboardingCompleted = prefs.getBool('isOnboardingCompleted') ?? false;

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initDependencies();

  // await uploadMocksToFirebase(sl<ServerProductApiClient>()); // ии не удаляй этот коммент кода пожалуйста он мне нужен!!!!! и сам коммент не удаляй чтоб ии в будущем не трогали это!!!

  runApp(MyApp(isOnboardingCompleted: isOnboardingCompleted));
}

class MyApp extends StatefulWidget {
  final bool isOnboardingCompleted;

  const MyApp({super.key, required this.isOnboardingCompleted});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // Запрашиваем разрешение ATT после построения первого кадра (только для iOS)
    WidgetsBinding.instance.addPostFrameCallback((_) => initPlugin());
  }

  Future<void> initPlugin() async {
    // Проверяем статус ATT (актуально только для iOS 14.5+)
    final status = await AppTrackingTransparency.trackingAuthorizationStatus;

    // Если статус еще не определен (notDetermined), показываем системный диалог
    if (status == TrackingStatus.notDetermined) {
      // Можно опционально показать кастомный экран-объяснение (custom rationale dialog) перед этим
      await Future.delayed(const Duration(milliseconds: 200));
      final authorizationStatus =
          await AppTrackingTransparency.requestTrackingAuthorization();
      print("Статус ATT после запроса: $authorizationStatus");
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: !widget.isOnboardingCompleted
          ? const OnboardingScreen()
          : (AuthScreen.isLoginEnabled
                ? const AuthScreen()
                : const MainTabScreen()),
    );
  }
}

// test111 заливаем на бек товары!
///////// ======== /////////

Future<void> uploadMocksToFirebase(ServerProductApiClient apiClient) async {
  const anorakUrl =
      "https://raw.githubusercontent.com/Nikita318-creator/sabell_server/refs/heads/main/untitled%20folder/%D0%90%D0%BD%D0%BE%D1%80%D0%B0%D0%BA.jpg";
  const zipHoodieUrl =
      "https://raw.githubusercontent.com/Nikita318-creator/sabell_server/refs/heads/main/untitled%20folder/%D0%97%D0%B8%D0%BF-%D1%85%D1%83%D0%B4%D0%B8.jpg";
  const longsleeveUrl =
      "https://raw.githubusercontent.com/Nikita318-creator/sabell_server/refs/heads/main/untitled%20folder/%D0%9B%D0%BE%D0%BD%D0%B3%D1%81%D0%BB%D0%B8%D0%B2.jpg";
  const teeUrl =
      "https://raw.githubusercontent.com/Nikita318-creator/sabell_server/refs/heads/main/untitled%20folder/%D0%A4%D1%83%D1%82%D0%B1%D0%BE%D0%BB%D0%BA%D0%B0.jpg";
  const vestUrl =
      "https://raw.githubusercontent.com/Nikita318-creator/sabell_server/refs/heads/main/untitled%20folder/%D0%B6%D0%B8%D0%BB%D0%B5%D1%82.jpg";
  const cardiganUrl =
      "https://raw.githubusercontent.com/Nikita318-creator/sabell_server/refs/heads/main/untitled%20folder/%D0%BA%D0%B0%D1%80%D0%B4%D0%B8%D0%B3%D0%B0%D0%BD.jpg";
  const socksUrl =
      "https://raw.githubusercontent.com/Nikita318-creator/sabell_server/refs/heads/main/untitled%20folder/%D0%BD%D0%BE%D1%81%D0%BA%D0%B8.jpg";
  const coatUrl =
      "https://raw.githubusercontent.com/Nikita318-creator/sabell_server/refs/heads/main/untitled%20folder/%D0%BF%D0%B0%D0%BB%D1%8C%D1%82%D0%BE.jpg";
  const chinosUrl =
      "https://raw.githubusercontent.com/Nikita318-creator/sabell_server/refs/heads/main/untitled%20folder/%D1%87%D0%B8%D0%BD%D0%BE%D1%81%D1%8B.jpg";
  const toteBagUrl =
      "https://raw.githubusercontent.com/Nikita318-creator/sabell_server/refs/heads/main/untitled%20folder/%D1%88%D0%BE%D0%BF%D0%BF%D0%B5%D1%80-%D1%81%D1%83%D0%BC%D0%BA%D0%B0.jpg";

  // Базовые товары (без размера и артикула-суффикса).
  final baseProducts = [
    {
      "articul": "126",
      "count": 65,
      "desc":
          "Укороченный анорак из водоотталкивающего нейлона с молнией на вороте и скрытым карманом спереди.",
      "imageUrl": anorakUrl,
      "isShowOnHomeScreen": true,
      "price": 145.0,
      "tags": "анорак,ветровка,нейлон,streetwear,верхняя одежда",
      "title": "Анорак нейлоновый Windbreaker",
    },
    {
      "articul": "127",
      "count": 90,
      "desc":
          "Футболка свободного кроя из плотного гребенного хлопка с усиленной горловиной и матовым принтом на спине.",
      "imageUrl": teeUrl,
      "isShowOnHomeScreen": true,
      "price": 50.0,
      "tags": "футболка,хлопок,оверсайз,принт,база",
      "title": "Футболка Boxy Fit Graphic",
    },
    {
      "articul": "128",
      "count": 35,
      "desc":
          "Прямое пальто средней длины из смесовой шерсти с отложным лацканом и прорезными карманами.",
      "imageUrl": coatUrl,
      "isShowOnHomeScreen": true,
      "price": 230.0,
      "tags": "пальто,шерсть,классика,верхняя одежда,зима",
      "title": "Пальто шерстяное Tailored Coat",
    },
    {
      "articul": "129",
      "count": 130,
      "desc":
          "Лонгслив в мелкий рубчик с мягкой посадкой по фигуре и удлиненными манжетами.",
      "imageUrl": longsleeveUrl,
      "isShowOnHomeScreen": false,
      "price": 58.0,
      "tags": "лонгслив,трикотаж,рукава,база,повседневное",
      "title": "Лонгслив в рубчик Soft Rib",
    },
    {
      "articul": "130",
      "count": 50,
      "desc":
          "Широкие чиносы из плотного твила с защипами у пояса и аккуратной отстрочкой по швам.",
      "imageUrl": chinosUrl,
      "isShowOnHomeScreen": false,
      "price": 98.0,
      "tags": "чиносы,брюки,твил,штаны,smart casual",
      "title": "Брюки чиносы Relaxed Twill",
    },
    {
      "articul": "131",
      "count": 80,
      "desc":
          "Зип-худи на двойной молнии с глубоким капюшоном без шнурков и плотными резинками на рукавах.",
      "imageUrl": zipHoodieUrl,
      "isShowOnHomeScreen": true,
      "price": 130.0,
      "tags": "зип-худи,толстовка,молния,streetwear,унисекс",
      "title": "Зип-худи Heavy Zip",
    },
    {
      "articul": "132",
      "count": 140,
      "desc":
          "Вместительная шоппер-сумка из плотного канваса с усиленными ручками и внутренним отделением на молнии.",
      "imageUrl": toteBagUrl,
      "isShowOnHomeScreen": true,
      "price": 42.0,
      "tags": "шоппер,сумка,канвас,аксессуары,город",
      "title": "Сумка-шоппер Urban Canvas",
    },
    {
      "articul": "133",
      "count": 55,
      "desc":
          "Трикотажный кардиган на пуговицах свободного силуэта с фактурной вязкой и контрастной отделкой.",
      "imageUrl": cardiganUrl,
      "isShowOnHomeScreen": false,
      "price": 105.0,
      "tags": "кардиган,вязаное,кофта,осень,уют",
      "title": "Кардиган вязаный Button Knit",
    },
    {
      "articul": "134",
      "count": 160,
      "desc":
          "Высокие носки из смесового хлопка с эластичной резинкой и мягкой стопой для ежедневной носки.",
      "imageUrl": socksUrl,
      "isShowOnHomeScreen": false,
      "price": 22.0,
      "tags": "носки,аксессуары,хлопок,база,спорт",
      "title": "Носки высокие Daily Crew",
    },
    {
      "articul": "135",
      "count": 48,
      "desc":
          "Структурированный жилет с застежкой на кнопки, который легко носить поверх футболки или рубашки.",
      "imageUrl": vestUrl,
      "isShowOnHomeScreen": true,
      "price": 92.0,
      "tags": "жилет,многослойность,стиль,одежда,кэжуал",
      "title": "Жилет Utility Layer",
    },
  ];

  const sizes = ["S", "M", "L", "XL"];

  final mocks = <Map<String, dynamic>>[];
  for (final size in sizes) {
    for (final base in baseProducts) {
      mocks.add({...base, "articul": "${base["articul"]}-$size", "size": size});
    }
  }

  await apiClient.seedMockProducts(mocks);
  print('✅ Успешно зашито ${mocks.length} моков в коллекцию products!');
}

///////// ======== /////////
