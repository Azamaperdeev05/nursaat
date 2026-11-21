class RateLimiter {
  static final RateLimiter _instance = RateLimiter._();
  factory RateLimiter() => _instance;
  RateLimiter._();

  final Map<String, DateTime> _lastCallTimes = {};
  final int _minIntervalMs = 1000; // 1 секунд

  bool canMakeCall(String key) {
    final now = DateTime.now();
    final lastCall = _lastCallTimes[key];
    
    if (lastCall == null) {
      _lastCallTimes[key] = now;
      return true;
    }

    final elapsed = now.difference(lastCall).inMilliseconds;
    if (elapsed >= _minIntervalMs) {
      _lastCallTimes[key] = now;
      return true;
    }

    return false;
  }

  int getRemainingMs(String key) {
    final now = DateTime.now();
    final lastCall = _lastCallTimes[key];
    if (lastCall == null) return 0;
    return _minIntervalMs - now.difference(lastCall).inMilliseconds;
  }
}
