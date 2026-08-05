class PerformanceMetric {
  final String metricName;
  final double valueMs;
  final DateTime timestamp;

  PerformanceMetric({
    required this.metricName,
    required this.valueMs,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class PerformanceProfilerService {
  final List<PerformanceMetric> _metrics = [];

  void recordMetric(String name, double valueMs) {
    _metrics.add(PerformanceMetric(metricName: name, valueMs: valueMs));
  }

  double getAverageMetricMs(String name) {
    final filtered = _metrics.where((m) => m.metricName == name).toList();
    if (filtered.isEmpty) return 0.0;
    final total = filtered.fold<double>(0.0, (sum, m) => sum + m.valueMs);
    return total / filtered.length;
  }

  int get totalRecordedMetrics => _metrics.length;
}
