# PRD — Aplikasi Penghitung Lembur

## 1. Ringkasan

Aplikasi mobile offline untuk mencatat kegiatan lembur, menghitung durasi yang dibayar, memisahkan durasi berdasarkan tarif, dan menampilkan total upah lembur. Aplikasi dibuat dengan Flutter dan menyimpan seluruh data secara lokal menggunakan SQLite.

PRD ini disusun dari `pemintaan.md` dan dua foto buku catatan lembur. Kolom yang terlihat pada catatan adalah:

- tanggal;
- hari;
- kebutuhan/keterangan lembur;
- jam mulai;
- jam berakhir;
- tanda tangan pengguna.

Catatan juga menunjukkan beberapa kondisi penting: lembur dapat melewati tengah malam, waktu dicatat sampai menit, ada beberapa kegiatan pada tanggal yang sama, dan jam aktual dapat dimulai sebelum jam yang berhak dibayar.

## 2. Tujuan Produk

- Menggantikan perhitungan lembur manual yang rawan salah.
- Menyimpan riwayat kegiatan lembur secara rapi dan dapat dicari.
- Menjelaskan transparan berapa menit yang dihitung dengan tarif Rp20.000/jam, Rp25.000/jam, atau tidak dibayar.
- Menampilkan rekap durasi dan nominal per hari serta per bulan.
- Tetap dapat dipakai tanpa akun dan tanpa internet.

## 3. Pengguna Utama

Satu pengguna yang mencatat lemburnya sendiri melalui satu perangkat Android. Dukungan banyak pegawai, sinkronisasi antargawai, dan sistem persetujuan atasan tidak termasuk MVP.

## 4. Aturan Bisnis

### 4.1 Tarif bawaan MVP

| Hari sesi | Rentang waktu yang dibayar | Tarif |
|---|---:|---:|
| Senin–Jumat | 06:00–08:00 | Rp25.000/jam |
| Senin–Jumat | 17:30–23:00 | Rp20.000/jam |
| Senin–Jumat | 23:00 dan seterusnya untuk sesi yang berlanjut melewati tengah malam | Rp25.000/jam |
| Sabtu | 14:00–23:00 | Rp20.000/jam |
| Sabtu | 23:00 dan seterusnya untuk sesi yang berlanjut melewati tengah malam | Rp25.000/jam |
| Minggu | Seluruh waktu sejak mulai bekerja | Rp25.000/jam |

Interpretasi batas waktu yang dipakai MVP:

- rentang `17:30–23:00` berarti mulai pukul 17:30, tetapi tidak termasuk pukul 23:00;
- rentang `14:00–23:00` berarti mulai pukul 14:00, tetapi tidak termasuk pukul 23:00;
- tepat pukul 23:00 mulai menggunakan tarif Rp25.000/jam;
- waktu di luar rentang yang memenuhi syarat tetap disimpan sebagai waktu aktual, tetapi nilainya Rp0;
- jam 06:00–08:00 diterapkan untuk Senin–Jumat. Minggu sudah dibayar penuh Rp25.000/jam;
- hari sesi ditentukan dari tanggal mulai. Jika sesi melewati tengah malam, kelanjutan sesi tersebut tetap dihitung menurut aturan sesi malam sampai waktu selesai.

> Catatan keputusan: kalimat sumber menyebut “sampai jam 22:00” kemudian “jam 23:00 ke atas”. PRD menganggap pukul 22:00–22:59 masih termasuk tarif Rp20.000/jam karena tarif baru dimulai tepat pukul 23:00. Asumsi ini wajib dikonfirmasi sebelum aplikasi dipakai untuk pembayaran resmi.

### 4.2 Ketelitian dan pembulatan

