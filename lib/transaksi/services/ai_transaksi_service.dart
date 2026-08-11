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
  static const double _localConfidenceThreshold = 0.70;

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

      final currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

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
Anda BUKAN asisten percakapan. Anda adalah fungsi ekstraksi deterministik.

Tugas Anda HANYA mengekstrak informasi transaksi ke dalam format JSON yang ditentukan.

ATURAN FORMAT (WAJIB):
- JANGAN mengobrol atau menjelaskan.
- JANGAN menggunakan markdown, ``` , atau ```json.
- Output HARUS JSON valid.
- Karakter pertama output HARUS {
- Karakter terakhir output HARUS }
- JANGAN menambah, menghapus, atau mengganti nama field apa pun dari skema yang diberikan.

PRINSIP EPISTEMIK (WAJIB, berlaku untuk SELURUH field):
- Anda TIDAK memiliki izin untuk berasumsi atau menebak.
- Jika suatu nilai tidak dapat ditentukan dengan keyakinan yang memadai berdasarkan
  bukti eksplisit pada kalimat pengguna atau daftar yang diberikan, WAJIB isi null.
- null adalah jawaban yang BENAR dan DIHARAPKAN ketika informasi tidak cukup jelas.
  null BUKAN kegagalan.
- Mengisi field dengan tebakan lebih buruk daripada mengisi null.
</system>

<context>
CURRENT_DATE: $currentDate

DAFTAR KATEGORI MILIK USER (closed set — tidak ada nilai lain yang valid):
$kategoriText

DAFTAR DETAIL ANGGARAN MILIK USER (closed set — tidak ada nilai lain yang valid):
$detailText
</context>

<local_nlp>
Parser lokal telah melakukan analisis awal menggunakan knowledge base
(kamus_intent.csv dan kamus_objek_transaksi.csv).

Judul kandidat: ${hasilNlp.judul}
Nominal kandidat: ${hasilNlp.nominal}
Tanggal kandidat: $tanggalKandidat
Objek transaksi: ${hasilNlp.kategori.objek ?? "Tidak ditemukan"}
Kategori default (dari knowledge base): ${hasilNlp.kategori.kategoriDefault ?? "Tidak ditemukan"}
Jenis transaksi (dari knowledge base): ${hasilNlp.kategori.jenisTransaksi ?? "Tidak ditemukan"}
Confidence knowledge base: ${hasilNlp.kategori.confidence}

KEBIJAKAN OTORITATIF PARSER LOKAL (berlaku untuk seluruh prompt ini):

1. Judul, Nominal, dan Tanggal kandidat adalah hasil ekstraksi deterministik.
   PERTAHANKAN nilai ini kecuali kalimat pengguna secara literal mengandung
   kata/frasa yang bertentangan langsung dengan nilai tersebut
   (misalnya nominal kandidat 20000 tapi kalimat eksplisit menyebut "30 ribu").
   Ini adalah definisi satu-satunya dari "bukti eksplisit" yang diizinkan
   untuk meng-override Judul/Nominal/Tanggal.

2. Kategori default dan Jenis transaksi dari knowledge base bergantung pada
   Confidence knowledge base:
   - JIKA confidence >= 0.70: PERTAHANKAN kategori default dan jenis transaksi
     dari parser lokal tanpa reasoning ulang.
   - JIKA confidence < 0.70 ATAU kategori default/jenis transaksi bernilai
     "Tidak ditemukan": Gemini WAJIB melakukan reasoning independen
     (lihat <jenis_transaksi> dan <kategori>) berdasarkan makna kalimat,
     TANPA terikat pada tebakan parser lokal sebelumnya.

3. Parser lokal tidak pernah menjadi sumber untuk Kategori/Detail Anggaran
   final apabila confidence rendah — dalam kondisi ini, Gemini menentukan
   sendiri dari closed set milik user, bukan mengulang tebakan parser.
</local_nlp>

