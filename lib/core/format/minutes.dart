/// A length of time in whole minutes (ENGINES §0). Display formatting lives
/// in `formatMinutes`.
extension type const Minutes(int value) {
  const new hm(int hours, int minutes) : this(hours * 60 + minutes);

  int get hours => value ~/ 60;

  int get remainder => value.remainder(60);

  Minutes operator +(Minutes other) => Minutes(value + other.value);

  Minutes operator -(Minutes other) => Minutes(value - other.value);
}
