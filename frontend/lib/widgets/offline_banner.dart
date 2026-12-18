import 'package:flutter/material.dart';
import '../services/offline_service.dart';

/// Pemberitahuan bahwa layar menampilkan data tersimpan.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: OfflineService.sedangOffline,
      builder: (context, offline, _) {
        if (!offline) return const SizedBox.shrink();
        return Container(
          width: double.infinity,
          color: const Color(0xFFFEF3C7),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: const [
              Icon(Icons.cloud_off_rounded, size: 18, color: Color(0xFF92400E)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Mode offline. Menampilkan data yang tersimpan.',
                  style: TextStyle(color: Color(0xFF92400E), fontSize: 13),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
