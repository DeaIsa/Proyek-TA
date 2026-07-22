import 'dart:io';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xl;
import 'package:permission_handler/permission_handler.dart';

class MockupVoicePage extends StatefulWidget {
  const MockupVoicePage({super.key});
  @override
  State<MockupVoicePage> createState() => _MockupVoicePageState();
}

class _MockupVoicePageState extends State<MockupVoicePage> {
  SpeechToText stt = SpeechToText();
  String result = "";
  bool listening = false;

    // PARSE ANGKA: bisa baca digit (3000), 12000, maupun "tiga ribu"
    int parseNumber(String text) {
    text = text.toLowerCase();

    // 1. Cek apakah ada digit → langsung ambil angka (3000)
    final digitRegex = RegExp(r'\d+');
    final match = digitRegex.firstMatch(text);
    if (match != null) {
      return int.tryParse(match.group(0)!) ?? 0;
    }

    // 2. Konversi kata → angka
    final map = {
      "nol": 0,
      "satu": 1,
      "dua": 2,
      "tiga": 3,
      "empat": 4,
      "lima": 5,
      "enam": 6,
      "tujuh": 7,
      "delapan": 8,
      "sembilan": 9,
      "sepuluh": 10,
      "sebelas": 11,
      "belas": 10,
      "puluh": 10,
      "ratus": 100,
      "ribu": 1000,
      "juta": 1000000
    };

    int total = 0;
    int current = 0;

    for (var word in text.split(" ")) {
      if (map.containsKey(word)) {
        int val = map[word]!;
        if (val == 10 || val == 100 || val == 1000 || val == 1000000) {
          current = (current == 0 ? 1 : current) * val;
          total += current;
          current = 0;
        } else {
          current += val;
        }
      }
    }

    return total + current;
  }

    // PARSE TANGGAL SIMPLE
    String parseDate(String text) {
    text = text.toLowerCase();

    if (text.contains("hari ini")) {
      return DateFormat("dd-MM-yyyy").format(DateTime.now());
    }

    if (text.contains("kemarin")) {
      return DateFormat("dd-MM-yyyy")
          .format(DateTime.now().subtract(Duration(days: 1)));
    }

    if (text.contains("besok")) {
      return DateFormat("dd-MM-yyyy")
          .format(DateTime.now().add(Duration(days: 1)));
    }

    return DateFormat("dd-MM-yyyy").format(DateTime.now());
  }

    // PARSE KATEGORI + TYPE
    Map<String, dynamic> parse(String text) {
    final lower = text.toLowerCase();

    String kategori = "Lainnya";

    if (lower.contains("makan") ||
        lower.contains("ayam") ||
        lower.contains("geprek")) {
      kategori = "Makan";
    }
    if (lower.contains("beli") || lower.contains("belanja")) {
      kategori = "Belanja";
    }
    if (lower.contains("gaji") ||
        lower.contains("pendapatan") ||
        lower.contains("masuk")) {
      kategori = "Pendapatan";
    }

    int nominal = parseNumber(text);
    String tanggal = parseDate(text);
    String type = kategori == "Pendapatan" ? "income" : "expense";

    return {
      "kategori": kategori,
      "nominal": nominal,
      "tanggal": tanggal,
      "type": type,
    };
  }

    // SPEECH TO TEXT
    Future<void> startSTT() async {
    bool ok = await stt.initialize();
    if (!ok) return;

    stt.listen(
      localeId: "id_ID",
      onResult: (val) {
        setState(() => result = val.recognizedWords);
      },
    );

    setState(() => listening = true);
  }

  void stopSTT() {
    stt.stop();
    setState(() => listening = false);
  }

    // EXPORT EXCEL
    Future<void> exportExcel(Map data) async {
    await Permission.storage.request();

    final workbook = xl.Workbook();
    final sheet = workbook.worksheets[0];

    // Header
    sheet.getRangeByName('A1').setText('Kategori');
    sheet.getRangeByName('B1').setText('Nominal');
    sheet.getRangeByName('C1').setText('Tanggal');
    sheet.getRangeByName('D1').setText('Type');

    // Data
    sheet.getRangeByName('A2').setText(data["kategori"]);
    sheet.getRangeByName('B2').setNumber((data["nominal"] * 1.0));
    sheet.getRangeByName('C2').setText(data["tanggal"]);
    sheet.getRangeByName('D2').setText(data["type"]);

    final bytes = workbook.saveAsStream();
    workbook.dispose();

    Directory dir = Directory('/storage/emulated/0/Download');
    File file = File("${dir.path}/voice_transaksi.xlsx");

    await file.writeAsBytes(bytes);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Excel berhasil disimpan ke folder Download")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final parsed = parse(result);

    return Scaffold(
      appBar: AppBar(title: Text("Voice → Parsing → Excel")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text(result, style: TextStyle(fontSize: 18)),
            SizedBox(height: 20),

            Text("Hasil Parsing:", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(parsed.toString()),

            Spacer(),

            ElevatedButton.icon(
              icon: Icon(listening ? Icons.mic : Icons.mic_none),
              label: Text(listening ? "Stop" : "Mulai Bicara"),
              onPressed: listening ? stopSTT : startSTT,
            ),

            SizedBox(height: 20),

            ElevatedButton(
              child: Text("Export Excel"),
              onPressed: () => exportExcel(parsed),
            )
          ],
        ),
      ),
    );
  }
}