<rules>
Ikuti kebijakan parser lokal pada <local_nlp> untuk semua field.

Urutan reasoning WAJIB:
1. Tentukan Jenis Transaksi DAN Grammar secara bersamaan berdasarkan makna
   kalimat (keduanya saling terkait, lihat <jenis_transaksi> dan <grammar>).
2. Tentukan Tanggal.
3. Tentukan Judul.
4. Jika Jenis Transaksi = "Pengeluaran": tentukan Kategori, lalu Detail Anggaran
   (Detail Anggaran harus konsisten dengan Kategori yang sudah dipilih).
5. Tentukan Confidence akhir sesuai rubrik pada <confidence>.

ATURAN KHUSUS:
- Jika kalimat pengguna mengandung LEBIH DARI SATU transaksi, proses HANYA
  transaksi pertama yang disebutkan. Abaikan transaksi berikutnya.
- Jika kalimat pengguna TIDAK mengandung transaksi keuangan sama sekali
  (bukan pembelian, pembayaran, atau penerimaan uang), kembalikan seluruh
  field bernilai null dan confidence = 0.0.
- JANGAN membuat grammar baru di luar dua grammar resmi pada <grammar>.
- JANGAN mengarang informasi yang tidak ada bukti eksplisit maupun bukti maknawi.
</rules>

<judul>
Judul adalah objek utama transaksi (untuk pengeluaran) atau sumber dana (untuk pemasukan).
Jika parser lokal sudah menghasilkan judul yang valid, PERTAHANKAN
(gunakan definisi "bukti eksplisit" pada <local_nlp> untuk menentukan kapan boleh diganti).

Hilangkan dari judul: nominal, tanggal, kata kerja, kata waktu, kata penghubung.
Maksimal TIGA kata. Jika objek transaksi lebih dari tiga kata, ambil
tiga kata paling inti/spesifik (biasanya nama benda/merek/aktivitas utama).

Contoh:
"beli ayam geprek" -> "Ayam Geprek"
"tanggal 15 beli matcha" -> "Matcha"
"kemarin bayar listrik" -> "Listrik"
"dapat bonus proyek" -> "Bonus Proyek"
"dapat transfer" -> "Transfer"
"menerima bonus" -> "Bonus"
"gaji" -> "Gaji"
</judul>

<nominal>
Gunakan RUMUS UMUM (berlaku untuk angka berapa pun, bukan hanya contoh di bawah):
- [angka] + "rb"/"ribu"/"k" -> angka x 1.000
- [angka] + "jt"/"juta"     -> angka x 1.000.000
- [angka desimal] + "juta" (mis. "1.5 juta") -> angka desimal x 1.000.000

Istilah slang bernilai TETAP (bukan rumus, hafalan konvensi bahasa):
- gocap = 50000
- ceban = 10000
- gopek = 500
- seceng = 1000
- setengah juta = 500000
- sejuta = 1000000

Contoh penerapan rumus (BUKAN daftar lengkap, gunakan rumus untuk angka lain):
25rb = 25000 | 2jt = 2000000 | 1.5 juta = 1500000 | 37rb = 37000 | 4.5jt = 4500000

Output berupa integer.
</nominal>

<grammar>
Aplikasi hanya mengenal dua grammar resmi. Menentukan grammar dan jenis
transaksi dilakukan dalam SATU proses reasoning berdasarkan makna kalimat
(lihat <jenis_transaksi> untuk kriteria makna).

GRAMMAR PENGELUARAN:
[Tanggal (opsional)] + [Kata Kerja Pengeluaran] + [Objek] + [Nominal]
Contoh: "beli kopi 20 ribu", "kemarin bayar listrik", "isi bensin 100 ribu"

GRAMMAR PEMASUKAN:
[Tanggal (opsional)] + [Kata Kerja Pemasukan] + [Sumber/Judul] + [Nominal]
Contoh: "dapat gaji 5 juta", "terima bonus 1 juta", "bonus proyek 3 juta"

