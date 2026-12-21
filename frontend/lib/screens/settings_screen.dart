import 'package:flutter/material.dart';
import '../services/reminder_service.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_notification.dart';
import '../widgets/state_view.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _aktif = false;
  TimeOfDay _waktu = ReminderService.waktuAwal;
  bool _memproses = true;

  @override
  void initState() {
    super.initState();
    ReminderService.baca().then((setelan) {
      if (!mounted) return;
      setState(() {
        _aktif = setelan.aktif;
        _waktu = setelan.waktu;
        _memproses = false;
      });
    });
  }

  Future<void> _terapkan(bool aktif, TimeOfDay waktu) async {
    setState(() => _memproses = true);
    var berhasil = true;
    try {
      if (aktif) {
        berhasil = await ReminderService.nyalakan(waktu);
      } else {
        await ReminderService.matikan();
      }
    } catch (e) {
      debugPrint('PENGINGAT ERROR: $e');
      berhasil = false;
    }
    if (!mounted) return;
    setState(() {
      _memproses = false;
      if (berhasil) {
        _aktif = aktif;
        _waktu = waktu;
      }
    });
    if (!berhasil) {
      CustomNotification.show(
          context, 'Izinkan notifikasi di pengaturan perangkat terlebih dahulu',
          isError: true);
    }
  }

  Future<void> _pilihWaktu() async {
    final waktu = await showTimePicker(context: context, initialTime: _waktu);
    if (waktu != null) await _terapkan(true, waktu);
  }

  @override
  Widget build(BuildContext context) {
    final didukung = ReminderService.didukung;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pengaturan'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Pengingat belajar',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(didukung
                        ? 'Notifikasi setiap hari pada jam pilihan Anda'
                        : 'Tidak tersedia di perangkat ini'),
                    activeColor: AppColors.primary,
                    value: _aktif,
                    onChanged: !didukung || _memproses
                        ? null
                        : (nilai) => _terapkan(nilai, _waktu),
                  ),
                  if (_aktif)
                    ListTile(
                      title: const Text('Jam pengingat'),
                      trailing: Text(
                        MaterialLocalizations.of(context).formatTimeOfDay(
                            _waktu,
                            alwaysUse24HourFormat: true),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      onTap: _memproses ? null : _pilihWaktu,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
