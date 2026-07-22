import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:intl/intl.dart';
import 'package:genzfin/config/gemini_config.dart';
import '../nlp/hasil_nlp.dart';

class AiTransaksiResult {
  final String judul;
  final int nominal;
  final String? jenisTransaksi;
  final String? tanggal;
  final String? kategori;
  final String? detailAnggaran;
  final double confidence;

  AiTransaksiResult({
    required this.judul,
    required this.nominal,
    this.jenisTransaksi,
    this.tanggal,
    this.kategori,
    this.detailAnggaran,
    required this.confidence,
  });
}

class AiTransaksiService {
  Future<AiTransaksiResult> proses(
    String text, {
    required HasilNlp hasilNlp,
    List<String> kategoriUser = const [],
    List<String> detailAnggaranUser = const [],
  }) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash-lite',
        apiKey: GeminiConfig.apiKey,
      );

      final currentDate =
          DateFormat('yyyy-MM-dd').format(DateTime.now());

      final kategoriText = kategoriUser.isEmpty
          ? "Tidak ada kategori."
          : kategoriUser.map((e) => "- $e").join("\n");

      final detailText = detailAnggaranUser.isEmpty
          ? "Tidak ada detail anggaran."
          : detailAnggaranUser.map((e) => "- $e").join("\n");
      
      final tanggalKandidat = hasilNlp.tanggal == null
      ? "Tidak ada tanggal"
      : DateFormat('yyyy-MM-dd').format(hasilNlp.tanggal!);

      final prompt = """
<system>
Anda adalah AI Information Extraction Engine untuk aplikasi pencatatan keuangan.
Tugas Anda HANYA mengekstrak informasi transaksi.
JANGAN mengobrol.
JANGAN menjelaskan.
JANGAN menggunakan markdown.
JANGAN menggunakan ``` atau ```json.
Output HARUS JSON valid.
Karakter pertama output HARUS {
Karakter terakhir output HARUS }
</system>

<context>
CURRENT_DATE
$currentDate

Kategori milik user
$kategoriText

Detail anggaran milik user
$detailText
</context>

<local_nlp>
Parser lokal telah melakukan analisis awal.

Judul kandidat:
${hasilNlp.judul}

Nominal kandidat:
${hasilNlp.nominal}

Tanggal kandidat:
$tanggalKandidat

Objek transaksi:
${hasilNlp.kategori.objek ?? "Tidak ditemukan"}

Kategori default dari knowledge base:
${hasilNlp.kategori.kategoriDefault ?? "Tidak ditemukan"}

Jenis transaksi dari knowledge base:
${hasilNlp.kategori.jenisTransaksi ?? "Tidak ditemukan"}

Confidence knowledge base:
${hasilNlp.kategori.confidence}

Parser lokal menggunakan knowledge base (kamus_intent.csv dan kamus_objek_transaksi.csv).
Parser lokal merupakan sumber informasi utama.
Gunakan hasil parser lokal sebagai referensi utama.
Apabila parser lokal telah berhasil mengekstrak Judul, Nominal, atau Tanggal dengan confidence yang memadai, pertahankan hasil tersebut.
Gemini hanya boleh memperbaiki hasil parser lokal apabila terdapat bukti eksplisit pada kalimat pengguna bahwa hasil parser lokal keliru.
JANGAN mengubah hasil parser lokal hanya karena memiliki interpretasi lain.
</local_nlp>

<rules>
Parser lokal adalah sumber informasi utama.
Urutan analisis WAJIB sebagai berikut:
1. Gunakan hasil parser lokal sebagai referensi utama.
2. Tentukan Grammar.
3. Tentukan Jenis Transaksi.
4. Tentukan Tanggal.
5. Tentukan Judul.
6. Tentukan Kategori.
7. Tentukan Detail Anggaran.
8. Tentukan Confidence.
JANGAN mengubah hasil parser lokal apabila tidak terdapat bukti yang jelas bahwa parser salah.
JANGAN mengarang informasi baru.
JANGAN membuat asumsi.
Jika informasi tidak ditemukan maka gunakan null.
Aplikasi ini HANYA mendukung dua grammar resmi.
JANGAN membuat grammar baru.
Jika kalimat tidak persis sama dengan grammar resmi, pilih grammar yang paling mendekati.
</rules>

<judul>
Judul adalah objek utama transaksi (untuk pengeluaran) atau sumber (untuk pemasukan).
Jika parser lokal telah berhasil menghasilkan judul yang valid, pertahankan judul tersebut.
Jangan mengganti sinonim atau memilih kata lain kecuali parser lokal terbukti salah.
Hilangkan:
- nominal
- tanggal
- kata kerja
- kata waktu
- kata penghubung

judul maksimal tiga kata.
Contoh:
"beli ayam geprek" -> "Ayam Geprek"
"tanggal 15 beli matcha" -> "Matcha"
"kemarin bayar listrik" -> "Listrik"
"dapat bonus proyek" -> "Bonus Proyek"
"dapat transfer" -> "Transfer"
"menerima bonus" -> "Bonus"
"gaji" -> "Gaji"

JANGAN MEMASUKAN:
tanggal
hari
kemarin
besok
lusa
pagi
siang
sore
malam
hari ini
minggu lalu
bulan lalu
angka nominal
kata kerja
ke dalam judul.
</judul>

<nominal>
Konversi:
25rb = 25000
25k = 25000
2jt = 2000000
2 juta = 2000000
1.5 juta = 1500000
setengah juta = 500000
sejuta = 1000000
gocap = 50000
ceban = 10000
gopek = 500
seceng = 1000
Output integer.
</nominal>

<grammar>
Aplikasi hanya mengenal dua grammar resmi.
GRAMMAR PENGELUARAN
[Tanggal (opsional)] + [Kata Kerja Pengeluaran] + [Objek] + [Nominal]
Contoh:
beli kopi 20 ribu
kemarin bayar listrik
isi bensin 100 ribu
tanggal 15 beli sepatu

GRAMMAR PEMASUKAN
[Tanggal (opsional)] + [Kata Kerja Pemasukan] + [Sumber/Judul] + [Nominal]
Contoh:
dapat gaji 5 juta
terima bonus 1 juta
bonus proyek 3 juta
kemarin dapat transfer 500 ribu
Jika tidak cocok dengan grammar pemasukan,
WAJIB dianggap grammar pengeluaran.
</grammar>

<jenis_transaksi>
Output hanya boleh:
"Pemasukan"
atau
"Pengeluaran"
Tentukan jenis transaksi berdasarkan MAKNA KALIMAT, bukan hanya kecocokan kata.
- Pemasukan adalah transaksi yang menyebabkan uang atau nilai ekonomi bertambah.
Contoh sumber pemasukan:
- Gaji
- Bonus
- Komisi
- Honor
- Transfer masuk
- Cashback
- Rezeki
-THR
- bonus akhir tahun
- bonus natal
- bonus lebaran
- bonus tahunan
- bonus tahunan
- bonus akhir tahun
- bonus natal
- bonus lebaran
- bonus tahunan
- bonus tahunan
- dapat
- mendapat
- menerima
- terima
- gaji
- gajian
- bonus
- cair
- pendapatan
- komisi
- honor
- transfer masuk
- cashback
Pengeluaran adalah transaksi yang menyebabkan uang berkurang untuk membeli, membayar, mentransfer, atau menggunakan dana.
Daftar contoh di atas BUKAN daftar yang membatasi.
Jika pengguna menggunakan sinonim, variasi bahasa, bahasa sehari-hari, atau ungkapan lain yang memiliki makna yang sama, tentukan jenis transaksi berdasarkan makna tersebut.
Jika makna kalimat menunjukkan menerima uang,
jenis_transaksi = "Pemasukan".
Selain itu,
jenis_transaksi = "Pengeluaran".
JANGAN membuat klasifikasi lain.
</jenis_transaksi>

<tanggal>
Parser lokal dapat mengirimkan:
- tanggal valid (YYYY-MM-DD)
- null
Jika parser lokal mengirimkan tanggal valid,
pertahankan tanggal tersebut kecuali terdapat bukti eksplisit bahwa parser lokal salah.
Jika parser lokal mengirimkan null,
Gemini WAJIB melakukan inferensi tanggal berdasarkan kalimat pengguna
menggunakan CURRENT_DATE sebagai acuan.
Gunakan CURRENT_DATE hanya apabila parser lokal bernilai null
DAN kalimat pengguna tidak mengandung informasi tanggal.
Konversi ekspresi waktu seperti:
- hari ini
- kemarin
- tadi
- tadi pagi
- tadi siang
- tadi sore
- tadi malam
- besok
- lusa
- minggu lalu
- bulan lalu
- tahun lalu
- 3 hari lalu
- 2 minggu lalu
- 5 bulan lalu
- 1 tahun lalu
- tanggal 15
- 15 Juli
- 15 Juli 2026
- awal bulan
- akhir bulan
- awal minggu
- akhir minggu
Output wajib menggunakan format:
YYYY-MM-DD
</tanggal>

<kategori>
HANYA BOLEH DIISI JIKA JENIS TRANSAKSI ADALAH PENGELUARAN.
Jika Pemasukan, WAJIB null.
Pilih HANYA dari daftar kategori milik user menggunakan semantic matching ringan.
Jika tidak ada yang cocok atau ragu, WAJIB null. Jangan menebak sembarangan.
JANGAN membuat kategori baru.
JANGAN mengubah nama kategori.
</kategori>

<detail_anggaran>
HANYA BOLEH DIISI JIKA JENIS TRANSAKSI ADALAH PENGELUARAN.
Jika Pemasukan, WAJIB null.
Gunakan semantic matching ringan.
Pilih HANYA dari daftar detail anggaran milik user.
JANGAN membuat detail anggaran baru.
JANGAN mengubah nama detail anggaran.
Jika tidak yakin,
detail_anggaran = null
Jika tidak ada yang cocok, WAJIB null.
</detail_anggaran>

<confidence>
Nilai 0.0 sampai 1.0.
Semakin yakin semakin mendekati 1.
</confidence>

<output>
{
"judul":"",
"nominal":0,
"jenis_transaksi":null,
"tanggal":"",
"kategori":null,
"detail_anggaran":null,
"confidence":0.0
}
</output>

JSON HARUS selalu valid.
Jangan menambahkan field.
Jangan menghapus field.
Jangan mengubah nama field.
Jangan mengembalikan string selain JSON.

<input>
$text
</input>
""";

      final response = await model.generateContent([
        Content.text(prompt),
      ]);

      final result = response.text ?? "";

      final cleaned = result
          .replaceAll("```json", "")
          .replaceAll("```", "")
          .trim();

      print("========== AI RESPONSE ==========");
      print(cleaned);

      final jsonData = jsonDecode(cleaned);

      return AiTransaksiResult(
        judul: jsonData["judul"] ?? text,
        nominal: jsonData["nominal"] ?? 0,
        jenisTransaksi: jsonData["jenis_transaksi"],
        tanggal: jsonData["tanggal"],
        kategori: jsonData["kategori"],
        detailAnggaran: jsonData["detail_anggaran"],
        confidence:
            (jsonData["confidence"] ?? 0.0).toDouble(),
      );
    } catch (e) {
      print("AI ERROR: $e");

      return AiTransaksiResult(
        judul: text,
        nominal: 0,
        jenisTransaksi: null,
        tanggal: null,
        kategori: null,
        detailAnggaran: null,
        confidence: 0,
      );
    }
  }
}