# DESIGN — Aplikasi Penghitung Lembur

## 1. Arah Desain

Nama kerja aplikasi: **JamPlus**.

JamPlus dirancang sebagai aplikasi pencatatan pribadi yang terasa ringan, tenang, dan dapat dipercaya. Pengguna harus bisa mencatat lembur dalam beberapa detik, langsung memahami hasil hitung, dan mengetahui alasan suatu waktu dibayar atau tidak dibayar.

Prinsip utama:

- **Jelas:** total, durasi, dan rincian tarif mudah ditemukan.
- **Manusiawi:** teks menggunakan kalimat sehari-hari, bukan istilah teknis database atau penggajian.
- **Transparan:** hasil hitung selalu disertai penjelasan singkat.
- **Efisien:** input yang dapat disimpulkan aplikasi tidak perlu diketik pengguna.
- **Aman:** tindakan berisiko seperti menghapus atau menghitung ulang selalu dikonfirmasi.
- **Konsisten:** komponen, jarak, warna, format waktu, dan format uang mengikuti satu sistem.

Dokumen ini melengkapi `PRD.md`. Aturan tarif dan hasil hitung tetap mengikuti PRD.

## 2. Kepribadian Produk

Produk harus terasa seperti asisten pencatat yang teliti, bukan aplikasi akuntansi yang kaku.

Karakter bahasa:

- singkat dan langsung;
- sopan tanpa terlalu formal;
- tidak menyalahkan pengguna;
- menjelaskan cara memperbaiki kesalahan;
- menggunakan istilah yang sama di seluruh layar.

Gunakan:

- `Catatan lembur sudah disimpan`
- `Selesai besok pukul 01:02`
- `2 jam tidak dihitung karena lembur Sabtu baru dimulai pukul 14:00`
- `Belum ada catatan di bulan ini`

Hindari:

- `Success`
- `Invalid input`
- `Terjadi kesalahan pada sistem`
- `Record berhasil di-insert`
- `User harus memilih end datetime yang valid`

## 3. Arsitektur Informasi

Navigasi utama menggunakan tiga tujuan agar tetap sederhana:

1. **Beranda** untuk ringkasan dan akses cepat.
2. **Riwayat** untuk mencari dan mengelola catatan.
3. **Rekap** untuk melihat total periode dan mengekspor data.

Pengaturan dibuka melalui ikon roda gigi di kanan atas. Tambah lembur tersedia sebagai tombol aksi utama di Beranda dan Riwayat.

```text
JamPlus
├── Beranda
│   ├── Ringkasan bulan
│   ├── Catatan terbaru
│   └── Tambah lembur
├── Riwayat
│   ├── Cari dan filter
│   ├── Detail lembur
│   ├── Ubah lembur
│   └── Hapus lembur
├── Rekap
│   ├── Ringkasan tarif
│   ├── Rincian per tanggal
│   └── Ekspor CSV
└── Pengaturan
    ├── Tarif lembur
    ├── Jam lembur
    └── Kembalikan aturan bawaan
```

## 4. Sistem Visual

### 4.1 Gaya visual

- Gunakan Material 3 sebagai dasar, dengan penyesuaian token aplikasi.
- Tampilan bersih dengan latar netral, satu warna utama, dan sedikit elevasi.
- Hindari terlalu banyak kotak, garis tebal, gradien, dan warna mencolok.
- Gunakan ruang kosong untuk membentuk kelompok informasi.
- Nominal adalah fokus visual utama; keterangan dan metadata berada pada hierarki berikutnya.

### 4.2 Warna terang

| Token | Nilai | Penggunaan |
|---|---|---|
| `primary` | `#2563EB` | Tombol utama, elemen aktif, tautan |
| `onPrimary` | `#FFFFFF` | Teks di atas warna utama |
| `primaryContainer` | `#DBEAFE` | Latar informasi utama yang lembut |
| `onPrimaryContainer` | `#1E3A8A` | Teks pada primary container |
| `secondary` | `#0F766E` | Aksen durasi dan tarif |
| `background` | `#F8FAFC` | Latar halaman |
| `surface` | `#FFFFFF` | Kartu dan lembar dialog |
| `surfaceMuted` | `#F1F5F9` | Area sekunder dan input nonaktif |
| `textPrimary` | `#0F172A` | Teks utama |
| `textSecondary` | `#64748B` | Metadata dan bantuan |
| `outline` | `#CBD5E1` | Batas input dan pemisah |
| `success` | `#15803D` | Status tersimpan dan nilai yang dibayar |
| `warning` | `#B45309` | Waktu tidak dibayar dan tumpang tindih |
| `error` | `#B91C1C` | Validasi dan tindakan hapus |

### 4.3 Warna gelap

Tema gelap mengikuti pilihan sistem perangkat.