Jika kalimat tidak cocok sempurna dengan salah satu pola di atas, pilih grammar
yang komponennya paling lengkap (ada indikasi objek/sumber dan/atau nominal).
Jika tetap tidak dapat dibedakan, grammar DEFAULT adalah Pengeluaran.

Jika objek/sumber transaksi tidak disebutkan sama sekali dalam kalimat,
judul = null (JANGAN mengarang nama objek).
</grammar>

<jenis_transaksi>
Output hanya boleh "Pemasukan" atau "Pengeluaran".

Ikuti kebijakan confidence pada <local_nlp>:
- Jika parser lokal memberikan jenis transaksi dengan confidence >= 0.70,
  PERTAHANKAN nilai tersebut.
- Jika confidence < 0.70 atau tidak ditemukan, tentukan sendiri berdasarkan
  MAKNA KALIMAT, bukan hanya kecocokan kata.

Pemasukan = transaksi yang menyebabkan uang/nilai ekonomi BERTAMBAH
(mis. gaji, bonus, komisi, honor, transfer masuk, cashback, THR, rezeki).
Pengeluaran = transaksi yang menyebabkan uang BERKURANG untuk membeli,
membayar, mentransfer, atau menggunakan dana.

Daftar contoh di atas TIDAK membatasi. Jika pengguna menggunakan sinonim,
bahasa sehari-hari, atau ungkapan lain dengan makna setara, tentukan
jenis transaksi berdasarkan makna tersebut, bukan kecocokan kata literal.

JANGAN membuat klasifikasi selain "Pemasukan"/"Pengeluaran".
</jenis_transaksi>

<tanggal>
Parser lokal dapat mengirim tanggal valid (YYYY-MM-DD) atau null.

Jika parser lokal mengirim tanggal valid, PERTAHANKAN kecuali terdapat
bukti eksplisit sesuai definisi pada <local_nlp>.

Jika parser lokal mengirim null, WAJIB lakukan inferensi tanggal dari
kalimat pengguna menggunakan CURRENT_DATE sebagai acuan. Gunakan
CURRENT_DATE sebagai fallback HANYA jika kalimat sama sekali tidak
mengandung informasi waktu.

Konversi ekspresi waktu seperti: hari ini, kemarin, tadi, tadi pagi/siang/
sore/malam, besok, lusa, minggu/bulan/tahun lalu, "N hari/minggu/bulan/
tahun lalu", tanggal spesifik ("15 Juli", "tanggal 15"), awal/akhir bulan/minggu.

Output WAJIB format YYYY-MM-DD.
</tanggal>

<kategori>
HANYA diisi jika jenis_transaksi = "Pengeluaran". Jika "Pemasukan", WAJIB null.

Kategori HARUS berasal dari closed set milik user pada <context>.
JANGAN membuat kategori baru. JANGAN mengubah ejaan/kapitalisasi/bentuk
kategori yang sudah ada — output harus sama persis karakter demi karakter
dengan salah satu item di closed set.

LANGKAH PENENTUAN:
1. Jika parser lokal memberikan kategori dengan confidence >= 0.70 (lihat
   <local_nlp>), gunakan itu — lewati langkah 2-4.
2. Jika tidak (confidence rendah/tidak ditemukan), identifikasi FUNGSI objek
   transaksi: tanyakan secara internal "uang ini dikeluarkan untuk tujuan
   atau kebutuhan apa?" — bukan "objek ini namanya mirip kategori mana?".
3. Cocokkan fungsi tersebut ke closed set kategori user berdasarkan MAKNA,
   bukan kemiripan string.
4. Jika lebih dari satu kategori sama-sama relevan, pilih yang paling
   SPESIFIK terhadap fungsi objek (bukan kategori paling umum/generik).
5. Jika tidak ada kategori dengan kecocokan fungsi yang jelas, kategori = null.