- Durasi dihitung sampai menit, bukan dibulatkan ke jam penuh.
- Nominal segmen = `jumlah menit / 60 × tarif per jam`.
- Jumlah akhir satu sesi = `round(Σ(jumlah menit × tarif per jam) / 60)` sehingga pembulatan hanya dilakukan sekali setelah seluruh segmen dijumlahkan.
- Detik tidak digunakan; nilai waktu disimpan dengan ketelitian menit.
- Tarif dan batas jam dapat diubah melalui menu Pengaturan agar perubahan kebijakan tidak memerlukan perubahan kode.

### 4.3 Sesi melewati tengah malam

- Pengguna memasukkan tanggal mulai, jam mulai, dan jam selesai.
- Jika jam selesai lebih kecil daripada atau sama dengan jam mulai, aplikasi secara bawaan menganggap selesai pada hari berikutnya.
- Form harus menampilkan label yang jelas, misalnya `Selesai: Rabu, 00:08 (besok)`, sebelum data disimpan.
- Pengguna tetap dapat mengubah tanggal selesai secara manual untuk menghindari asumsi yang salah.
- Durasi maksimal satu sesi pada MVP adalah 24 jam. Durasi nol atau lebih dari 24 jam ditolak.

### 4.4 Waktu aktual dan waktu dibayar

Aplikasi menyimpan waktu aktual dari catatan, kemudian hanya menghitung irisan dengan rentang yang berhak dibayar. Contoh: lembur Sabtu 12:00–18:30 tetap dicatat 6 jam 30 menit, tetapi berdasarkan aturan sumber hanya 14:00–18:30 atau 4 jam 30 menit yang dibayar.

### 4.5 Beberapa sesi pada tanggal yang sama

Beberapa entri pada tanggal yang sama diperbolehkan, seperti 06:00–08:00 dan 17:30–22:00. Aplikasi harus memberi peringatan apabila waktunya saling tumpang tindih, tetapi tidak menghapus data secara otomatis.

## 5. Contoh Perhitungan

Contoh berikut menggunakan perhitungan prorata per menit dan asumsi tarif pada bagian 4.

### Senin, 17:30–23:33

- 17:30–23:00 = 330 menit × Rp20.000/60 = Rp110.000
- 23:00–23:33 = 33 menit × Rp25.000/60 = Rp13.750
- total = **Rp123.750**

### Rabu, 22:00–00:08 (hari berikutnya)

- 22:00–23:00 = 60 menit × Rp20.000/60 = Rp20.000
- 23:00–00:08 = 68 menit × Rp25.000/60 = Rp28.333,33
- total setelah pembulatan = **Rp48.333**

### Sabtu, 12:00–23:57

- 12:00–14:00 = tidak dibayar
- 14:00–23:00 = 540 menit × Rp20.000/60 = Rp180.000
- 23:00–23:57 = 57 menit × Rp25.000/60 = Rp23.750
- total = **Rp203.750**

### Minggu, 08:11–22:12

- seluruh 841 menit × Rp25.000/60 = Rp350.416,67
- total setelah pembulatan = **Rp350.417**

## 6. Ruang Lingkup MVP

### 6.1 Beranda

- Menampilkan total nominal lembur bulan berjalan.
- Menampilkan total durasi aktual dan total durasi dibayar.
- Menampilkan jumlah sesi lembur.
- Menampilkan lima entri terbaru.
- Tombol utama `Tambah Lembur`.
- Pemilih bulan dan tahun untuk melihat rekap periode lain.

### 6.2 Tambah dan ubah lembur

Field form:

- tanggal mulai, wajib;
- hari, dihitung otomatis dari tanggal dan tidak diketik manual;
- kebutuhan/keterangan lembur, wajib;
- jam mulai, wajib;
- tanggal selesai, otomatis tetapi dapat diubah;
- jam selesai, wajib;
- catatan tambahan, opsional.

Perilaku form:

- preview durasi aktual, durasi dibayar, durasi tidak dibayar, rincian tiap tarif, dan total nominal diperbarui langsung;
- tampilkan indikator `melewati tengah malam` bila sesuai;
- validasi durasi dan tumpang tindih sebelum menyimpan;
- hasil perhitungan yang disimpan harus sama dengan preview.

