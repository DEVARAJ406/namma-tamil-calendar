import 'dart:math' as math;

/// Pure astronomical calculations based on Jean Meeus (Astronomical Algorithms)
/// and NOAA solar position equations, using Lahiri (Chitrapaksha) Ayanamsa
/// for Drik Panchangam.
class AstronomyMath {
  static double degToRad(double deg) => deg * math.pi / 180.0;
  static double radToDeg(double rad) => rad * 180.0 / math.pi;

  static double normalizeDeg(double deg) {
    var r = deg % 360.0;
    if (r < 0) r += 360.0;
    return r;
  }

  /// Julian Day in Universal Time for a given UTC DateTime.
  static double julianDayUtc(DateTime utc) {
    var y = utc.year;
    var m = utc.month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final dayFrac = utc.day +
        (utc.hour + utc.minute / 60.0 + utc.second / 3600.0) / 24.0;
    final a = y ~/ 100;
    final b = 2 - a + (a ~/ 4);
    return (365.25 * (y + 4716)).floorToDouble() +
        (30.6001 * (m + 1)).floorToDouble() +
        dayFrac +
        b -
        1524.5;
  }

  /// Apparent tropical ecliptic longitude of the Sun in degrees [0, 360).
  static double sunApparentLongitude(double jd) {
    final t = (jd - 2451545.0) / 36525.0;
    final l0 = normalizeDeg(280.46646 + 36000.76983 * t + 0.0003032 * t * t);
    final m = normalizeDeg(357.52911 + 35999.05029 * t - 0.0001537 * t * t);
    final mRad = degToRad(m);
    final c = (1.914602 - 0.004817 * t - 0.000014 * t * t) * math.sin(mRad) +
        (0.019993 - 0.000101 * t) * math.sin(2 * mRad) +
        0.000289 * math.sin(3 * mRad);
    final trueLong = l0 + c;
    final omega = degToRad(125.04 - 1934.136 * t);
    final apparent = trueLong - 0.00569 - 0.00478 * math.sin(omega);
    return normalizeDeg(apparent);
  }

  /// Geocentric tropical ecliptic longitude of the Moon in degrees [0, 360).
  static double moonLongitude(double jd) {
    final t = (jd - 2451545.0) / 36525.0;
    final t2 = t * t;
    final t3 = t2 * t;
    final t4 = t3 * t;

    final lPrime = normalizeDeg(
      218.3164477 +
          481267.88123421 * t -
          0.0015786 * t2 +
          t3 / 538841.0 -
          t4 / 65194000.0,
    );
    final d = degToRad(
      normalizeDeg(
        297.8501921 +
            445267.1114034 * t -
            0.0018819 * t2 +
            t3 / 545868.0 -
            t4 / 113065000.0,
      ),
    );
    final m = degToRad(
      normalizeDeg(
        357.5291092 +
            35999.0502909 * t -
            0.0001536 * t2 +
            t3 / 24490000.0,
      ),
    );
    final mPrime = degToRad(
      normalizeDeg(
        134.9633964 +
            477198.8675055 * t +
            0.0087414 * t2 +
            t3 / 69699.0 -
            t4 / 14712000.0,
      ),
    );
    final f = degToRad(
      normalizeDeg(
        93.2720950 +
            483202.0175233 * t -
            0.0036539 * t2 -
            t3 / 3526000.0 +
            t4 / 863310000.0,
      ),
    );

    final e = 1.0 - 0.002516 * t - 0.0000074 * t2;
    final a1 = degToRad(normalizeDeg(119.75 + 131.849 * t));
    final a2 = degToRad(normalizeDeg(53.09 + 479264.290 * t));

    final sigmaL = 6.288774 * math.sin(mPrime) +
        1.274027 * math.sin(2 * d - mPrime) +
        0.658314 * math.sin(2 * d) +
        0.213618 * math.sin(2 * mPrime) -
        0.185116 * e * math.sin(m) -
        0.114332 * math.sin(2 * f) +
        0.058793 * math.sin(2 * d - 2 * mPrime) +
        0.057066 * e * math.sin(2 * d - m - mPrime) +
        0.053322 * math.sin(2 * d + mPrime) +
        0.045758 * e * math.sin(2 * d - m) -
        0.040923 * e * math.sin(m - mPrime) -
        0.034720 * math.sin(d) -
        0.030383 * e * math.sin(m + mPrime) +
        0.015327 * math.sin(2 * d - 2 * f) -
        0.012528 * math.sin(mPrime + 2 * f) +
        0.010980 * math.sin(mPrime - 2 * f) +
        0.010675 * math.sin(4 * d - mPrime) +
        0.010034 * math.sin(3 * mPrime) +
        0.008548 * math.sin(4 * d - 2 * mPrime) -
        0.007888 * e * math.sin(2 * d + m - mPrime) -
        0.006766 * e * math.sin(2 * d + m) -
        0.005163 * math.sin(d - mPrime) +
        0.004987 * e * math.sin(d + m) +
        0.004036 * e * math.sin(2 * d - m + mPrime) +
        0.003958 * math.sin(a1) +
        0.001962 * math.sin(degToRad(lPrime) - f) +
        0.000318 * math.sin(a2);

    return normalizeDeg(lPrime + sigmaL);
  }