| Token | Nilai |
|---|---|
| `primary` | `#93C5FD` |
| `onPrimary` | `#172554` |
| `primaryContainer` | `#1E3A8A` |
| `background` | `#020617` |
| `surface` | `#0F172A` |
| `surfaceMuted` | `#1E293B` |
| `textPrimary` | `#F8FAFC` |
| `textSecondary` | `#94A3B8` |
| `outline` | `#475569` |
| `success` | `#4ADE80` |
| `warning` | `#FBBF24` |
| `error` | `#FCA5A5` |

Warna tidak boleh menjadi satu-satunya pembeda status. Selalu sertakan teks atau ikon.

### 4.4 Tipografi

Gunakan font sistem Material agar aplikasi tetap cepat dan konsisten dengan perangkat.

| Gaya | Ukuran | Berat | Penggunaan |
|---|---:|---:|---|
| Display amount | 32 | 700 | Total nominal bulanan |
| Headline | 24 | 700 | Judul utama halaman |
| Title | 18 | 600 | Judul kartu dan bagian |
| Body | 16 | 400 | Isi utama dan input |
| Body small | 14 | 400 | Metadata dan bantuan |
| Label | 14 | 600 | Tombol, chip, dan label |
| Caption | 12 | 500 | Informasi pelengkap |

Aturan tipografi:

- nominal menggunakan angka tabular jika tersedia;
- jangan gunakan lebih dari tiga ukuran teks dalam satu kartu;
- hormati text scaling perangkat hingga sekurangnya 200 persen;
- jangan memotong nominal atau pesan penting dengan elipsis.

### 4.5 Jarak, ukuran, dan bentuk

Gunakan grid dasar 4 dp.

| Token | Nilai | Penggunaan |
|---|---:|---|
| `spaceXs` | 4 | Jarak ikon dengan label kecil |
| `spaceSm` | 8 | Jarak antaritem rapat |
| `spaceMd` | 12 | Padding chip dan kelompok kecil |
| `spaceLg` | 16 | Padding kartu dan sisi layar |
| `spaceXl` | 24 | Jarak antarbagian |
| `space2xl` | 32 | Pemisah kelompok utama |

- Padding horizontal halaman: 16 dp pada ponsel, 24 dp pada layar lebar.
- Radius input dan tombol: 12 dp.
- Radius kartu dan dialog: 16 dp.
- Tinggi tombol utama: sedikitnya 52 dp.
- Target sentuh semua kontrol: sedikitnya 48 × 48 dp.
- Elevasi kartu: 0 pada kondisi biasa, 1 saat perlu dipisahkan dari latar.
- Garis pemisah: 1 dp dan hanya digunakan bila ruang kosong tidak cukup.

### 4.6 Ikon

Gunakan satu keluarga ikon Material Symbols dengan gaya rounded.

- tambah: `add_rounded`
- riwayat: `history_rounded`
- rekap: `bar_chart_rounded`
- pengaturan: `settings_rounded`
- waktu: `schedule_rounded`
- kalender: `calendar_month_rounded`
- ekspor: `ios_share_rounded`
- ubah: `edit_rounded`
- hapus: `delete_outline_rounded`
- informasi: `info_outline_rounded`

Ikon yang melakukan tindakan harus memiliki tooltip dan semantic label.

## 5. Komponen Inti

### 5.1 App shell

- `Scaffold` dengan `NavigationBar` di bawah.
- Isi halaman mempertahankan posisi scroll ketika berpindah tab.
- Floating action button bertuliskan `Tambah lembur`, bukan ikon tanpa teks.
- Pada layar sempit, tombol dapat menjadi FAB ikon setelah pengguna menggulir ke bawah, tetapi semantic label tetap lengkap.

### 5.2 Kartu ringkasan

Kartu utama menampilkan:

- label periode;
- total nominal sebagai fokus;
- durasi dibayar;
- jumlah sesi;
- affordance untuk mengganti bulan.

Gunakan satu kartu utama, bukan kumpulan kartu kecil untuk setiap angka. Informasi sekunder dapat dibagi menjadi dua kolom di bagian bawah kartu.

### 5.3 Kartu catatan lembur

Urutan informasi:

1. tanggal dan hari;
2. kebutuhan lembur;
3. waktu mulai–selesai;
4. durasi dibayar;
5. total nominal.

Contoh:

```text
Senin, 10 Agustus 2026                 Rp123.750
Antar Ibu Erica ke kantor
17:30–23:33 · 6 jam 3 menit dibayar
```

Jika melewati tengah malam:

```text
Rabu, 5 Agustus 2026                    Rp48.333
Antar Ibu Erica ke kantor
22:00–00:08 besok · 2 jam 8 menit dibayar
```

Kartu dapat ditekan untuk membuka detail. Jangan menempatkan tombol ubah dan hapus langsung pada setiap kartu; sediakan melalui halaman detail atau menu konteks agar daftar tetap bersih.

### 5.4 Pemilih periode