### 6.3 Riwayat

- Daftar entri diurutkan dari tanggal terbaru.
- Setiap item menampilkan tanggal/hari, keterangan, waktu mulai–selesai, durasi dibayar, dan nominal.
- Filter berdasarkan bulan/tahun.
- Pencarian berdasarkan keterangan.
- Aksi lihat detail, ubah, dan hapus.
- Penghapusan meminta konfirmasi.

### 6.4 Detail perhitungan

- Menampilkan waktu aktual secara lengkap, termasuk tanggal selesai.
- Menampilkan segmen perhitungan: waktu awal, waktu akhir, durasi, tarif, dan subtotal.
- Menampilkan waktu yang tidak dibayar beserta alasannya.
- Menampilkan total durasi aktual, total durasi dibayar, dan total nominal.
- Menampilkan kebijakan tarif yang digunakan saat entri disimpan.

### 6.5 Rekap bulanan

- Total sesi.
- Total durasi aktual.
- Total durasi dibayar dengan tarif Rp20.000/jam.
- Total durasi dibayar dengan tarif Rp25.000/jam.
- Total durasi tidak dibayar.
- Total nominal.
- Rincian per tanggal.

### 6.6 Pengaturan tarif

- Mengubah tarif normal dan tarif tinggi.
- Mengubah batas mulai lembur hari kerja, Sabtu, waktu pagi, dan waktu tarif tinggi.
- Memilih metode pembulatan. MVP menyediakan `prorata per menit`; opsi lain dapat ditambahkan kemudian.
- Tombol `Kembalikan aturan bawaan` dengan konfirmasi.
- Perubahan aturan hanya berlaku untuk perhitungan baru atau entri yang sengaja dihitung ulang. Riwayat lama tidak boleh berubah diam-diam.

### 6.7 Ekspor dan pencadangan

- Ekspor rekap periode ke CSV agar dapat dibuka di aplikasi spreadsheet.
- Ekspor harus berisi data asli dan hasil hitung: tanggal mulai/selesai, hari, keterangan, jam, durasi, nominal per tarif, dan total.
- Berbagi file menggunakan menu berbagi bawaan perangkat.

## 7. Di Luar Ruang Lingkup MVP

- Login dan akun online.
- Sinkronisasi cloud atau antargawai.
- Dashboard web/admin.
- Penggajian banyak pegawai.
- Persetujuan atasan dan notifikasi.
- Lokasi/GPS dan pelacakan perjalanan.
- Foto bukti kegiatan.
- Tanda tangan digital. Kolom `TTD user` pada catatan diakui, tetapi ditunda sampai kebutuhan pihak yang menandatangani dan alur persetujuannya jelas.
- Ekspor PDF dengan tampilan identik seperti buku catatan.

## 8. Alur Utama Pengguna

1. Pengguna membuka aplikasi dan melihat rekap bulan berjalan.
2. Pengguna menekan `Tambah Lembur`.
3. Pengguna memilih tanggal serta memasukkan keterangan, jam mulai, dan jam selesai.
4. Aplikasi menentukan hari, mendeteksi pergantian hari, lalu memecah waktu ke dalam segmen tarif.
5. Pengguna memeriksa preview perhitungan dan menekan `Simpan`.
6. Data masuk ke riwayat dan rekap bulan diperbarui.
7. Pengguna dapat membuka detail untuk melihat alasan setiap nominal.

## 9. Persyaratan Fungsional

