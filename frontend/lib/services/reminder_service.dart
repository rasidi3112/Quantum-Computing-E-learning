import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'local_store.dart';

class ReminderSetting {
  final bool aktif;
  final TimeOfDay waktu;
  const ReminderSetting(this.aktif, this.waktu);
}

/// Pengingat belajar harian lewat notifikasi lokal, tanpa server.
class ReminderService {
  static const _kunci = 'pengingat';
  static const _idNotifikasi = 1;
  static const waktuAwal = TimeOfDay(hour: 19, minute: 0);

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _siap = false;

  static bool get didukung =>
      !kIsWeb &&
      const [TargetPlatform.android, TargetPlatform.iOS, TargetPlatform.macOS]
          .contains(defaultTargetPlatform);

  static Future<ReminderSetting> baca() async {
    final data = await LocalStore.baca(_kunci) as Map<String, dynamic>?;
    if (data == null) return const ReminderSetting(false, waktuAwal);
    return ReminderSetting(
      data['aktif'] == true,
      TimeOfDay(hour: data['jam'], minute: data['menit']),
    );
  }

  static Future<void> _simpan(bool aktif, TimeOfDay waktu) => LocalStore.simpan(
      _kunci, {'aktif': aktif, 'jam': waktu.hour, 'menit': waktu.minute});

  static Future<void> _siapkan() async {
    if (_siap) return;
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('ic_notifikasi'),
      iOS: darwin,
      macOS: darwin,
    ));
    _siap = true;
  }

  static Future<bool> _mintaIzin() async {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return await _plugin
                .resolvePlatformSpecificImplementation<
                    AndroidFlutterLocalNotificationsPlugin>()
                ?.requestNotificationsPermission() ??
            false;
      case TargetPlatform.iOS:
        return await _plugin
                .resolvePlatformSpecificImplementation<
                    IOSFlutterLocalNotificationsPlugin>()
                ?.requestPermissions(alert: true, sound: true) ??
            false;
      case TargetPlatform.macOS:
        return await _plugin
                .resolvePlatformSpecificImplementation<
                    MacOSFlutterLocalNotificationsPlugin>()
                ?.requestPermissions(alert: true, sound: true) ??
            false;
      default:
        return false;
    }
  }

  /// Jadwalkan pengingat setiap hari. Mengembalikan false jika izin ditolak.
  static Future<bool> nyalakan(TimeOfDay waktu) async {
    await _siapkan();
    if (!await _mintaIzin()) return false;

    await _plugin.zonedSchedule(
      _idNotifikasi,
      'Waktunya belajar quantum',
      'Lanjutkan pelajaran Anda atau coba satu circuit di simulator.',
      // Jam lokal dikonversi ke UTC agar tidak perlu basis data zona waktu
      tz.TZDateTime.from(waktuBerikutnya(waktu, DateTime.now()), tz.UTC),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'pengingat_belajar',
          'Pengingat belajar',
          channelDescription: 'Pengingat harian untuk melanjutkan kursus',
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
    await _simpan(true, waktu);
    return true;
  }

  static Future<void> matikan() async {
    final setelan = await baca();
    if (didukung) {
      await _siapkan();
      await _plugin.cancel(_idNotifikasi);
    }
    await _simpan(false, setelan.waktu);
  }

  @visibleForTesting
  static DateTime waktuBerikutnya(TimeOfDay waktu, DateTime sekarang) {
    final hariIni = DateTime(
        sekarang.year, sekarang.month, sekarang.day, waktu.hour, waktu.minute);
    return hariIni.isAfter(sekarang)
        ? hariIni
        : DateTime(sekarang.year, sekarang.month, sekarang.day + 1, waktu.hour,
            waktu.minute);
  }
}
