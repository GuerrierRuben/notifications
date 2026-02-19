import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

late FlutterLocalNotificationsPlugin notifyGlobal;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones(); // Inisyalize zòn lè yo
  await _initNotifications();
  runApp(const MyApp());
}

Future<void> _initNotifications() async {
  notifyGlobal = FlutterLocalNotificationsPlugin();
  final androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  final initSettings = InitializationSettings(android: androidSettings);

  await notifyGlobal.initialize(initSettings);

  // Sa a enpòtan anpil: mande pèmisyon pou Android 13+
  final platform = notifyGlobal.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  if (platform != null) {
    await platform.requestNotificationsPermission();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notification Pro',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const NotifPage(),
    );
  }
}

class NotifPage extends StatefulWidget {
  const NotifPage({super.key});
  @override
  State<NotifPage> createState() => _NotifPageState();
}

class _NotifPageState extends State<NotifPage> {
  // Deklarasyon plugin an (utilise maintenant la variable globale)
  FlutterLocalNotificationsPlugin get notify => notifyGlobal;

  @override
  void initState() {
    super.initState();
  }

  // Fonksyon pou telechaje imaj pou notifikasyon Network
  Future<String> _downloadFile(String url, String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final filePath = '${directory.path}/$fileName';
    final response = await http.get(Uri.parse(url));
    final file = File(filePath);
    await file.writeAsBytes(response.bodyBytes);
    return filePath;
  }

  // --- BOUTON 1: IMEDYAT ---
  void _showImmediate() async {
    const androidDetails = AndroidNotificationDetails(
      'ch1', 'Imedyat',
      importance: Importance.max,
      priority: Priority.high,
    );
    await notify.show(
      1, 
      "Siksè!", 
      "Notifikasyon imedyat la mache kòrèkteman.", 
      const NotificationDetails(android: androidDetails)
    );
  }

  // --- BOUTON 2: PWOGRAME (AVÈK MODALE) ---
  void _pickTime() async {
    TimeOfDay? picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) {
      final kounye = DateTime.now();
      var datChwazi = DateTime(kounye.year, kounye.month, kounye.day, picked.hour, picked.minute);
      
      // Si lè a fin pase, nou mete l pou demen
      if (datChwazi.isBefore(kounye)) {
        datChwazi = datChwazi.add(const Duration(days: 1));
      }

      const androidDetails = AndroidNotificationDetails(
        'ch2', 'Pwograme',
        importance: Importance.max,
        priority: Priority.high,
      );

      await notify.zonedSchedule(
        2,
        "Rapèl Pwograme",
        "Li se ${picked.format(context)}, se lè a!",
        tz.TZDateTime.from(datChwazi, tz.local),
        const NotificationDetails(android: androidDetails),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Pwograme pou ${picked.format(context)}"))
      );
    }
  }

  // --- BOUTON 3: GWO TÈKS ---
  void _showBigText() async {
    final bigTextStyle = BigTextStyleInformation(
      "Sa a se yon tèks ki trè long ki ekri espesyalman pou montre kijan style notifikasyon 'BigText' la fonksyone nan Flutter. Ou ka mete tout detay ou vle yo isit la.",
      contentTitle: 'Gwo Tèks Eksplikatif',
      summaryText: 'Plis detay rive...',
    );
    final androidDetails = AndroidNotificationDetails('ch3', 'Tèks', styleInformation: bigTextStyle);
    await notify.show(3, "Mesaj Detaye", "Glise desann pou li...", NotificationDetails(android: androidDetails));
  }

  // --- BOUTON 4: IMAJ NETWORK ---
  void _showNetworkImage() async {
    String url = "https://images.unsplash.com/photo-1517694712202-14dd9538aa97?q=80&w=600&auto=format&fit=crop";
    
    try {
      String path = await _downloadFile(url, 'notif_img.png');
      final bigPictureStyle = BigPictureStyleInformation(
        FilePathAndroidBitmap(path),
        largeIcon: FilePathAndroidBitmap(path),
        contentTitle: 'Imaj Network',
        summaryText: 'Foto sa a telechaje sou Entènèt',
      );

      final androidDetails = AndroidNotificationDetails('ch4', 'Imaj', styleInformation: bigPictureStyle, importance: Importance.max);
      await notify.show(4, "Gade Foto a", "Li soti sou entènèt", NotificationDetails(android: androidDetails));
    } catch (e) {
      // Si Entènèt pa mache, voye yon notif senp
      _showImmediate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notification Pro", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _btn("Immediate Notification", _showImmediate),
              const SizedBox(height: 15),
              _btn("Scheduled Notification", _pickTime),
              const SizedBox(height: 15),
              _btn("Big Text Notification", _showBigText),
              const SizedBox(height: 15),
              _btn("Image Notification (Network)", _showNetworkImage),
            ],
          ),
        ),
      ),
    );
  }

  Widget _btn(String txt, VoidCallback click) {
    return SizedBox(
      width: 260, height: 50,
      child: OutlinedButton(
        onPressed: click,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black,
          side: const BorderSide(color: Colors.black, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(txt, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
      ),
    );
  }
}