  /// Lahiri (Chitrapaksha) Ayanamsa in degrees.
  static double lahiriAyanamsa(double jd) {
    final t = (jd - 2451545.0) / 36525.0;
    return 23.853056 + 1.39697128 * t + 0.0003086 * t * t;
  }

  static double siderealSunLongitude(double jd) {
    return normalizeDeg(sunApparentLongitude(jd) - lahiriAyanamsa(jd));
  }

  static double siderealMoonLongitude(double jd) {
    return normalizeDeg(moonLongitude(jd) - lahiriAyanamsa(jd));
  }

  /// Local sunrise and sunset in fractional local hours [0..24) using NOAA equations.
  static ({double sunriseHours, double sunsetHours}) sunriseSunsetHours({
    required DateTime localDate,
    required double latitude,
    required double longitude,
    required double utcOffsetHours,
  }) {
    final noonUtc = DateTime.utc(
      localDate.year,
      localDate.month,
      localDate.day,
      12,
      0,
    ).subtract(Duration(minutes: (utcOffsetHours * 60).round()));
    final jd = julianDayUtc(noonUtc);
    final t = (jd - 2451545.0) / 36525.0;

    final l0 = normalizeDeg(280.46646 + 36000.76983 * t + 0.0003032 * t * t);
    final m = normalizeDeg(357.52911 + 35999.05029 * t - 0.0001537 * t * t);
    final e = 0.016708634 - 0.000042037 * t - 0.0000001267 * t * t;
    final mRad = degToRad(m);

    final sunEqCenter = math.sin(mRad) *
            (1.914602 - t * (0.004817 + 0.000014 * t)) +
        math.sin(2 * mRad) * (0.019993 - 0.000101 * t) +
        math.sin(3 * mRad) * 0.000289;
    final sunTrueLong = l0 + sunEqCenter;
    final omega = degToRad(125.04 - 1934.136 * t);
    final sunAppLong = degToRad(sunTrueLong - 0.00569 - 0.00478 * math.sin(omega));

    final meanObliq =
        23.0 + (26.0 + (21.448 - t * (46.8150 + t * (0.00059 - t * 0.001813))) / 60.0) / 60.0;
    final obliqCorr = degToRad(meanObliq + 0.00256 * math.cos(omega));

    final decl = math.asin(math.sin(obliqCorr) * math.sin(sunAppLong));
    final y = math.pow(math.tan(obliqCorr / 2.0), 2).toDouble();
    final l0Rad = degToRad(l0);

    final eqTimeMinutes = 4.0 *
        radToDeg(
          y * math.sin(2 * l0Rad) -
              2.0 * e * math.sin(mRad) +
              4.0 * e * y * math.sin(mRad) * math.cos(2 * l0Rad) -
              0.5 * y * y * math.sin(4 * l0Rad) -
              1.25 * e * e * math.sin(2 * mRad),
        );

    final latRad = degToRad(latitude);
    final zenithRad = degToRad(90.833);
    final cosHa = (math.cos(zenithRad) / (math.cos(latRad) * math.cos(decl))) -
        math.tan(latRad) * math.tan(decl);
    final clampedCosHa = cosHa.clamp(-1.0, 1.0);
    final haDeg = radToDeg(math.acos(clampedCosHa));

    final solarNoonMin = 720.0 - 4.0 * longitude - eqTimeMinutes + utcOffsetHours * 60.0;
    final sunriseMin = solarNoonMin - haDeg * 4.0;
    final sunsetMin = solarNoonMin + haDeg * 4.0;

    return (
      sunriseHours: sunriseMin / 60.0,
      sunsetHours: sunsetMin / 60.0,
    );
  }
}