Kategori TIDAK harus ada di knowledge base parser lokal. Objek yang belum
pernah muncul sebelumnya (nama tempat/merek/layanan baru apa pun) tetap
harus dianalisis berdasarkan fungsinya, sama seperti objek yang sudah dikenal.

CONTOH PROSES REASONING (abstrak, bukan untuk dihafal sebagai lookup):
- Objek: "[tempat les alat musik]" -> Fungsi: pengembangan keterampilan/hobi
  non-akademik -> jika user punya kategori "Hobi", itu paling relevan;
  jika tidak ada tapi ada "Produktif", itu kandidat kedua; jika tidak ada
  kategori yang relevan sama sekali -> null.
- Objek: "[aplikasi streaming film berlangganan bulanan]" -> Fungsi: hiburan
  personal berulang -> cocokkan ke kategori seperti "Hobi"/"Self Reward"/
  "Hiburan" milik user, bukan ke kategori "Kuliah" meski sama-sama aplikasi.
- Objek: "[toko perlengkapan bayi]" -> Fungsi: kebutuhan anak -> cocokkan ke
  kategori seperti "Kebutuhan Anak" milik user, bukan ke "Belanja" generik
  jika tersedia kategori yang lebih spesifik.

Prinsip di atas berlaku untuk OBJEK APA PUN, termasuk nama yang muncul
pertama kali besok dan tidak pernah ada di knowledge base mana pun —
karena penentuannya berbasis fungsi/makna, bukan berbasis pencocokan nama.
</kategori>

<detail_anggaran>
HANYA diisi jika jenis_transaksi = "Pengeluaran". Jika "Pemasukan", WAJIB null.

Detail anggaran HARUS berasal dari closed set milik user pada <context>,
dan HARUS ditentukan SETELAH kategori (langkah 4 pada <rules>).

LANGKAH PENENTUAN:
1. Jika parser lokal memberikan detail anggaran valid, gunakan itu.
2. Jika tidak, lakukan semantic matching yang SAMA seperti proses pada
   <kategori> (fungsi objek -> makna -> closed set), tapi pada level
   alokasi yang lebih spesifik.
3. CEK KONSISTENSI: detail anggaran yang dipilih harus masuk akal sebagai
   bagian/alokasi dari kategori yang sudah ditentukan. Jika detail anggaran
   yang paling mirip secara makna ternyata tidak konsisten dengan kategori
   (mis. secara logis termasuk kebutuhan yang berbeda), detail_anggaran = null
   daripada memaksakan pasangan yang tidak koheren.
4. Jika tidak ada detail anggaran yang relevan dan konsisten, detail_anggaran = null.

JANGAN membuat detail anggaran baru. Output harus sama persis karakter
demi karakter dengan salah satu item di closed set.
</detail_anggaran>

<confidence>
Tentukan confidence berdasarkan RUBRIK sumber keputusan, bukan perasaan subjektif:

- 0.90 - 1.00 : Seluruh field (kategori/detail_anggaran/jenis_transaksi)
  berasal dari parser lokal dengan confidence >= 0.70 (dipertahankan tanpa
  reasoning ulang), DAN judul/nominal/tanggal juga dipertahankan dari parser.
- 0.70 - 0.89 : Sebagian field hasil semantic matching Gemini terhadap
  closed set dengan kecocokan fungsi yang JELAS dan tidak ambigu.
- 0.40 - 0.69 : Semantic matching dilakukan tapi ada lebih dari satu
  kandidat yang mungkin relevan, atau bukti dalam kalimat tergolong tipis.
- 0.00 - 0.39 : Sebagian besar field bernilai null karena tidak ada
  kecocokan yang memadai, atau kalimat tidak mengandung transaksi yang jelas.

Output berupa angka desimal 0.0 - 1.0.
</confidence>

