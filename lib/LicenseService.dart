import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LicenseService {
  // 1. Get a unique string for this specific PC
  Future<String> getMachineId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if (Platform.isWindows) {
      WindowsDeviceInfo windowsInfo = await deviceInfo.windowsInfo;
      return windowsInfo.deviceId; // Unique Windows ID
    } else {
      LinuxDeviceInfo linuxInfo = await deviceInfo.linuxInfo;
      return linuxInfo.machineId ?? "linux_default";
    }
  }

  // Check this in your main.dart or a splash screen
  Future<bool> isActivated() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedKey = prefs.getString('license_key');

    if (savedKey == null) return false;

    // Re-verify against current hardware ID
    String currentId = await getMachineId();
    String expected = generateKey(currentId); // Use same logic as generator

    return savedKey == expected;
  }

  // 2. The secret formula (Only you know the 'salt')
  String generateKey(String machineId) {
    String cleanId = machineId
        .toLowerCase()
        .replaceAll(RegExp(r'[\s-]'), '')
        .replaceAll(RegExp(r'[{}]'), '');
    print("Clean ID: $cleanId");
    String salt = "MY_SECRET_EYE_CLINIC_2024";
    var bytes = utf8.encode(cleanId + salt);
    var hash = sha256.convert(bytes);
    print("Hash: $hash");
    return hash.toString().substring(0, 12).toUpperCase();
  }
}
