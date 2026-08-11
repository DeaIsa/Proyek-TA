# LAPORAN AUDIT: SINKRONISASI HISTORI ANGGARAN BERDASARKAN PERIODE
**Aplikasi:** GenZ Fin (Flutter + Supabase/PostgreSQL)  
**Fokus Audit:** Modul Anggaran & Sinkronisasi Dropdown Periode (Bulan & Tahun)  
**Status:** Audit Revisi (Analisis & Investigasi Tanpa Perubahan Kode)

---

## 1. Struktur Modul Anggaran

Berikut adalah daftar file yang menyusun modul Anggaran beserta fungsi utamanya:

| No | File | Kategori | Fungsi Utama |
| :--- | :--- | :--- | :--- |
| 1 | `lib/anggaran/anggaran_page.dart` | UI (Halaman Utama) | Menampilkan ringkasan makro anggaran bulanan, dropdown periode (bulan & tahun), progress indicator lingkaran, kartu kategori induk (Primer/Sekunder), dan tombol tambah subkategori. |
| 2 | `lib/anggaran/detail_kategori_induk.dart` | UI (Detail Kategori) | Menampilkan rincian kalkulasi kategori induk (Limit Awal, Dana Tambahan, Total Anggaran, Terpakai, Sisa) dan daftar subkategori di dalamnya. |
| 3 | `lib/anggaran/detail_anggaran.dart` | UI (Detail Subkategori) | Menampilkan progres penggunaan nominal subkategori dan riwayat perubahan anggaran (pemasukan/penambahan dana) dari transaksi. |
| 4 | `lib/anggaran/tambah_subkategori.dart` | UI (Modal Bottom Sheet) | Form input pembuatan subkategori baru (nama, nominal, tanggal mulai & berakhir, dan jenis kategori). |
| 5 | `lib/anggaran/widgets/kategori_induk_card.dart` | Widget Reusable | Komponen kartu ringkasan untuk kategori Primer dan Sekunder pada halaman utama. |
| 6 | `lib/anggaran/widgets/subkategori_item.dart` | Widget Reusable | Komponen item daftar subkategori yang menampilkan progress bar, alokasi, terpakai, dan sisa. |
| 7 | `lib/anggaran/providers/anggaran_provider.dart` | State Management | Mengelola state utama anggaran (`selectedMonth`, `selectedYear`), pemanggilan service, eksekusi filter memori, dan perhitungan agregat. |
| 8 | `lib/anggaran/providers/detail_anggaran_provider.dart` | State Management | Mengelola state list detail anggaran aktif untuk pencarian referensi ID. |
| 9 | `lib/anggaran/kategori_provider.dart` | Provider Legacy | Provider lama berbasis mock HTTP API (`https://your-api.com/api`), tidak digunakan dalam alur utama. |
| 10 | `lib/anggaran/services/anggaran_service.dart` | Supabase Service | Melakukan query langsung ke database Supabase untuk tabel `anggaran`, `detail_anggaran`, dan `alokasi_keuangan` / `detail_alokasi`. |
| 11 | `lib/anggaran/services/detail_anggaran_service.dart` | Supabase Service | Menangani query detail anggaran dan riwayat transaksi pemasukan per subkategori. |
| 12 | `lib/anggaran/models/anggaran_model.dart` | Entity Model | Representasi model data untuk tabel `anggaran`. |
| 13 | `lib/anggaran/models/detail_anggaran_model.dart` | Entity Model | Representasi model data untuk tabel `detail_anggaran`. |
| 14 | `lib/currency_formatter.dart` | Utility Helper | Fungsi helper pemformatan angka integer ke format mata uang Rupiah (`formatRupiah`). |

---

## 2. Alur State Dropdown

### A. Definisi State
Pada `AnggaranProvider`:
* `selectedMonth`: String nama bulan (default diinisialisasi dengan bulan sistem saat ini: `monthList[DateTime.now().month - 1]`).
* `selectedYear`: Integer tahun (default: `DateTime.now().year`).
* `monthList`: Daftar 12 nama bulan (`['Januari', 'Februari', ..., 'Desember']`).
* `yearList`: Daftar opsi tahun (`[2022, 2023, ..., 2030]`).

### B. Event Dropdown
Pada `AnggaranPage`:
* Dropdown Bulan `onChanged`: Memanggil `anggaranProv.changeMonth(value)`.
* Dropdown Tahun `onChanged`: Memanggil `anggaranProv.changeYear(value)`.

