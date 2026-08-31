class Money {
  const Money(this.amountRupiah)
    : assert(amountRupiah >= 0, 'Nominal tidak boleh negatif');

  final int amountRupiah;

  static const Money zero = Money(0);

  Money operator +(Money other) {
    return Money(amountRupiah + other.amountRupiah);
  }

  bool get isZero => amountRupiah == 0;

  @override
  bool operator ==(Object other) {
    return other is Money && other.amountRupiah == amountRupiah;
  }

  @override
  int get hashCode => amountRupiah.hashCode;

  @override
  String toString() {
    return 'Money($amountRupiah)';
  }
}