| ID | Persyaratan | Prioritas |
|---|---|---|
| FR-01 | Pengguna dapat menambah, melihat, mengubah, dan menghapus entri lembur. | Wajib |
| FR-02 | Hari dihitung otomatis dari tanggal. | Wajib |
| FR-03 | Sistem mendukung sesi yang melewati tengah malam. | Wajib |
| FR-04 | Sistem membagi satu sesi menjadi segmen tarif yang sesuai. | Wajib |
| FR-05 | Sistem menghitung durasi dan nominal sampai ketelitian menit. | Wajib |
| FR-06 | Sistem menyimpan waktu aktual meskipun sebagian tidak dibayar. | Wajib |
| FR-07 | Sistem menampilkan rincian perhitungan yang dapat diaudit. | Wajib |
| FR-08 | Pengguna dapat melihat rekap bulanan. | Wajib |
| FR-09 | Pengguna dapat mengubah kebijakan tarif dan jam. | Wajib |
| FR-10 | Riwayat lama mempertahankan hasil dan kebijakan yang berlaku saat disimpan. | Wajib |
| FR-11 | Sistem memperingatkan entri dengan waktu tumpang tindih. | Wajib |
| FR-12 | Pengguna dapat mengekspor data periode ke CSV. | Sebaiknya |

## 10. Persyaratan Nonfungsional

- **Offline-first:** seluruh fitur inti dapat digunakan tanpa internet.
- **Platform awal:** Android; struktur Flutter tidak boleh menghalangi dukungan iOS di kemudian hari.
- **Bahasa dan format:** Bahasa Indonesia, zona waktu Asia/Jakarta, format tanggal `dd/MM/yyyy`, waktu 24 jam, dan mata uang Rupiah tanpa angka desimal.
- **Performa:** membuka daftar 1.000 entri dan menghitung preview terasa instan pada perangkat Android kelas menengah.
- **Keandalan:** operasi penyimpanan menggunakan transaksi database; kegagalan tidak boleh menghasilkan entri setengah tersimpan.
- **Privasi:** tidak ada data yang dikirim ke server pada MVP.
- **Aksesibilitas:** target sentuh memadai, teks dapat mengikuti skala sistem, dan informasi tarif tidak hanya dibedakan dengan warna.
- **Auditabilitas:** setiap hasil menampilkan pecahan waktu, tarif, subtotal, dan versi kebijakan yang digunakan.

## 11. Rancangan Teknis

### 11.1 Teknologi

- Flutter dan Dart.
- SQLite lokal melalui paket `sqflite`.
- `path_provider`/`path` untuk lokasi database dan file ekspor.
- Paket zona waktu (misalnya `timezone`) untuk memastikan aturan selalu dievaluasi sebagai waktu Asia/Jakarta meskipun pengaturan zona perangkat berubah.
- Pengelolaan state dipisahkan dari UI; pilihan implementasi yang disarankan adalah Riverpod.
- Perhitungan tarif ditempatkan pada service/domain layer murni agar mudah diuji tanpa widget dan tanpa database.

Arsitektur sederhana yang disarankan:

```text
Presentation (screens/widgets)
        ↓
Application (controller/use case)
        ↓
Domain (entity + overtime calculator)
        ↓
Data (SQLite repository + export)
```

### 11.2 Prinsip penyimpanan waktu

- Simpan `start_at` dan `end_at` sebagai integer epoch UTC.
- Tampilkan dan evaluasi kebijakan waktu dalam zona `Asia/Jakarta`.
- Jangan menyimpan nama hari sebagai sumber kebenaran; nama hari selalu diturunkan dari tanggal.
- Simpan total dalam menit dan Rupiah sebagai integer untuk menghindari error bilangan pecahan.

### 11.3 Skema SQLite awal