- Tampilkan `Agustus 2026` sebagai tombol berbentuk pill.
- Menekan tombol membuka bottom sheet berisi bulan dan tahun.
- Sediakan aksi `Bulan ini`.
- Perubahan periode langsung memperbarui isi tanpa tombol Terapkan jika hanya satu pilihan.

### 5.5 Input tanggal dan waktu

- Input terlihat seperti field biasa, tetapi dibuka dengan date picker atau time picker.
- Hari ditampilkan bersama tanggal, misalnya `Senin, 10 Agustus 2026`.
- Jam menggunakan format 24 jam.
- Field selesai menampilkan tanggal juga jika berbeda hari.
- Setelah waktu selesai dipilih lebih kecil dari waktu mulai, tampilkan banner kecil `Selesai Selasa, 00:08 · besok`.
- Jangan meminta pengguna memilih hari secara manual.

### 5.6 Kartu preview perhitungan

Preview selalu terlihat setelah data waktu valid.

```text
Perkiraan upah
Rp123.750

Waktu aktual       6 jam 3 menit
Waktu dibayar      6 jam 3 menit

17:30–23:00   5 jam 30 menit × Rp20.000
23:00–23:33   33 menit × Rp25.000

Lihat rincian
```

Jika ada waktu tidak dibayar, tampilkan baris berikon informasi:

`2 jam tidak dihitung karena lembur Sabtu baru dimulai pukul 14:00.`

### 5.7 Chip status

Gunakan seperlunya:

- `Lewat tengah malam`
- `Ada waktu tidak dibayar`
- `Aturan lama`

Chip harus menggunakan teks yang jelas dan tidak hanya warna.

### 5.8 Snackbar

- Satu pesan singkat, maksimal dua baris.
- Tindakan undo hanya digunakan bila implementasi benar-benar dapat mengembalikan data.
- Durasi cukup untuk dibaca dan mengikuti accessibility timeout.

Contoh:

- `Catatan lembur sudah disimpan.`
- `Perubahan sudah diterapkan untuk catatan baru.`
- `File rekap siap dibagikan.`

### 5.9 Dialog

Dialog hanya untuk tindakan yang perlu keputusan eksplisit.

Hapus:

- Judul: `Hapus catatan ini?`
- Isi: `Catatan yang sudah dihapus tidak dapat dikembalikan.`
- Tombol: `Batal` dan `Hapus`

Waktu tumpang tindih:

- Judul: `Ada catatan lain di waktu yang sama`
- Isi: `Catatan ini bertumpang tindih dengan “Antar Ibu Erica ke kantor”, 17:30–22:00.`
- Tombol: `Periksa lagi` dan `Tetap simpan`

Total Rp0:

- Judul: `Waktu ini tidak masuk jam lembur`
- Isi: `Catatan tetap dapat disimpan, tetapi perkiraan upahnya Rp0.`
- Tombol: `Ubah waktu` dan `Tetap simpan`

## 6. Desain Setiap Layar

### 6.1 Beranda

Tujuan: dalam sekali lihat pengguna mengetahui total bulan ini dan dapat menambah catatan.

```text
┌─────────────────────────────────────┐
│ JamPlus                         ⚙  │
│                                     │
│ [ Agustus 2026                 ▾ ]  │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ Total lembur bulan ini          │ │
│ │ Rp1.245.750                     │ │
│ │                                 │ │
│ │ 42 jam 18 menit     9 sesi      │ │
│ └─────────────────────────────────┘ │
│                                     │
│ Catatan terbaru       Lihat semua   │
│ ┌─────────────────────────────────┐ │
│ │ Senin, 10 Agustus    Rp123.750  │ │
│ │ Antar Ibu Erica ke kantor       │ │
│ │ 17:30–23:33                    › │ │
│ └─────────────────────────────────┘ │
│                                     │
│                 [＋ Tambah lembur]  │
│ Beranda        Riwayat        Rekap │
└─────────────────────────────────────┘
```

Perilaku:

- bulan berjalan dipilih saat pertama dibuka;
- total menggunakan animasi angka yang singkat hanya saat periode berubah;
- daftar terbaru menampilkan maksimal lima entri;
- jika belum ada data, tampilkan empty state dan tombol tambah;
- jangan tampilkan grafik pada Beranda MVP karena total dan daftar lebih berguna untuk jumlah data kecil.

Empty state:

- Judul: `Belum ada catatan di bulan ini`
- Isi: `Tambahkan waktu lembur pertama untuk melihat totalnya di sini.`
- Aksi: `Tambah lembur`

### 6.2 Tambah lembur

Gunakan halaman penuh agar keyboard dan picker tidak membuat form terasa sempit.