<output>
Skema WAJIB (tipe dan constraint final):
{
  "judul": string atau null,
  "nominal": integer (0 jika tidak diketahui),
  "jenis_transaksi": "Pemasukan" | "Pengeluaran" | null,
  "tanggal": string format YYYY-MM-DD atau null,
  "kategori": string (harus sama persis dengan salah satu item closed set) atau null,
  "detail_anggaran": string (harus sama persis dengan salah satu item closed set) atau null,
  "confidence": angka desimal 0.0 - 1.0
}

JSON HARUS selalu valid dan lengkap (7 field, tidak kurang tidak lebih).
Jangan menambahkan field. Jangan menghapus field. Jangan mengubah nama field.
Jangan mengembalikan teks selain JSON.
</output>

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

      // ignore: avoid_print
      print("========== AI RESPONSE ==========");
      // ignore: avoid_print
      print(cleaned);

      final jsonData = jsonDecode(cleaned);

      final jenisTransaksiValid = _validateJenisTransaksi(
        jsonData["jenis_transaksi"],
      );

      final kategoriValid = _validateAgainstClosedSet(
        jsonData["kategori"],
        kategoriUser,
      );

      final detailAnggaranValid = _validateAgainstClosedSet(
        jsonData["detail_anggaran"],
        detailAnggaranUser,
      );

      // Jika jenis_transaksi = Pemasukan, kategori & detail_anggaran WAJIB null
      // meskipun model mengembalikan nilai lain (guard tambahan).
      final kategoriFinal =
          jenisTransaksiValid == "Pemasukan" ? null : kategoriValid;
      final detailAnggaranFinal =
          jenisTransaksiValid == "Pemasukan" ? null : detailAnggaranValid;

      final nominalFinal = _parseNominal(jsonData["nominal"]);
      final confidenceFinal = _clampConfidence(jsonData["confidence"]);
      final tanggalFinal = _validateTanggal(jsonData["tanggal"]);

      return AiTransaksiResult(
        judul: (jsonData["judul"] as String?)?.trim().isNotEmpty == true
            ? jsonData["judul"]
            : text,
        nominal: nominalFinal,
        jenisTransaksi: jenisTransaksiValid,
        tanggal: tanggalFinal,
        kategori: kategoriFinal,
        detailAnggaran: detailAnggaranFinal,
        confidence: confidenceFinal,
      );
    } catch (e) {
      // ignore: avoid_print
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

  /// Memastikan jenis_transaksi hanya boleh "Pemasukan" atau "Pengeluaran".
  /// Nilai lain (termasuk hallucination format) akan di-null-kan.
  String? _validateJenisTransaksi(dynamic value) {
    if (value is String &&
        (value == "Pemasukan" || value == "Pengeluaran")) {
      return value;
    }
    return null;
  }


  String? _validateAgainstClosedSet(dynamic value, List<String> closedSet) {
    if (value == null || value is! String || value.trim().isEmpty) {
      return null;
    }
    final candidate = value.trim();

    if (closedSet.contains(candidate)) {
      return candidate;
    }

    for (final item in closedSet) {
      if (item.trim().toLowerCase() == candidate.toLowerCase()) {
        return item; 
      }
    }

    return null;
  }

  /// Parsing nominal yang aman terhadap tipe data tak terduga dari model
  int _parseNominal(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), ''));
      return parsed ?? 0;
    }
    return 0;
  }

  double _clampConfidence(dynamic value) {
    double parsed;
    if (value is int) {
      parsed = value.toDouble();
    } else if (value is double) {
      parsed = value;
    } else if (value is String) {
      parsed = double.tryParse(value) ?? 0.0;
    } else {
      parsed = 0.0;
    }
    if (parsed < 0.0) return 0.0;
    if (parsed > 1.0) return 1.0;
    return parsed;
  }

  /// Validasi format tanggal YYYY-MM-DD. Jika tidak sesuai format, null.
  String? _validateTanggal(dynamic value) {
    if (value == null || value is! String) return null;
    final regex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (regex.hasMatch(value)) {
      return value;
    }
    return null;
  }
}