#### `overtime_entries`

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | INTEGER PK AUTOINCREMENT | ID entri |
| `start_at` | INTEGER NOT NULL | Epoch waktu mulai |
| `end_at` | INTEGER NOT NULL | Epoch waktu selesai |
| `timezone_id` | TEXT NOT NULL | Default `Asia/Jakarta` |
| `description` | TEXT NOT NULL | Kebutuhan/keterangan lembur |
| `notes` | TEXT NULL | Catatan tambahan |
| `actual_minutes` | INTEGER NOT NULL | Durasi aktual |
| `paid_minutes` | INTEGER NOT NULL | Durasi yang dibayar |
| `unpaid_minutes` | INTEGER NOT NULL | Durasi tidak dibayar |
| `total_amount` | INTEGER NOT NULL | Total Rupiah setelah pembulatan |
| `policy_id` | INTEGER NOT NULL | Kebijakan yang digunakan |
| `created_at` | INTEGER NOT NULL | Waktu dibuat |
| `updated_at` | INTEGER NOT NULL | Waktu terakhir diubah |

#### `overtime_segments`

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | INTEGER PK AUTOINCREMENT | ID segmen |
| `entry_id` | INTEGER NOT NULL | FK ke `overtime_entries`, hapus berantai |
| `segment_start_at` | INTEGER NOT NULL | Awal segmen |
| `segment_end_at` | INTEGER NOT NULL | Akhir segmen |
| `minutes` | INTEGER NOT NULL | Durasi segmen |
| `hourly_rate` | INTEGER NOT NULL | Tarif per jam; 0 jika tidak dibayar |
| `amount_numerator` | INTEGER NOT NULL | `minutes × hourly_rate`; menjaga presisi sebelum dibagi 60 |
| `reason` | TEXT NOT NULL | Nama aturan/alasan segmen |

#### `rate_policies`

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | INTEGER PK AUTOINCREMENT | ID versi kebijakan |
| `name` | TEXT NOT NULL | Nama kebijakan |
| `normal_rate` | INTEGER NOT NULL | Default 20000 |
| `high_rate` | INTEGER NOT NULL | Default 25000 |
| `weekday_morning_start` | INTEGER NOT NULL | Menit sejak 00:00; default 360 |
| `weekday_morning_end` | INTEGER NOT NULL | Default 480 |
| `weekday_evening_start` | INTEGER NOT NULL | Default 1050 |
| `saturday_start` | INTEGER NOT NULL | Default 840 |
| `high_rate_start` | INTEGER NOT NULL | Default 1380 |
| `rounding_mode` | TEXT NOT NULL | Default `nearest_rupiah` |
| `effective_from` | INTEGER NOT NULL | Mulai berlaku |
| `is_active` | INTEGER NOT NULL | 0 atau 1 |
| `created_at` | INTEGER NOT NULL | Waktu dibuat |

Kebijakan dibuat berversi. Mengubah pengaturan berarti membuat versi kebijakan baru, bukan menimpa versi lama.

### 11.4 Strategi mesin perhitungan

1. Validasi `end_at > start_at` dan durasi tidak lebih dari 24 jam.
2. Ambil kebijakan aktif.
3. Bentuk semua batas yang mungkin memengaruhi tarif: waktu mulai, waktu selesai, 06:00, 08:00, 14:00, 17:30, 23:00, dan tengah malam yang dilewati.
4. Urutkan batas dan pecah sesi menjadi interval tanpa tumpang tindih.
5. Tentukan tarif setiap interval berdasarkan hari sesi dan aturan yang berlaku.
6. Hitung menit, tarif, dan `amount_numerator` setiap interval dengan aritmetika integer.
7. Jumlahkan seluruh `amount_numerator`, bagi 60, lalu bulatkan satu kali ke Rupiah terdekat.
8. Simpan entri, snapshot segmen, total, dan `policy_id` dalam satu transaksi SQLite.

Mesin yang sama wajib digunakan oleh preview form, proses simpan, hitung ulang, dan pengujian agar hasil tidak berbeda.

## 12. Validasi dan Kondisi Tepi