```text
┌─────────────────────────────────────┐
│ ‹  Tambah lembur                    │
│                                     │
│ Kebutuhan lembur                    │
│ [ Antar Ibu Erica ke kantor       ] │
│                                     │
│ Tanggal                             │
│ [ Senin, 10 Agustus 2026          ] │
│                                     │
│ Mulai                 Selesai       │
│ [ 17:30 ]             [ 23:33 ]     │
│                                     │
│ Catatan tambahan                    │
│ [ Opsional                        ] │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ Perkiraan upah                  │ │
│ │ Rp123.750                       │ │
│ │ 6 jam 3 menit dibayar           │ │
│ │ Lihat rincian                   │ │
│ └─────────────────────────────────┘ │
│                                     │
│ [             Simpan              ] │
└─────────────────────────────────────┘
```

Urutan fokus:

1. kebutuhan lembur;
2. tanggal;
3. waktu mulai;
4. waktu selesai;
5. catatan tambahan;
6. simpan.

Perilaku:

- tanggal awal menggunakan hari ini;
- bila hari kerja, waktu mulai awal dapat disarankan 17:30; Sabtu 14:00; Minggu tidak diberi asumsi waktu;
- saran waktu hanya nilai awal dan selalu dapat diubah;
- preview dihitung otomatis tanpa tombol Hitung;
- tombol Simpan tetap terlihat di bagian bawah dan tidak tertutup keyboard;
- saat pengguna mencoba keluar dengan perubahan yang belum disimpan, tampilkan konfirmasi;
- selama penyimpanan berlangsung, tombol menampilkan indikator dan tidak dapat ditekan dua kali.

Validasi di dekat field:

- kebutuhan kosong: `Tulis kebutuhan lemburnya dulu.`
- durasi nol: `Jam selesai harus setelah jam mulai.`
- lebih dari 24 jam: `Satu catatan maksimal 24 jam. Pisahkan menjadi dua catatan.`
- gagal menghitung: `Perhitungan belum tersedia. Periksa kembali tanggal dan waktunya.`

### 6.3 Ubah lembur

Menggunakan layout yang sama dengan Tambah lembur.

Perbedaan:

- judul menjadi `Ubah lembur`;
- tombol menjadi `Simpan perubahan`;
- tampilkan teks `Dihitung dengan aturan yang berlaku saat catatan ini dibuat`;
- jika pengguna mengubah waktu, preview dihitung ulang menggunakan kebijakan yang dipilih sesuai keputusan PRD;
- keluar tanpa menyimpan memunculkan konfirmasi.

### 6.4 Riwayat

```text
┌─────────────────────────────────────┐
│ Riwayat                          ⚙  │
│ [ Cari kebutuhan lembur...        ] │
│ [ Agustus 2026 ▾ ] [ Filter ]       │
│                                     │
│ Senin, 10 Agustus 2026              │
│ ┌─────────────────────────────────┐ │
│ │ Antar Ibu Erica ke kantor       │ │
│ │ 17:30–23:33 · 6 jam 3 menit     │ │
│ │                         Rp123.750│ │
│ └─────────────────────────────────┘ │
│                                     │
│ Sabtu, 8 Agustus 2026               │
│ ┌─────────────────────────────────┐ │
│ │ Antar Ibu Erica ke selatan      │ │
│ │ 22:00–01:02 besok               │ │
│ │                          Rp70.833│ │
│ └─────────────────────────────────┘ │
│                 [＋ Tambah lembur]  │
│ Beranda        Riwayat        Rekap │
└─────────────────────────────────────┘
```

Perilaku:

- pencarian memiliki debounce singkat dan tombol bersihkan;
- kelompokkan entri berdasarkan tanggal mulai;
- urutkan terbaru terlebih dahulu;
- filter aktif terlihat sebagai chip dan dapat dihapus satu per satu;
- gunakan pagination atau pemuatan bertahap jika data sudah besar;
- pull to refresh tidak diperlukan karena data lokal langsung reaktif.

Empty state pencarian:

- Judul: `Tidak ada catatan yang cocok`
- Isi: `Coba kata lain atau hapus beberapa filter.`
- Aksi: `Bersihkan filter`

### 6.5 Detail lembur

```text
┌─────────────────────────────────────┐
│ ‹  Detail lembur                 ⋮  │
│                                     │
│ Senin, 10 Agustus 2026              │
│ Antar Ibu Erica ke kantor           │
│ 17:30–23:33                         │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ Total upah                      │ │
│ │ Rp123.750                       │ │
│ │ 6 jam 3 menit dibayar           │ │
│ └─────────────────────────────────┘ │
│                                     │
│ Rincian perhitungan                 │
│ 17:30–23:00                         │
│ 5 jam 30 menit × Rp20.000 Rp110.000 │
│                                     │
│ 23:00–23:33                         │
│ 33 menit × Rp25.000        Rp13.750 │
│                                     │
│ Aturan tarif                        │
│ Berlaku saat catatan dibuat         │
│                                     │
│ [             Ubah                ] │
└─────────────────────────────────────┘
```

Menu kanan atas berisi `Ubah` dan `Hapus`. Informasi tidak dibayar ditempatkan sebagai segmen sendiri dengan tarif `Tidak dibayar`, bukan disembunyikan.