### C. Alur Eksekusi Fungsi Provider
Ketika `changeMonth(month)` atau `changeYear(year)` dipanggil:
1. State lokal `selectedMonth` / `selectedYear` diperbarui.
2. Memanggil `filterAnggaranByMonth()`.
3. Memanggil `_updateLimitAwal()`.
4. Memanggil `loadSemuakategori()`.
5. Memanggil `hitungSummary()`.
6. Memanggil `notifyListeners()`.

### D. Hasil Penelusuran (Tracing ke Database/Filter)
**Nilai dropdown TIDAK PERNAH diteruskan ke query database dan TIDAK DIGUNAKAN dalam filter.**

Potongan kode pada `AnggaranProvider`:
```dart
void filterAnggaranByMonth() {
  final tempAnggaran = List<AnggaranModel>.from(anggaranList);
  final Map<String, AnggaranModel> activeAnggaranMap = {};

  for (final a in tempAnggaran) {
    final key = a.namaAnggaran.toLowerCase();
    if (!activeAnggaranMap.containsKey(key)) {
      activeAnggaranMap[key] = a;
    }
  }

  filteredAnggaran = activeAnggaranMap.values.toList();
}
```
**Fakta Temuan:**
* Fungsi bernama `filterAnggaranByMonth()`, namun sama sekali tidak menggunakan variabel `selectedMonth` maupun `selectedYear`.
* Fungsi ini hanya melakukan deduplikasi data `anggaranList` berdasarkan nama (`primer` & `sekunder`) dan mengambil record paling atas (karena diurutkan `created_at desc` saat fetch awal).
* Akibatnya: Memilih bulan apa pun (misalnya **Agustus 2026**) akan tetap menghasilkan data anggaran yang sama persis dengan record terakhir di database.

---

## 3. Audit Query Database

### A. Query Pengambilan Data Anggaran (`AnggaranService.getAnggaran`)
```dart
Future<List<AnggaranModel>> getAnggaran() async {
  final user = supabase.auth.currentUser;
  final response = await supabase
      .from('anggaran')
      .select()
      .eq('user_id', user!.id)
      .order('created_at', ascending: false);
  ...
}
```
* **Masalah:** Query mengambil seluruh data anggaran milik user tanpa filter parameter bulan, tahun, tanggal `created_at`, atau kolom periode.

### B. Query Pengambilan Limit Awal Alokasi (`AnggaranService.getLimitAlokasi`)
```dart
if (targetAlokasiId == null) {
  final alokasi = await supabase
      .from('alokasi_keuangan')
      .select('id')
      .eq('userid', userId)
      .order('createdat', ascending: false)
      .limit(1)
      .single();
  targetAlokasiId = alokasi['id'];
}
```
* **Masalah:** Menggunakan klausa fallback `.order('createdat', ascending: false).limit(1)`. Jika `alokasiId` kosong/null, sistem selalu mengambil alokasi keuangan paling terakhir yang dibuat tanpa melihat periode yang dipilih.

### C. Query Subkategori (`AnggaranService.getKategori`)
```dart
Future<List<dynamic>> getKategori(String anggaranId) async {
  final response = await supabase
      .from('detail_anggaran')
      .select()
      .eq('anggaran_id', anggaranId);
  return response;
}
```
* **Masalah:** Mengambil subkategori hanya berdasarkan `anggaran_id`. Karena `anggaran_id` yang didapat dari `filteredAnggaran` adalah ID anggaran terakhir, maka subkategori yang dimuat selalu subkategori milik anggaran terakhir tersebut.

---

## 4. Audit Provider (`AnggaranProvider`)

1. **Pemuatan Awal Data:**
   * Di konstruktor `AnggaranProvider()`, fungsi `fetchAnggaran()` dipanggil sekali saat inisialisasi aplikasi.
   * `fetchAnggaran()` memanggil `_service.getAnggaran()`, lalu memanggil `filterAnggaranByMonth()`, `_updateLimitAwal()`, `loadSemuakategori()`, dan `hitungSummary()`.
2. **Reaktivitas Dropdown:**
   * Ketika dropdown diubah, provider menjalankan fungsi `changeMonth()` atau `changeYear()`.
   * Namun karena `filterAnggaranByMonth()` tidak memfilter tanggal, data di `filteredAnggaran` tidak berubah.
   * Fungsi `hitungSummary()` menghitung ulang angka-angka dari data yang sama persis.
   * `notifyListeners()` memicu UI build ulang, namun nilai yang dirender tidak mengalami perubahan (statis).

---

## 5. Audit Perhitungan Ringkasan

