enum RoundingMode {
  nearestRupiah(
    'nearest_rupiah',
    'Prorata per menit, dibulatkan ke Rupiah terdekat',
  );

  const RoundingMode(this.storageValue, this.label);

  final String storageValue;
  final String label;

  static RoundingMode fromStorageValue(String value) {
    return RoundingMode.values.firstWhere(
      (RoundingMode mode) => mode.storageValue == value,
      orElse: () => RoundingMode.nearestRupiah,
    );
  }
}