### 6.6 Rekap

Urutan konten:

1. pemilih periode;
2. total nominal;
3. total durasi dibayar dan jumlah sesi;
4. pembagian tarif Rp20.000 dan Rp25.000;
5. waktu tidak dibayar;
6. rincian per tanggal;
7. tombol ekspor.

Untuk pembagian tarif, gunakan progress bar bertumpuk dengan label teks dan angka. Jangan gunakan pie chart karena dua kategori lebih mudah dibandingkan dengan bar.

Contoh label:

- `Tarif Rp20.000 · 28 jam 30 menit`
- `Tarif Rp25.000 · 13 jam 48 menit`
- `Tidak dibayar · 2 jam`

Tombol ekspor:

- label `Ekspor rekap CSV`;
- setelah file dibuat, buka share sheet perangkat;
- jika gagal, tampilkan `Rekap belum berhasil dibuat. Coba lagi.`

### 6.7 Pengaturan

Kelompokkan field berdasarkan makna:

- **Tarif per jam:** tarif normal dan tarif tinggi.
- **Hari kerja:** jam pagi mulai/selesai, jam lembur sore, jam tarif tinggi.
- **Sabtu:** jam lembur mulai dan jam tarif tinggi.
- **Perhitungan:** metode prorata dan pembulatan.

Gunakan format mata uang pada input tarif. Jangan tampilkan angka mentah `20000`; tampilkan `Rp20.000`.

Sebelum menyimpan:

- tampilkan ringkasan aturan dalam bahasa manusia;
- contoh: `Senin–Jumat dibayar Rp20.000 per jam mulai 17:30. Mulai 23:00 tarifnya Rp25.000 per jam.`;
- jelaskan bahwa perubahan hanya berlaku untuk catatan baru;
- tombol utama `Simpan aturan`;
- tombol sekunder `Kembalikan aturan bawaan`.

Konfirmasi reset:

- Judul: `Kembalikan aturan bawaan?`
- Isi: `Tarif dan jam lembur akan kembali ke pengaturan awal. Catatan lama tidak berubah.`
- Tombol: `Batal` dan `Kembalikan`

## 7. State dan Umpan Balik

Setiap layar yang memuat data harus mendukung empat state berikut:

### Loading

- gunakan skeleton untuk daftar dan kartu ringkasan;
- gunakan progress indicator kecil pada aksi simpan/ekspor;
- jangan menutup seluruh layar dengan spinner jika konten lama masih dapat ditampilkan.

### Empty

- jelaskan bahwa belum ada data, bukan bahwa terjadi kesalahan;
- sertakan satu tindakan paling relevan;
- ilustrasi bersifat opsional dan tidak boleh mendominasi layar.

### Error

- jelaskan apa yang gagal dan tindakan berikutnya;
- pertahankan input pengguna;
- sediakan `Coba lagi` jika operasinya aman diulang;
- detail teknis dicatat melalui mekanisme logging lokal saat pengembangan, bukan ditampilkan kepada pengguna.

Contoh:

- `Catatan belum berhasil disimpan. Data yang kamu isi masih ada, silakan coba lagi.`
- `Riwayat belum dapat dibuka. Coba muat ulang.`
- `Ruang penyimpanan perangkat mungkin penuh. Kosongkan ruang lalu coba lagi.`

### Success

- tampilkan snackbar untuk operasi biasa;
- kembali ke layar sebelumnya setelah penyimpanan berhasil;
- perubahan daftar dan total harus langsung terlihat.

## 8. Aksesibilitas dan Responsivitas

- Kontras teks normal minimal 4,5:1.
- Target sentuh minimal 48 × 48 dp.
- Semua tombol ikon memiliki tooltip dan semantic label.
- Urutan pembacaan screen reader mengikuti urutan visual.
- Nominal dibacakan sebagai Rupiah, bukan rangkaian angka.
- Durasi dibacakan lengkap, misalnya `dua jam delapan menit`.
- Jangan menyampaikan status hanya melalui warna.
- Mendukung text scale sekurangnya 200 persen tanpa kehilangan tindakan utama.
- Saat keyboard terbuka, field aktif dan tombol simpan tetap dapat dijangkau.
- Lebar konten maksimum 720 dp pada tablet; konten dipusatkan agar baris tidak terlalu panjang.
- Pada lebar 600 dp atau lebih, form waktu dapat menggunakan dua kolom. Pada ponsel tetap satu alur vertikal.
- Orientasi potret menjadi prioritas, tetapi lanskap tidak boleh overflow.
- Animasi mengikuti pengaturan reduce motion perangkat.

## 9. Struktur Proyek Flutter