* **Total Limit Awal (`totalLimitAwal`):** Dihitung dari `limitAwalPrimer + limitAwalSekunder`, yang diambil dari tabel `alokasi_keuangan` milik row anggaran teratas.
* **Total Dana Tambahan (`totalDanaTambahan`):** Dihitung dari selisih `totalAnggaran - limitAwal`.
* **Total Terpakai (`totalTerpakai`):** Dihitung dari akumulasi `nominal_terpakai` pada `primerSubkategori` dan `sekunderSubkategori`.
* **Sisa Anggaran (`sisaAnggaran`):** Dihitung dari akumulasi `sisaTotalAnggaran` pada `filteredAnggaran`.

**Temuan:** Seluruh kalkulasi ringkasan makro dan mikro **hanya mengolah data global record terakhir yang tersimpan di `filteredAnggaran`**, bukan data yang terfilter sesuai bulan/tahun yang dipilih pada dropdown.

---

## 6. Audit Halaman Detail Kategori (`DetailKategoriIndukPage`)

* Halaman ini hanya menerima parameter `title` ("Primer" atau "Sekunder") dari navigator.
* Halaman **tidak menerima parameter periode (bulan/tahun)**.
* Nilai kalkulasi (Limit Awal, Dana Tambahan, Total Anggaran, Terpakai, Sisa) dan daftar subkategori dibaca langsung dari `Provider.of<AnggaranProvider>(context)`.
* **Temuan:** Karena `AnggaranProvider` belum memfilter data berdasarkan periode, halaman Detail Kategori otomatis menampilkan data anggaran terakhir secara statis.

---

## 7. Audit Halaman Detail Anggaran (`DetailAnggaranPage`)

* Menampilkan informasi subkategori tertentu dari `Map<String, dynamic> data`.
* Pada bagian **Riwayat Perubahan Anggaran**:
  ```dart
  final provider = Provider.of<TransaksiProvider>(context);
  final riwayat = provider.transaksiList
      .where((t) => t.detailAnggaranId == data['id'] && t.jenisTransaksi == 'pemasukan')
      .toList();
  ```
* **Temuan:**
  1. Riwayat perubahan anggaran mengambil seluruh transaksi pemasukan berdasarkan `detailAnggaranId` tanpa membatasi periode bulan/tahun transaksi.
  2. Pengecekan status kedaluwarsa (*Expired*) di `SubKategoriItem` menggunakan `DateTime.now().isAfter(akhir)`, bukan membandingkan terhadap bulan/tahun yang sedang aktif dipilih pada dropdown.

---

## A. Ringkasan Temuan

* Dropdown berubah di UI: **✔ BERJALAN**
* State `selectedMonth` & `selectedYear` tersimpan di Provider: **✔ BERJALAN**
* Fungsi `filterAnggaranByMonth()` dipanggil saat dropdown berubah: **✔ BERJALAN**
* `filterAnggaranByMonth()` melakukan filter berdasarkan bulan/tahun: **✘ TIDAK BERJALAN** (Hanya deduplikasi nama kategori)
* Query Supabase menerima parameter periode/bulan/tahun: **✘ TIDAK ADA** (Mengambil semua data atau memakai `order by created_at desc limit 1`)
* Halaman Detail Kategori & Detail Anggaran terikat pada periode dropdown: **✘ TIDAK TERIKAT** (Membaca state global/terakhir)

---

## B. Diagram Alur Data Saat Ini

```
[ User Mengubah Dropdown (Contoh: Agustus 2026) ]
                       │
                       ▼
    [ AnggaranProvider.changeMonth() / changeYear() ]
                       │
                       ▼
    [ Simpan selectedMonth & selectedYear di Provider ]
                       │
                       ▼
         [ Panggil filterAnggaranByMonth() ]
                       │
                       ├─► (selectedMonth & selectedYear DIABAIKAN)
                       ├─► Hanya melakukan deduplikasi nama kategori
                       │
                       ▼
  [ filteredAnggaran Tetap Berisi Record Anggaran TERAKHIR ]
                       │
                       ├─► _updateLimitAwal()  ──► Ambil limit alokasi terakhir
                       ├─► loadSemuakategori() ──► Ambil detail subkategori terakhir
                       ├─► hitungSummary()     ──► Hitung total dari data terakhir
                       │
                       ▼
             [ notifyListeners() ]
                       │
                       ▼
  [ UI Merender Data Anggaran Lama / Terakhir (Bukan Kosong/Rp0) ]
```

---

## C. Daftar Titik Masalah