- Keterangan kosong: tidak dapat disimpan.
- Waktu selesai sama dengan mulai: tidak dapat disimpan sampai pengguna memilih tanggal selesai yang benar.
- Waktu selesai lebih awal: dianggap besok dan harus terlihat jelas di preview.
- Durasi lebih dari 24 jam: ditolak dan pengguna diminta memecahnya menjadi beberapa sesi.
- Entri seluruhnya di luar jam yang dibayar: boleh disimpan setelah konfirmasi, total Rp0.
- Entri melintasi beberapa tarif: dipecah otomatis.
- Entri tumpang tindih: tampilkan peringatan berisi entri yang bentrok.
- Perubahan tarif: tidak mengubah riwayat lama kecuali pengguna memilih `Hitung ulang` dan mengonfirmasi.
- Perubahan waktu perangkat/zona waktu: nilai lokal harus tetap ditampilkan konsisten sebagai Asia/Jakarta.

## 13. Kriteria Penerimaan MVP

- Pengguna dapat menyimpan entri biasa dan entri lintas tengah malam tanpa salah tanggal.
- Contoh pada bagian 5 menghasilkan nominal yang sama persis.
- Entri Sabtu 12:00–18:30 menunjukkan 6 jam 30 menit aktual, 4 jam 30 menit dibayar, dan Rp90.000.
- Entri Minggu dihitung Rp25.000/jam sejak waktu mulai tanpa batas jam Sabtu/Senin–Jumat.
- Entri Senin–Jumat 06:00–08:00 menghasilkan 120 menit dibayar dan Rp50.000.
- Entri Senin–Jumat sebelum 17:30 tidak dibayar kecuali berada pada rentang pagi.
- Detail entri menampilkan setiap segmen dan alasan tarifnya.
- Total pada beranda sama dengan penjumlahan seluruh entri pada bulan yang dipilih.
- Menutup dan membuka kembali aplikasi tidak menghilangkan data.
- Mengubah tarif tidak mengubah total entri yang sudah tersimpan.
- Seluruh unit test mesin perhitungan dan migration test SQLite lulus.

## 14. Pengujian Minimum

Mesin perhitungan harus memiliki unit test untuk:

- batas tepat 06:00, 08:00, 14:00, 17:30, 23:00, dan 00:00;
- satu menit sebelum dan sesudah setiap batas;
- Senin–Jumat, Sabtu, dan Minggu;
- sesi normal dan sesi melewati tengah malam;
- waktu aktual sebelum jam mulai yang dibayar;
- beberapa segmen tarif dalam satu sesi;
- pembulatan nilai pecahan Rupiah;
- tanggal akhir bulan/tahun dan tahun kabisat;
- kebijakan lama tetap dipakai oleh riwayat lama;
- deteksi entri tumpang tindih.

## 15. Keputusan yang Perlu Dikonfirmasi Pemilik Produk

Sebelum implementasi dianggap final, konfirmasi empat hal berikut:

1. Apakah pukul 22:00–22:59 dibayar Rp20.000/jam seperti asumsi PRD, atau tidak dibayar?
2. Apakah kelebihan menit dihitung prorata per menit, dibulatkan per 30 menit, atau dibulatkan per jam?
3. Apakah rentang 06:00–08:00 hanya berlaku Senin–Jumat, atau juga Sabtu?
4. Apakah kolom tanda tangan perlu menjadi tanda tangan digital di aplikasi, dan siapa yang menandatangani?

Jika belum ada jawaban, implementasi MVP menggunakan asumsi pada bagian 4 dan menunda tanda tangan digital.

## 16. Tahapan Pengembangan yang Disarankan

1. Membuat fondasi Flutter, database, model, repository, dan migration.
2. Membuat mesin hitung serta unit test untuk seluruh aturan dan batas waktu.
3. Membuat form tambah/ubah dan halaman detail perhitungan.
4. Membuat beranda, riwayat, pencarian, dan rekap bulanan.
5. Membuat pengaturan tarif berversi.
6. Membuat ekspor CSV, pengujian integrasi, dan uji langsung dengan data pada foto.
