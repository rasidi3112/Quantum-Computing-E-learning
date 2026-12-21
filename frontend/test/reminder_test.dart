import 'package:elearning_qc_app/services/reminder_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const jam19 = TimeOfDay(hour: 19, minute: 0);

  test('dijadwalkan hari ini jika jamnya belum lewat', () {
    expect(ReminderService.waktuBerikutnya(jam19, DateTime(2026, 12, 23, 8)),
        DateTime(2026, 12, 23, 19));
  });

  test('dijadwalkan besok jika jamnya sudah lewat, termasuk akhir tahun', () {
    expect(ReminderService.waktuBerikutnya(jam19, DateTime(2026, 12, 23, 19)),
        DateTime(2026, 12, 24, 19));
    expect(ReminderService.waktuBerikutnya(jam19, DateTime(2026, 12, 31, 20)),
        DateTime(2027, 1, 1, 19));
  });
}
