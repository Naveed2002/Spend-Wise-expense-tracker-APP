extension ListDoubleExtension on Iterable<double> {
  double get sum => fold(0, (a, b) => a + b);
}

extension MapDoubleExtension on Map<String, double> {
  double get sum => values.fold(0, (a, b) => a + b);
}