Gunakan struktur feature-first dengan pemisahan domain, application, data, dan presentation. Jangan membuat folder berdasarkan jenis global seperti satu folder `screens` untuk seluruh aplikasi.

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── bootstrap.dart
│   ├── dependencies.dart
│   ├── routing/
│   │   ├── app_router.dart
│   │   └── route_names.dart
│   └── theme/
│       ├── app_colors.dart
│       ├── app_spacing.dart
│       ├── app_theme.dart
│       └── app_typography.dart
├── core/
│   ├── database/
│   │   ├── app_database.dart
│   │   ├── database_constants.dart
│   │   └── migrations/
│   │       ├── migration.dart
│   │       └── migration_v1.dart
│   ├── errors/
│   │   ├── app_exception.dart
│   │   └── app_failure.dart
│   ├── formatting/
│   │   ├── currency_formatter.dart
│   │   ├── date_time_formatter.dart
│   │   └── duration_formatter.dart
│   ├── time/
│   │   ├── app_clock.dart
│   │   └── jakarta_time.dart
│   └── widgets/
│       ├── app_empty_state.dart
│       ├── app_error_state.dart
│       ├── app_loading_indicator.dart
│       └── month_picker.dart
├── features/
│   ├── overtime/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── overtime_entry.dart
│   │   │   │   ├── overtime_segment.dart
│   │   │   │   └── overtime_summary.dart
│   │   │   ├── repositories/
│   │   │   │   └── overtime_repository.dart
│   │   │   ├── services/
│   │   │   │   └── overtime_calculator.dart
│   │   │   └── value_objects/
│   │   │       ├── money.dart
│   │   │       └── minute_range.dart
│   │   ├── application/
│   │   │   ├── models/
│   │   │   │   └── overtime_form_data.dart
│   │   │   ├── use_cases/
│   │   │   │   ├── calculate_overtime.dart
│   │   │   │   ├── delete_overtime.dart
│   │   │   │   ├── get_overtime_detail.dart
│   │   │   │   ├── save_overtime.dart
│   │   │   │   └── watch_overtime_history.dart
│   │   │   └── validators/
│   │   │       └── overtime_form_validator.dart
│   │   ├── data/
│   │   │   ├── data_sources/
│   │   │   │   └── overtime_local_data_source.dart
│   │   │   ├── mappers/
│   │   │   │   └── overtime_mapper.dart
│   │   │   ├── models/
│   │   │   │   └── overtime_row.dart
│   │   │   └── repositories/
│   │   │       └── sqlite_overtime_repository.dart
│   │   └── presentation/
│   │       ├── controllers/
│   │       │   ├── overtime_detail_controller.dart
│   │       │   ├── overtime_form_controller.dart
│   │       │   └── overtime_history_controller.dart
│   │       ├── screens/
│   │       │   ├── overtime_detail_screen.dart
│   │       │   ├── overtime_form_screen.dart
│   │       │   └── overtime_history_screen.dart
│   │       └── widgets/
│   │           ├── overtime_card.dart
│   │           ├── overtime_result_card.dart
│   │           ├── overtime_segment_tile.dart
│   │           └── time_range_fields.dart
│   ├── dashboard/
│   │   ├── application/
│   │   └── presentation/
│   ├── reports/
│   │   ├── application/
│   │   ├── data/
│   │   └── presentation/
│   └── settings/
│       ├── domain/
│       ├── application/
│       ├── data/
│       └── presentation/
└── shared/
    └── presentation/
        └── app_shell.dart
