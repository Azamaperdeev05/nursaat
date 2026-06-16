import 'package:flutter/services.dart';

class LiquidGlassService {
  static const MethodChannel _channel = MethodChannel('com.nursaat/liquid_glass');
  
  static Future<String> getPlatformVersion() async {
    final version = await _channel.invokeMethod('getPlatformVersion');
    return version ?? 'Unknown';
  }
  
  static Future<bool> isLiquidGlassAvailable() async {
    final available = await _channel.invokeMethod('isLiquidGlassAvailable');
    return available ?? false;
  }
}
