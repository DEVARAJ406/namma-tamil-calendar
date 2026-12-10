import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../core/constants/tamil_constants.dart';
import '../core/utils/date_formatters.dart';
import '../models/calendar_day.dart';
import '../models/city_location.dart';
import '../models/festival_event.dart';
import '../models/panchangam_info.dart';

class ShareExportService {
  ShareExportService._();
  static final ShareExportService instance = ShareExportService._();

  Future<void> shareDailyPanchangamText({
    required DateTime date,
    required TamilDateInfo tamilDate,
    required PanchangamInfo panchangam,
    required CityLocation city,
    required List<FestivalEvent> dayEvents,
    required bool isTamil,
  }) async {
    final buffer = StringBuffer();
    if (isTamil) {
      buffer.writeln('நம்ம தமிழ் காலண்டர் — ${DateFormatters.formatGregorianLong(date, true)}');
      buffer.writeln(
          'தமிழ் தேதி: ${tamilDate.tamilYearTa} வருடம், ${tamilDate.tamilMonthTa} ${tamilDate.tamilDay} (திருவள்ளுவர் ஆண்டு ${tamilDate.thiruvalluvarYear})');
      buffer.writeln('நகரம்: ${city.nameTa}');
      buffer.writeln('சூரிய உதயம் / அஸ்தமனம்: ${panchangam.sunrise} / ${panchangam.sunset}');
      buffer.writeln('திதி: ${panchangam.pakshaTa} ${panchangam.tithiTa} (${panchangam.tithiEndTime})');
      buffer.writeln('நட்சத்திரம்: ${panchangam.nakshatramTa} (${panchangam.nakshatramEndTime})');
      buffer.writeln('யோகம்: ${panchangam.yogamTa} | கரணம்: ${panchangam.karanamTa}');
      buffer.writeln('நல்ல நேரம்: காலை ${panchangam.nallaNeramMorning} | மாலை ${panchangam.nallaNeramEvening}');
      buffer.writeln('இராகு: ${panchangam.rahuKalam} | எமகண்டம்: ${panchangam.yamagandam} | குளிகை: ${panchangam.kuligai}');
      if (dayEvents.isNotEmpty) {
        buffer.writeln('விழாக்கள்: ${dayEvents.map((e) => e.nameTa).join(", ")}');
      }
    } else {
      buffer.writeln('Namma Tamil Calendar — ${DateFormatters.formatGregorianLong(date, false)}');
      buffer.writeln(
          'Tamil Date: ${tamilDate.tamilYearEn} Year, ${tamilDate.tamilMonthEn} ${tamilDate.tamilDay} (Thiruvalluvar ${tamilDate.thiruvalluvarYear})');
      buffer.writeln('City: ${city.nameEn}');
      buffer.writeln('Sunrise / Sunset: ${panchangam.sunrise} / ${panchangam.sunset}');
      buffer.writeln('Tithi: ${panchangam.pakshaEn} ${panchangam.tithiEn} (${panchangam.tithiEndTime})');
      buffer.writeln('Nakshatram: ${panchangam.nakshatramEn} (${panchangam.nakshatramEndTime})');
      buffer.writeln('Yogam: ${panchangam.yogamEn} | Karanam: ${panchangam.karanamEn}');
      buffer.writeln('Nalla Neram: ${panchangam.nallaNeramMorning} | ${panchangam.nallaNeramEvening}');
      buffer.writeln('Rahu: ${panchangam.rahuKalam} | Yamagandam: ${panchangam.yamagandam} | Kuligai: ${panchangam.kuligai}');
      if (dayEvents.isNotEmpty) {
        buffer.writeln('Events: ${dayEvents.map((e) => e.nameEn).join(", ")}');
      }
    }
    await Share.share(buffer.toString());
  }

  Future<void> exportMonthlyCalendarPdf({
    required int year,
    required int month,
    required List<CalendarDay> days,
    required List<FestivalEvent> monthEvents,
    required CityLocation city,
  }) async {
    final doc = pw.Document();
    final monthNameEn = TamilConstants.gregorianMonthsEn[month - 1];
    final firstTamil = days.first.tamilDate.tamilMonthEn;
    final lastTamil = days.last.tamilDate.tamilMonthEn;
    final tamilSpan = firstTamil == lastTamil
        ? firstTamil
        : '$firstTamil - $lastTamil';

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Namma Tamil Calendar - $monthNameEn $year',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text('$tamilSpan (${city.nameEn})'),
              ],
            ),
          ),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headers: ['Date', 'Day', 'Tamil Date', 'Special Moon / Notes'],
            data: days.map((d) {
              final iso = DateFormatters.toIsoDate(d.gregorianDate);
              final notes = <String>[];
              if (d.isAmavasai) notes.add('Amavasai');
              if (d.isPournami) notes.add('Pournami');
              if (d.isPradosham) notes.add('Pradosham');
              if (d.isEkadashi) notes.add('Ekadashi');
              final dayEvs = monthEvents
                  .where((e) => e.dateIso == iso)
                  .map((e) => e.nameEn)
                  .toList();
              notes.addAll(dayEvs);
              return [
                iso,
                TamilConstants.weekdaysShortEn[d.gregorianDate.weekday % 7],
                '${d.tamilDate.tamilMonthEn} ${d.tamilDate.tamilDay}',
                notes.join(', '),
              ];
            }).toList(),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Generated by Namma Tamil Calendar (Drik Panchangam - Lahiri Ayanamsa)',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: 'Namma_Tamil_Calendar_${monthNameEn}_$year.pdf',
    );
  }
}