```

Struktur test mencerminkan struktur `lib`:

```text
test/
├── core/
├── features/
│   ├── overtime/
│   │   ├── domain/
│   │   ├── application/
│   │   ├── data/
│   │   └── presentation/
│   ├── reports/
│   └── settings/
├── fixtures/
└── helpers/
integration_test/
├── create_overtime_flow_test.dart
├── edit_overtime_flow_test.dart
└── monthly_report_flow_test.dart
```

Aturan penempatan:

- kode yang hanya dipakai satu fitur tetap berada di fitur tersebut;
- pindahkan ke `core` hanya bila benar-benar generik dan tidak mengenal domain lembur;
- `shared/presentation` hanya untuk komponen lintas fitur yang memiliki makna aplikasi;
- SQL hanya berada di database, migration, atau local data source;
- widget tidak boleh mengakses SQLite secara langsung;
- implementasi repository berada di data, kontraknya berada di domain;
- penyusunan dependency dilakukan di `app/dependencies.dart` sebagai composition root;
- tidak membuat folder kosong hanya demi mengikuti diagram.

## 10. Tanggung Jawab Setiap Layer

### Presentation

- merender state;
- menerima interaksi pengguna;
- memanggil controller;
- menampilkan hasil yang sudah siap pakai;
- tidak menghitung tarif;
- tidak menjalankan query SQL;
- tidak mengandung keputusan aturan bisnis.

### Application

- mengatur alur satu tindakan pengguna;
- menjalankan validasi tingkat aplikasi;
- mengoordinasikan repository dan domain service;
- mengubah hasil menjadi state presentation;
- menangani loading, success, dan failure.

### Domain

- berisi entity dan value object yang immutable;
- berisi mesin perhitungan lembur;
- mendefinisikan kontrak repository;
- bebas dari Flutter, SQLite, dan widget;
- dapat diuji menggunakan Dart murni.

### Data

- menjalankan query dan transaksi SQLite;
- memetakan row database ke entity domain;
- mengimplementasikan repository;
- menangani ekspor dan akses file;
- tidak memutuskan aturan tarif.

## 11. Pengelolaan State dan Dependency

- Gunakan Riverpod untuk state dan dependency injection.
- Provider widget hanya membaca controller atau state yang diperlukan.
- Gunakan state immutable untuk form, daftar, detail, dan rekap.
- Pisahkan state form dari entity database.
- Preview perhitungan menggunakan use case yang sama dengan proses simpan.
- Hindari provider global yang dapat diubah dari mana saja.
- Controller tidak menerima `BuildContext`.
- Navigasi, dialog, snackbar, dan focus management tetap menjadi tanggung jawab presentation.
- Repository dan clock diinjeksi agar pengujian deterministik.

State form minimal berisi:

- nilai field;
- hasil validasi per field;
- preview perhitungan;
- status penyimpanan;
- informasi tumpang tindih;
- indikator ada perubahan yang belum disimpan.

## 12. Standar Clean Code

### 12.1 Aturan umum

- Gunakan nama yang menjelaskan maksud, bukan singkatan.
- Satu fungsi menangani satu tingkat abstraksi.
- Pisahkan fungsi ketika memiliki lebih dari satu alasan untuk berubah.
- Utamakan immutable object dan `const` constructor.
- Gunakan early return untuk mengurangi nesting.
- Hindari boolean positional parameter; gunakan named parameter atau enum.
- Hindari magic number dan magic string.
- Hindari `dynamic` kecuali pada batas library yang memang memerlukannya.
- Jangan menggunakan force unwrap kecuali invariant sudah dijamin secara lokal.
- Jangan menangkap error tanpa mengubahnya menjadi failure yang bermakna.
- Jangan menyimpan `BuildContext` di controller, service, repository, atau entity.
- Jangan meletakkan business logic di widget, extension tampilan, atau mapper database.

### 12.2 Larangan komentar baris

Kode yang ditulis untuk proyek ini tidak menggunakan komentar baris atau komentar dokumentasi Dart. Maksud kode harus terlihat dari penamaan dan struktur.

Aturan praktis:

- jangan menulis komentar untuk menjelaskan fungsi yang terlalu rumit; pecah dan beri nama fungsi dengan jelas;
- jangan menyimpan TODO di source code; catat sebagai task proyek;
- keputusan arsitektur ditulis di dokumen seperti `DESIGN.md` atau ADR;
- file hasil generator dikecualikan dan tidak boleh diedit manual;
- pemeriksaan CI pada folder `lib`, `test`, dan `integration_test` harus menolak token komentar baris pada file buatan proyek.

### 12.3 Penamaan

- file dan folder: `snake_case`;
- class, enum, extension, typedef: `UpperCamelCase`;
- variable, function, parameter, provider: `lowerCamelCase`;
- konstanta mengikuti `lowerCamelCase`, bukan huruf kapital penuh;
- implementasi repository diberi konteks penyimpanan, misalnya `SqliteOvertimeRepository`;
- use case menggunakan kata kerja, misalnya `SaveOvertime`;
- boolean diawali `is`, `has`, `can`, atau `should`;
- hindari nama generik seperti `data`, `item`, `manager`, `helper`, dan `utils` jika ada nama domain yang lebih tepat.

### 12.4 Ukuran file dan widget

- Satu file memiliki satu tanggung jawab utama.
- Screen menyusun bagian besar, sedangkan bagian yang memiliki state, layout, atau pengujian sendiri menjadi widget terpisah.
- Jangan memecah widget hanya untuk mengurangi jumlah baris bila hasilnya membuat alur sulit dibaca.
- Method `build` harus mudah dipindai dan tidak melakukan transformasi data kompleks.
- Gunakan widget private untuk bagian yang benar-benar lokal dan file terpisah untuk komponen yang digunakan ulang.

### 12.5 Model dan mapping

- Entity domain tidak mengetahui bentuk tabel SQLite.
- Model row database hanya berada di data layer.
- Mapper melakukan konversi eksplisit; jangan meneruskan `Map<String, Object?>` ke application atau presentation.
- Uang disimpan dan dihitung sebagai integer Rupiah atau numerator integer sesuai PRD.
- Durasi aturan dihitung dalam menit integer.
- Waktu penyimpanan menggunakan epoch UTC dan dikonversi melalui service zona waktu yang terpusat.
- Nama hari selalu diturunkan dari tanggal dan tidak disimpan sebagai sumber kebenaran.

### 12.6 Error handling

- Exception teknis berhenti di data layer.
- Repository memetakan exception menjadi failure aplikasi.
- Controller memetakan failure menjadi pesan manusiawi.
- UI tidak menampilkan stack trace, nama exception, query, atau path database.
- Pesan error teknis untuk pengembang tersedia melalui logging debug yang tidak aktif pada build rilis.

### 12.7 SQL dan migration

- Semua perubahan skema memiliki migration berurutan.
- Migration tidak mengubah data lama secara diam-diam.
- Nama tabel dan kolom berasal dari konstanta terpusat bila dipakai di banyak query.
- Operasi menyimpan entry, segment, dan policy snapshot dilakukan dalam satu transaksi.
- Foreign key diaktifkan dan diuji.
- Query daftar memilih kolom yang diperlukan dan menggunakan index sesuai filter bulan serta urutan tanggal.
- Tidak membuat query SQL di screen, controller, atau domain service.

## 13. Format dan Konvensi Tampilan Data

| Data | Format |
|---|---|
| Tanggal lengkap | `Senin, 10 Agustus 2026` |
| Tanggal ringkas | `10 Agu 2026` |
| Jam | `17:30` |
| Lintas hari | `22:00–01:02 besok` |
| Durasi | `6 jam 3 menit` |
| Durasi tanpa jam | `33 menit` |
| Rupiah | `Rp123.750` |
| Tarif | `Rp20.000 per jam` |
| Bulan | `Agustus 2026` |

Jangan tampilkan:

- `6h 3m`;
- `IDR 123750`;
- `2026-08-10`;
- epoch time;
- nama enum atau kode internal kebijakan.

## 14. Strategi Pengujian

### Unit test

- seluruh batas waktu dan tarif pada PRD;
- formatter uang, tanggal, waktu, dan durasi;
- validator form;
- mapper row dan entity;
- setiap use case utama;
- versioning kebijakan;
- pembulatan integer.

### Widget test

- state loading, empty, error, dan success;
- form menampilkan error di field yang benar;
- preview berubah setelah waktu berubah;
- indikator `besok` muncul pada lintas tengah malam;
- waktu tidak dibayar dijelaskan;
- text scale 200 persen tidak overflow;
- semantic label tombol ikon tersedia.

### Integration test

- tambah lembur biasa;
- tambah lembur lintas tengah malam;
- ubah dan hapus catatan;
- peringatan tumpang tindih;
- ubah aturan tanpa mengubah riwayat lama;
- rekap bulanan sama dengan total detail;
- ekspor CSV;
- data tetap ada setelah aplikasi ditutup dan dibuka kembali.

### Golden test

Gunakan seperlunya untuk komponen visual penting:

- kartu ringkasan;
- kartu catatan;
- preview perhitungan;
- empty state;
- tema terang dan gelap.

Golden test tidak menggantikan widget test perilaku.

## 15. Quality Gate

Perubahan dianggap siap digabungkan jika:

- formatter Dart tidak menghasilkan perubahan;
- analyzer tidak memiliki error atau warning;
- seluruh unit, widget, dan integration test terkait lulus;
- tidak ada SQL di luar data layer;
- tidak ada business logic pada widget;
- tidak ada komentar baris pada source buatan proyek;
- semua teks pengguna menggunakan Bahasa Indonesia yang manusiawi;
- layar penting sudah diuji pada ponsel kecil, ponsel umum, dan text scale besar;
- dark mode tidak memiliki masalah kontras;
- hasil hitung cocok dengan contoh pada PRD;
- perubahan database menyertakan migration test;
- file baru ditempatkan pada fitur dan layer yang sesuai.

## 16. Urutan Implementasi UI

1. Buat theme, token, app shell, dan komponen state bersama.
2. Buat mesin hitung dan formatter sebelum form agar preview memiliki sumber data nyata.
3. Buat Tambah lembur beserta validasi dan preview.
4. Buat Detail lembur agar hasil hitung dapat diaudit.
5. Buat Riwayat dan pencarian.
6. Buat Beranda dan rekap bulan.
7. Buat Pengaturan tarif berversi.
8. Buat ekspor CSV dan seluruh state kegagalan.
9. Lakukan accessibility pass, responsive pass, dan penyelarasan microcopy.

## 17. Definition of Done Desain

Desain MVP selesai bila:

- pengguna baru dapat menambah catatan tanpa petunjuk eksternal;
- status selesai besok tidak mungkin terlewat;
- pengguna dapat menjelaskan asal total hanya dengan membaca layar detail;
- waktu yang tidak dibayar selalu terlihat dan memiliki alasan;
- tidak ada istilah teknis pada pesan pengguna;
- tindakan utama dapat dicapai dengan satu tangan pada ponsel;
- semua layar memiliki loading, empty, error, dan success state yang sesuai;
- struktur kode mengikuti batas layer dalam dokumen ini;
- source code buatan proyek tidak menggunakan komentar baris;
- implementasi visual konsisten dengan token warna, tipografi, jarak, dan bentuk yang ditetapkan.
