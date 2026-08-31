# JamPlus

Aplikasi mobile offline untuk mencatat kegiatan lembur, menghitung durasi yang dibayar, memisahkan durasi berdasarkan tarif, dan menampilkan total upah lembur. Dibangun dengan Flutter dan SQLite lokal (`sqflite`).

Aturan bisnis, arsitektur, dan desain aplikasi didokumentasikan lengkap di [`PRD.md`](PRD.md) dan [`DESIGN.md`](DESIGN.md).

## Menjalankan proyek

```bash
flutter pub get
flutter run
```

## Menjalankan pengujian

```bash
flutter analyze
flutter test
```

## Struktur proyek

Kode mengikuti struktur feature-first dengan pemisahan `domain`, `application`, `data`, dan `presentation` per fitur, sebagaimana dijelaskan di bagian 9 `DESIGN.md`:

```text
lib/
├── app/            # Composition root, routing, theme
├── core/           # Utilitas lintas fitur (database, waktu, formatting, widget bersama)
├── features/
│   ├── overtime/   # Mesin hitung lembur, form, riwayat, detail
│   ├── dashboard/  # Ringkasan Beranda
│   ├── reports/    # Rekap bulanan dan ekspor CSV
│   └── settings/   # Kebijakan tarif berversi
└── shared/         # Komponen lintas fitur (app shell)
```

Mesin perhitungan lembur (`OvertimeCalculator`) adalah Dart murni tanpa dependensi Flutter/SQLite, diuji lengkap terhadap seluruh contoh dan kriteria penerimaan pada `PRD.md` di `test/features/overtime/domain/overtime_calculator_test.dart`.

## Continuous Integration

Setiap push dan pull request otomatis diperiksa oleh GitHub Actions (`.github/workflows/build-apk.yml`): `dart format`, `flutter analyze`, `flutter test`, lalu `flutter build apk --release`. APK hasil build dapat diunduh dari tab **Actions** pada setiap run, di bagian **Artifacts** (`jamplus-release-apk`).

APK ini masih ditandatangani dengan debug key bawaan Flutter (belum ada keystore rilis), jadi cocok untuk pengujian internal tetapi belum siap diunggah ke Play Store.

## Pengembang

Dikembangkan oleh **Ahmad Affandi Sikumbang**.