| No | File | Fungsi / Lokasi | Masalah |
| :--- | :--- | :--- | :--- |
| 1 | `lib/anggaran/providers/anggaran_provider.dart` | `filterAnggaranByMonth()` | Mengabaikan variabel `selectedMonth` dan `selectedYear`. Hanya melakukan deduplikasi nama kategori sehingga selalu menghasilkan data anggaran terakhir. |
| 2 | `lib/anggaran/services/anggaran_service.dart` | `getAnggaran()` | Mengambil seluruh data anggaran user tanpa klausa filter periode bulan dan tahun dari Supabase (`created_at` / `periode_awal` / `periode_akhir`). |
| 3 | `lib/anggaran/services/anggaran_service.dart` | `getLimitAlokasi()` | Menggunakan fallback `.order('createdat', ascending: false).limit(1)` sehingga selalu mengembalikan limit dari alokasi paling baru. |
| 4 | `lib/anggaran/widgets/subkategori_item.dart` | `build()` (isExpired check) | Menggunakan `DateTime.now().isAfter(akhir)` alih-alih membandingkan dengan periode bulan/tahun yang sedang dilihat di dropdown. |
| 5 | `lib/anggaran/detail_anggaran.dart` | `build()` (Riwayat Pemasukan) | Mengambil semua transaksi pemasukan berdasarkan `detailAnggaranId` tanpa memfilter periode tanggal transaksi. |
| 6 | `lib/anggaran/services/detail_anggaran_service.dart` | `getDetailAnggaran()` | Mengambil anggaran terbaru per kategori via `order('created_at', ascending: false)` tanpa filter periode. |

---

## D. Akar Masalah Utama

Akar masalah utama ketidaksinkronan data adalah:

1. **Logika Filter di Provider Tidak Menggunakan Variabel Periode**:
   Fungsi `filterAnggaranByMonth()` di `AnggaranProvider` tidak memvalidasi kecocokan antara `selectedMonth` / `selectedYear` dengan tanggal pembuatan atau periode anggaran (`created_at` / `periode_awal` / `periode_akhir`).
2. **Ketiadaan Parameter Periode pada Lapisan Service (Query Supabase)**:
   Lapisan service dirancang dengan asumsi aplikasi hanya menampilkan data anggaran aktif paling terakhir (`order by created_at desc`), sehingga ketika pengguna memilih bulan di masa depan (Agustus 2026) atau masa lalu, aplikasi tetap menampilkan snapshot data anggaran terakhir.

---

## E. Dampak

1. **Halaman Utama Anggaran (`AnggaranPage`):** Filter dropdown periode tidak berdampak pada data yang ditampilkan; seluruh kartu ringkasan menampilkan data anggaran terakhir.
2. **Kartu Kategori Induk (`KategoriIndukCard`):** Sisa anggaran Primer dan Sekunder statis dan tidak mengikuti periode yang dipilih.
3. **Halaman Detail Kategori (`DetailKategoriIndukPage`):** Menampilkan rincian limit, total anggaran, terpakai, dan subkategori dari anggaran terakhir.
4. **Halaman Detail Subkategori (`DetailAnggaranPage`):** Riwayat perubahan anggaran dan badge kedaluwarsa tidak sinkron dengan periode waktu yang dipilih.

---

## F. Rekomendasi Perubahan Minimal (Konseptual)

1. **Sinkronisasi Logika Filter di `AnggaranProvider`**:
   * Perbaiki fungsi `filterAnggaranByMonth()` untuk mencocokkan bulan (`selectedMonth`) dan tahun (`selectedYear`) dengan tanggal data anggaran (`created_at` atau `periodeAwal`/`periodeAkhir`).
   * Jika tidak ditemukan data pada periode tersebut, kosongkan `filteredAnggaran` (`[]`) dan setel seluruh variabel kalkulasi menjadi `0`.
2. **Helper Mapping Nama Bulan ke Angka**:
   * Sediakan fungsi konversi nama bulan Bahasa Indonesia (misal: "Agustus") menjadi integer bulan (8) untuk mempermudah perbandingan tanggal.
3. **Penanganan Tampilan Kosong (*Empty State*)**:
   * Tambahkan visualisasi kondisi kosong / Rp0 pada `AnggaranPage` dan `DetailKategoriIndukPage` ketika periode yang dipilih belum memiliki alokasi anggaran.
4. **Pengikatan Periode pada Halaman Detail**:
   * Pastikan halaman detail kategori dan detail subkategori merujuk pada state periode yang sedang aktif dipilih.
