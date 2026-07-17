class DistanceUtils {
  static const double _kmToMi = 0.621371;

  static double toDisplayValue(double km, String unit) {
    return unit == 'mi' ? km * _kmToMi : km;
  }

  static String format(double km, String unit) {
    final value = toDisplayValue(km, unit);
    final label = unit == 'mi' ? 'mi' : 'km';
    return '${value.toStringAsFixed(1)} $label';
  }
}