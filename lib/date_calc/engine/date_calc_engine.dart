import 'dart:math' as math;
import '../models/date_calc_models.dart';

// --- Pure Date & Calendar Calculation Engine ---
class DateCalcEngine {
  static String get todayIso {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static String get todayHeaderBadge {
    final now = DateTime.now();
    final w = weekdayShort(now).toUpperCase();
    final dd = now.day.toString().padLeft(2, '0');
    final m = monthsShort[now.month - 1].toUpperCase();
    final yyyy = now.year;
    return '$w · $dd $m $yyyy · IST';
  }

  static const List<String> monthsFull = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static const List<String> monthsShort = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String weekdayFull(DateTime d) {
    switch (d.weekday) {
      case DateTime.monday:
        return 'Monday';
      case DateTime.tuesday:
        return 'Tuesday';
      case DateTime.wednesday:
        return 'Wednesday';
      case DateTime.thursday:
        return 'Thursday';
      case DateTime.friday:
        return 'Friday';
      case DateTime.saturday:
        return 'Saturday';
      case DateTime.sunday:
      default:
        return 'Sunday';
    }
  }

  static String weekdayShort(DateTime d) {
    switch (d.weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
      default:
        return 'Sun';
    }
  }

  static const List<TimeZoneSpec> timeZoneOffsets = [
    TimeZoneSpec(id: 'IST', label: 'IST', offsetMinutes: 330),
    TimeZoneSpec(id: 'UTC', label: 'UTC', offsetMinutes: 0),
    TimeZoneSpec(id: 'EST', label: 'EST', offsetMinutes: -300),
    TimeZoneSpec(id: 'PST', label: 'PST', offsetMinutes: -480),
    TimeZoneSpec(id: 'JST', label: 'JST', offsetMinutes: 540),
  ];

  static const List<OffsetPreset> quickPresets = [
    OffsetPreset(label: '+1W', weeks: 1),
    OffsetPreset(label: '+2W', weeks: 2),
    OffsetPreset(label: '+11W', weeks: 11),
    OffsetPreset(label: '+30D', days: 30),
    OffsetPreset(label: '+90D', days: 90),
    OffsetPreset(label: '+1M', months: 1),
    OffsetPreset(label: '+1Y', years: 1),
  ];

  static const Map<String, HolidayPackData> holidayPacks = {
    'india': HolidayPackData(
      label: 'India 26/27',
      items: [
        HolidayItem(id: 'in-1', date: '2026-12-25', name: 'Christmas Day', region: 'India', enabled: true),
        HolidayItem(id: 'in-2', date: '2027-01-01', name: "New Year's Day", region: 'India', enabled: true),
        HolidayItem(id: 'in-3', date: '2027-01-26', name: 'Republic Day', region: 'India', enabled: true),
        HolidayItem(id: 'in-4', date: '2027-03-24', name: 'Holi', region: 'India', enabled: true),
        HolidayItem(id: 'in-5', date: '2027-08-15', name: 'Independence Day', region: 'India', enabled: true),
        HolidayItem(id: 'in-6', date: '2027-10-02', name: 'Gandhi Jayanti', region: 'India', enabled: true),
      ],
    ),
    'us': HolidayPackData(
      label: 'US Federal',
      items: [
        HolidayItem(id: 'us-1', date: '2026-12-25', name: 'Christmas Day', region: 'US', enabled: true),
        HolidayItem(id: 'us-2', date: '2027-01-01', name: "New Year's Day", region: 'US', enabled: true),
        HolidayItem(id: 'us-3', date: '2027-01-18', name: 'MLK Jr. Day', region: 'US', enabled: true),
        HolidayItem(id: 'us-4', date: '2027-02-15', name: "Presidents' Day", region: 'US', enabled: true),
        HolidayItem(id: 'us-5', date: '2027-05-31', name: 'Memorial Day', region: 'US', enabled: true),
        HolidayItem(id: 'us-6', date: '2027-07-05', name: 'Independence Day (Obs.)', region: 'US', enabled: true),
      ],
    ),
    'uk': HolidayPackData(
      label: 'UK Bank',
      items: [
        HolidayItem(id: 'uk-1', date: '2026-12-25', name: 'Christmas Day', region: 'UK', enabled: true),
        HolidayItem(id: 'uk-2', date: '2026-12-28', name: 'Boxing Day (Sub)', region: 'UK', enabled: true),
        HolidayItem(id: 'uk-3', date: '2027-01-01', name: "New Year's Day", region: 'UK', enabled: true),
        HolidayItem(id: 'uk-4', date: '2027-03-26', name: 'Good Friday', region: 'UK', enabled: true),
        HolidayItem(id: 'uk-5', date: '2027-03-29', name: 'Easter Monday', region: 'UK', enabled: true),
        HolidayItem(id: 'uk-6', date: '2027-05-03', name: 'Early May Bank Holiday', region: 'UK', enabled: true),
      ],
    ),
    'sprint': HolidayPackData(
      label: 'Sprint Blackout',
      items: [
        HolidayItem(id: 'sp-1', date: '2026-12-18', name: 'Code Freeze Window', region: 'Sprint', enabled: true),
        HolidayItem(id: 'sp-2', date: '2026-12-24', name: 'Year-End Release Freeze', region: 'Sprint', enabled: true),
        HolidayItem(id: 'sp-3', date: '2026-12-25', name: 'Holiday Blackout', region: 'Sprint', enabled: true),
        HolidayItem(id: 'sp-4', date: '2027-01-01', name: 'New Year Freeze', region: 'Sprint', enabled: true),
      ],
    ),
  };

  static const Map<String, MilestoneTemplateData> milestoneTemplates = {
    'sprint': MilestoneTemplateData(
      label: '2-Wk Sprint',
      items: [
        MilestoneItem(id: 't-sp-1', title: 'Sprint Kickoff & Grooming', offsetDays: 1, completed: false),
        MilestoneItem(id: 't-sp-2', title: 'Core Build & PRs', offsetDays: 6, completed: false),
        MilestoneItem(id: 't-sp-3', title: 'QA Regression & Demo', offsetDays: 9, completed: false),
        MilestoneItem(id: 't-sp-4', title: 'Sprint Release & Retro', offsetDays: 10, completed: false),
      ],
    ),
    'plan306090': MilestoneTemplateData(
      label: '30-60-90 Plan',
      items: [
        MilestoneItem(id: 't-90-1', title: '30-Day Audit & Onboarding', offsetDays: 30, completed: false),
        MilestoneItem(id: 't-90-2', title: '60-Day Process Rollout', offsetDays: 60, completed: false),
        MilestoneItem(id: 't-90-3', title: '90-Day KPI Review', offsetDays: 90, completed: false),
      ],
    ),
    'launch': MilestoneTemplateData(
      label: 'Launch Checklist',
      items: [
        MilestoneItem(id: 't-ln-1', title: 'Asset & Copy Lock', offsetDays: 3, completed: false),
        MilestoneItem(id: 't-ln-2', title: 'Beta & Staging Sign-off', offsetDays: 7, completed: false),
        MilestoneItem(id: 't-ln-3', title: 'Public Go-Live', offsetDays: 10, completed: false),
        MilestoneItem(id: 't-ln-4', title: 'Post-Launch Metrics Check', offsetDays: 14, completed: false),
      ],
    ),
  };

  static const Map<String, int> _monthMap = {
    'jan': 1, 'january': 1,
    'feb': 2, 'february': 2,
    'mar': 3, 'march': 3,
    'apr': 4, 'april': 4,
    'may': 5,
    'jun': 6, 'june': 6,
    'jul': 7, 'july': 7,
    'aug': 8, 'august': 8,
    'sep': 9, 'sept': 9, 'september': 9,
    'oct': 10, 'october': 10,
    'nov': 11, 'november': 11,
    'dec': 12, 'december': 12,
  };

  static String ordinalSuffix(int day) {
    if (day > 3 && day < 21) return 'th';
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime parseIsoDate(String? isoStr) {
    if (isoStr == null || isoStr.isEmpty) return DateTime(2026, 12, 2);
    final parts = isoStr.split('-');
    if (parts.length != 3) return DateTime(2026, 12, 2);
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return DateTime(2026, 12, 2);
    return DateTime(y, m, d);
  }

  static String toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String shiftIsoDateByDays(String isoStr, int deltaDays) {
    final d = parseIsoDate(isoStr);
    return toIsoDate(DateTime(d.year, d.month, d.day + deltaDays));
  }

  static String formatDateByPref(String isoStr, DateDisplayFormat format) {
    final d = parseIsoDate(isoStr);
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    final year = d.year.toString();
    switch (format) {
      case DateDisplayFormat.mdy:
        return '$month-$day-$year';
      case DateDisplayFormat.ymd:
        return '$year-$month-$day';
      case DateDisplayFormat.dmy:
        return '$day-$month-$year';
    }
  }

  static String formatLongDateWithOrdinal(DateTime date) {
    final month = monthsFull[date.month - 1];
    final day = date.day;
    final year = date.year;
    return '$month $day${ordinalSuffix(day)}, $year';
  }

  static String formatShortSummaryDate(DateTime date) {
    return '${weekdayShort(date)}, ${monthsShort[date.month - 1]} ${date.day}, ${date.year}';
  }

  static bool checkLeapYear(int year) => (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);

  static DateMetadata getDateMetadata(DateTime date) {
    final utcDate = DateTime.utc(date.year, date.month, date.day);
    final dayNum = utcDate.weekday;
    final thursday = utcDate.add(Duration(days: 4 - dayNum));
    final yearStart = DateTime.utc(thursday.year, 1, 1);
    final isoWeekNum = ((thursday.difference(yearStart).inDays + 1) / 7).ceil();

    final startOfYear = DateTime(date.year, 1, 1);
    final dayOfYearNum = dateOnly(date).difference(startOfYear).inDays + 1;
    final leap = checkLeapYear(date.year);
    final totalDaysInYear = leap ? 366 : 365;
    final quarter = ((date.month - 1) ~/ 3) + 1;

    return DateMetadata(
      isoWeek: 'W${isoWeekNum.toString().padLeft(2, '0')}',
      dayOfYear: '$dayOfYearNum/$totalDaysInYear',
      quarter: 'Q$quarter',
      isLeapYear: leap,
    );
  }

  static DateTime getNextWeekdayDate(DateTime date, int targetWeekday) {
    final d = dateOnly(date);
    var diff = (targetWeekday - d.weekday + 7) % 7;
    if (diff == 0) diff = 7;
    return DateTime(d.year, d.month, d.day + diff);
  }

  static DateTime getLastWeekdayOfMonth(DateTime date, int targetWeekday) {
    final lastDay = DateTime(date.year, date.month + 1, 0);
    final offset = (lastDay.weekday - targetWeekday + 7) % 7;
    return DateTime(lastDay.year, lastDay.month, lastDay.day - offset);
  }

  static DateTime getMonthEndDate(DateTime date) {
    return DateTime(date.year, date.month + 1, 0);
  }

  static Map<int, int> countSpecificWeekdaysBetween(
    DateTime startDate,
    DateTime endDate, {
    bool inclusive = false,
    List<int> targetWeekdays = const [DateTime.monday, DateTime.friday, DateTime.saturday, DateTime.sunday],
  }) {
    final start = dateOnly(startDate);
    final end = dateOnly(endDate);
    final minDate = end.isAfter(start) || end.isAtSameMomentAs(start) ? start : end;
    final maxDate = end.isAfter(start) || end.isAtSameMomentAs(start) ? end : start;

    final counts = <int, int>{};
    for (final w in targetWeekdays) {
      counts[w] = 0;
    }

    var cursor = minDate;
    while (inclusive ? !cursor.isAfter(maxDate) : cursor.isBefore(maxDate)) {
      if (counts.containsKey(cursor.weekday)) {
        counts[cursor.weekday] = (counts[cursor.weekday] ?? 0) + 1;
      }
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }
    return counts;
  }

  static String formatConvertedClock(int baseMinutesFromMidnightIST, int targetOffsetMin) {
    const istOffsetMin = 330;
    final diffFromIST = targetOffsetMin - istOffsetMin;
    var total = baseMinutesFromMidnightIST + diffFromIST;
    var dayShift = 0;
    while (total < 0) {
      total += 1440;
      dayShift -= 1;
    }
    while (total >= 1440) {
      total -= 1440;
      dayShift += 1;
    }
    final hh = (total ~/ 60).toString().padLeft(2, '0');
    final mm = (total % 60).toString().padLeft(2, '0');
    final shiftTag = dayShift > 0
        ? ' +${dayShift}d'
        : dayShift < 0
            ? ' ${dayShift}d'
            : '';
    return '$hh:$mm$shiftTag';
  }

  static String getZodiacSign(DateTime date) {
    final m = date.month;
    final d = date.day;
    if ((m == 1 && d >= 20) || (m == 2 && d <= 18)) return 'Aquarius';
    if ((m == 2 && d >= 19) || (m == 3 && d <= 20)) return 'Pisces';
    if ((m == 3 && d >= 21) || (m == 4 && d <= 19)) return 'Aries';
    if ((m == 4 && d >= 20) || (m == 5 && d <= 20)) return 'Taurus';
    if ((m == 5 && d >= 21) || (m == 6 && d <= 20)) return 'Gemini';
    if ((m == 6 && d >= 21) || (m == 7 && d <= 22)) return 'Cancer';
    if ((m == 7 && d >= 23) || (m == 8 && d <= 22)) return 'Leo';
    if ((m == 8 && d >= 23) || (m == 9 && d <= 22)) return 'Virgo';
    if ((m == 9 && d >= 23) || (m == 10 && d <= 22)) return 'Libra';
    if ((m == 10 && d >= 23) || (m == 11 && d <= 21)) return 'Scorpio';
    if ((m == 11 && d >= 22) || (m == 12 && d <= 21)) return 'Sagittarius';
    return 'Capricorn';
  }

  static DateTime addMonthsClamped(DateTime date, int monthsDelta) {
    final totalMonths = (date.year * 12 + (date.month - 1)) + monthsDelta;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final maxDaysInTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final clampedDay = math.min(date.day, maxDaysInTargetMonth);
    return DateTime(targetYear, targetMonth, clampedDay);
  }

  static DateTime addMonthsWithRule(DateTime date, int monthsDelta, MonthEndRule rule) {
    if (rule == MonthEndRule.overflow) {
      return DateTime(date.year, date.month + monthsDelta, date.day);
    }
    return addMonthsClamped(date, monthsDelta);
  }

  static bool isNonWorkingDay(DateTime date, WeekendRule weekendRule, Set<String> holidaySet) {
    final isWknd = weekendRule == WeekendRule.sunOnly
        ? date.weekday == DateTime.sunday
        : (date.weekday == DateTime.saturday || date.weekday == DateTime.sunday);
    if (isWknd) return true;
    if (holidaySet.contains(toIsoDate(date))) return true;
    return false;
  }

  static DateTime addBusinessDays(
    DateTime startDate,
    int businessDaysDelta,
    WeekendRule weekendRule,
    Set<String> holidaySet,
  ) {
    var result = dateOnly(startDate);
    if (businessDaysDelta == 0) return result;
    final step = businessDaysDelta > 0 ? 1 : -1;
    var remaining = businessDaysDelta.abs();
    var guard = 0;

    while (remaining > 0 && guard < 50000) {
      result = DateTime(result.year, result.month, result.day + step);
      if (!isNonWorkingDay(result, weekendRule, holidaySet)) {
        remaining--;
      }
      guard++;
    }
    return result;
  }

  static int countBusinessDaysBetween(
    DateTime startDate,
    DateTime endDate, {
    bool inclusive = false,
    WeekendRule weekendRule = WeekendRule.satSun,
    Set<String> holidaySet = const {},
  }) {
    final start = dateOnly(startDate);
    final end = dateOnly(endDate);
    final isForward = !end.isBefore(start);
    final minDate = isForward ? start : end;
    final maxDate = isForward ? end : start;

    var count = 0;
    var cursor = minDate;
    while (inclusive ? !cursor.isAfter(maxDate) : cursor.isBefore(maxDate)) {
      if (!isNonWorkingDay(cursor, weekendRule, holidaySet)) {
        count++;
      }
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }
    return count;
  }

  static CalendarDiffBreakdown getCalendarDiff(DateTime dateA, DateTime dateB, {bool inclusive = false}) {
    final d1 = dateOnly(dateA);
    final d2 = dateOnly(dateB);
    final isReverse = d2.isBefore(d1);

    final start = isReverse ? d2 : d1;
    var end = isReverse ? d1 : d2;
    if (inclusive) {
      end = DateTime(end.year, end.month, end.day + 1);
    }

    final totalDays = end.difference(start).inDays;
    final totalWeeks = totalDays ~/ 7;
    final remWeekDays = totalDays % 7;

    var years = end.year - start.year;
    var months = end.month - start.month;
    var days = end.day - start.day;

    if (days < 0) {
      months -= 1;
      final prevMonthLastDay = DateTime(end.year, end.month, 0).day;
      days += prevMonthLastDay;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }

    return CalendarDiffBreakdown(
      years: years,
      months: months,
      days: days,
      totalDays: totalDays,
      totalWeeks: totalWeeks,
      remWeekDays: remWeekDays,
      isReverse: isReverse,
    );
  }

  static AddSubComputation computeAddSub({
    required String startIso,
    required OperationType operation,
    required int years,
    required int months,
    required int weeks,
    required int days,
    required bool excludeNonWorking,
    required WeekendRule weekendRule,
    required Set<String> activeHolidaySet,
    required DateDisplayFormat dateFormat,
    required MonthEndRule monthEndRule,
  }) {
    final base = parseIsoDate(startIso);
    final sign = operation == OperationType.add ? 1 : -1;

    final totalMonthsDelta = sign * (years * 12 + months);
    final afterMonths = addMonthsWithRule(base, totalMonthsDelta, monthEndRule);
    final totalDaysOffset = sign * (weeks * 7 + days);

    final targetDate = excludeNonWorking
        ? addBusinessDays(afterMonths, totalDaysOffset, weekendRule, activeHolidaySet)
        : DateTime(afterMonths.year, afterMonths.month, afterMonths.day + totalDaysOffset);

    final calendarDiffDays = dateOnly(targetDate).difference(dateOnly(base)).inDays;
    final absCalendarDays = calendarDiffDays.abs();
    final directionWord = calendarDiffDays >= 0 ? 'after' : 'before';

    final String summaryLine;
    if (absCalendarDays == 0) {
      summaryLine = '0 days offset · Same as ${formatShortSummaryDate(base)}';
    } else if (excludeNonWorking) {
      final bizDelta = totalDaysOffset.abs();
      final bizPrefix = bizDelta > 0 ? '$bizDelta work day${bizDelta == 1 ? '' : 's'} · ' : '';
      summaryLine = '$bizPrefix$absCalendarDays cal. day${absCalendarDays == 1 ? '' : 's'} $directionWord start';
    } else {
      final rawWeeks = (absCalendarDays / 7).toStringAsFixed(1);
      final cleanWeeks = rawWeeks.endsWith('.0') ? rawWeeks.substring(0, rawWeeks.length - 2) : rawWeeks;
      final signPrefix = calendarDiffDays >= 0 ? '+' : '-';
      summaryLine = '$signPrefix$absCalendarDays days ($cleanWeeks wks) $directionWord ${formatShortSummaryDate(base)}';
    }

    final iso = toIsoDate(targetDate);
    return AddSubComputation(
      date: targetDate,
      iso: iso,
      formatted: formatLongDateWithOrdinal(targetDate),
      numericFormatted: formatDateByPref(iso, dateFormat),
      weekday: weekdayFull(targetDate),
      metadata: getDateMetadata(targetDate),
      summaryLine: summaryLine,
    );
  }

  static List<BatchStepItem> computeBatchSteps({
    required String startIso,
    required OperationType operation,
    required int stepInterval,
    required bool useWorkDays,
    required WeekendRule weekendRule,
    required Set<String> activeHolidaySet,
    required DateDisplayFormat dateFormat,
  }) {
    final safeStep = stepInterval.clamp(1, 365);
    final sign = operation == OperationType.add ? 1 : -1;
    final base = parseIsoDate(startIso);

    return [1, 2, 3, 4].map((idx) {
      final delta = sign * idx * safeStep;
      final dObj = useWorkDays
          ? addBusinessDays(base, delta, weekendRule, activeHolidaySet)
          : DateTime(base.year, base.month, base.day + delta);
      final deltaPrefix = delta >= 0 ? '+' : '';
      return BatchStepItem(
        step: idx,
        deltaLabel: '$deltaPrefix$delta${useWorkDays ? 'w' : 'd'}',
        numeric: formatDateByPref(toIsoDate(dObj), dateFormat),
        weekday: weekdayShort(dObj).toUpperCase(),
        isoWeek: getDateMetadata(dObj).isoWeek,
      );
    }).toList();
  }

  static DiffComputation computeDifference({
    required String startIso,
    required String endIso,
    required bool includeEndDate,
    required WeekendRule weekendRule,
    required Set<String> activeHolidaySet,
  }) {
    final s = parseIsoDate(startIso);
    final e = parseIsoDate(endIso);
    final breakdown = getCalendarDiff(s, e, inclusive: includeEndDate);
    final businessDays = countBusinessDaysBetween(
      s,
      e,
      inclusive: includeEndDate,
      weekendRule: weekendRule,
      holidaySet: activeHolidaySet,
    );
    final nonWorkingDays = math.max(0, breakdown.totalDays - businessDays);
    final weekdayCounts = countSpecificWeekdaysBetween(s, e, inclusive: includeEndDate);

    return DiffComputation(
      years: breakdown.years,
      months: breakdown.months,
      days: breakdown.days,
      totalDays: breakdown.totalDays,
      totalWeeks: breakdown.totalWeeks,
      remWeekDays: breakdown.remWeekDays,
      isReverse: breakdown.isReverse,
      businessDays: businessDays,
      nonWorkingDays: nonWorkingDays,
      weekdayCounts: weekdayCounts,
      endMeta: getDateMetadata(e),
    );
  }

  static AgeComputation computeAge({
    required String birthIso,
    required String asOfIso,
    required int targetAgeYears,
    required String secondBirthIso,
    required DateDisplayFormat dateFormat,
  }) {
    final dob = parseIsoDate(birthIso);
    final ref = parseIsoDate(asOfIso);
    final isFutureBirth = dateOnly(dob).isAfter(dateOnly(ref));
    final breakdown = getCalendarDiff(dob, ref, inclusive: false);

    var nextBdayYear = ref.year;
    var nextBday = DateTime(nextBdayYear, dob.month, dob.day);
    if (dob.month == 2 && dob.day == 29 && !checkLeapYear(nextBdayYear)) {
      nextBday = DateTime(nextBdayYear, 2, 28);
    }

    final refMidnight = dateOnly(ref);
    if (dateOnly(nextBday).isBefore(refMidnight)) {
      nextBdayYear += 1;
      nextBday = DateTime(nextBdayYear, dob.month, dob.day);
      if (dob.month == 2 && dob.day == 29 && !checkLeapYear(nextBdayYear)) {
        nextBday = DateTime(nextBdayYear, 2, 28);
      }
    }

    final daysUntilNextBday = dateOnly(nextBday).difference(refMidnight).inDays;
    final yearProgressPct = (((365 - daysUntilNextBday) / 365) * 100).round().clamp(0, 100);

    final safeTargetAge = targetAgeYears.clamp(1, 150);
    final milestoneDate = addMonthsClamped(dob, safeTargetAge * 12);
    final milestoneDiffDays = dateOnly(milestoneDate).difference(refMidnight).inDays;

    final dob2 = parseIsoDate(secondBirthIso);
    final gapBreakdown = getCalendarDiff(dob, dob2, inclusive: false);
    final String olderLabel;
    if (dateOnly(dob).isAtSameMomentAs(dateOnly(dob2))) {
      olderLabel = 'Same birthdate';
    } else if (dateOnly(dob).isBefore(dateOnly(dob2))) {
      olderLabel = 'Person A is older';
    } else {
      olderLabel = 'Person B is older';
    }

    return AgeComputation(
      years: breakdown.years,
      months: breakdown.months,
      days: breakdown.days,
      totalDays: breakdown.totalDays,
      totalWeeks: breakdown.totalWeeks,
      remWeekDays: breakdown.remWeekDays,
      isReverse: breakdown.isReverse,
      isFutureBirth: isFutureBirth,
      zodiac: getZodiacSign(dob),
      bornWeekday: weekdayFull(dob),
      nextBdayFormatted: formatLongDateWithOrdinal(nextBday),
      nextBdayWeekday: weekdayFull(nextBday),
      daysUntilNextBday: daysUntilNextBday,
      yearProgressPct: yearProgressPct,
      safeTargetAge: safeTargetAge,
      milestoneFormatted: formatLongDateWithOrdinal(milestoneDate),
      milestoneNumeric: formatDateByPref(toIsoDate(milestoneDate), dateFormat),
      milestoneWeekday: weekdayShort(milestoneDate),
      milestoneDiffDays: milestoneDiffDays,
      gapBreakdown: gapBreakdown,
      olderLabel: olderLabel,
    );
  }

  static List<ComputedMilestone> computeMilestones({
    required String anchorIso,
    required List<MilestoneItem> milestones,
    required bool useBusinessDays,
    required WeekendRule weekendRule,
    required Set<String> activeHolidaySet,
    required DateDisplayFormat dateFormat,
  }) {
    final base = parseIsoDate(anchorIso);
    return milestones.map((m) {
      final target = useBusinessDays
          ? addBusinessDays(base, m.offsetDays, weekendRule, activeHolidaySet)
          : DateTime(base.year, base.month, base.day + m.offsetDays);
      final iso = toIsoDate(target);
      return ComputedMilestone(
        item: m,
        targetDate: target,
        iso: iso,
        formatted: formatDateByPref(iso, dateFormat),
        weekdayShort: weekdayShort(target).toUpperCase(),
      );
    }).toList();
  }

  static List<RecurringOccurrence> computeRecurringSeries({
    required String startIso,
    required RecurringRuleType rule,
    required int count,
    required DateDisplayFormat dateFormat,
  }) {
    final start = parseIsoDate(startIso);
    final items = <RecurringOccurrence>[];

    for (var i = 0; i < count; i++) {
      final DateTime d;
      switch (rule) {
        case RecurringRuleType.weekly:
          d = DateTime(start.year, start.month, start.day + i * 7);
          break;
        case RecurringRuleType.biweekly:
          d = DateTime(start.year, start.month, start.day + i * 14);
          break;
        case RecurringRuleType.monthly:
          d = addMonthsClamped(start, i);
          break;
        case RecurringRuleType.monthEnd:
          d = DateTime(start.year, start.month + i + 1, 0);
          break;
        case RecurringRuleType.firstMonday:
          final monthBase = DateTime(start.year, start.month + i, 1);
          final offsetToMonday = monthBase.weekday == DateTime.monday
              ? 0
              : (DateTime.monday - monthBase.weekday + 7) % 7;
          d = DateTime(monthBase.year, monthBase.month, 1 + offsetToMonday);
          break;
      }

      final iso = toIsoDate(d);
      items.add(
        RecurringOccurrence(
          index: i + 1,
          iso: iso,
          dateObj: d,
          formatted: formatLongDateWithOrdinal(d),
          numeric: formatDateByPref(iso, dateFormat),
          weekday: weekdayShort(d).toUpperCase(),
          isoWeek: getDateMetadata(d).isoWeek,
        ),
      );
    }

    return items;
  }

  static String? parseDateToken(String? token, String todayIso) {
    if (token == null) return null;
    final clean = token.trim().toLowerCase();
    if (clean.isEmpty) return null;
    if (clean == 'today' || clean == 'now') return todayIso;
    if (clean == 'tomorrow') return shiftIsoDateByDays(todayIso, 1);
    if (clean == 'yesterday') return shiftIsoDateByDays(todayIso, -1);

    final isoMatch = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$').firstMatch(clean);
    if (isoMatch != null) {
      return '${isoMatch.group(1)!}-${isoMatch.group(2)!.padLeft(2, '0')}-${isoMatch.group(3)!.padLeft(2, '0')}';
    }

    final dmyMatch = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$').firstMatch(clean);
    if (dmyMatch != null) {
      return '${dmyMatch.group(3)!}-${dmyMatch.group(2)!.padLeft(2, '0')}-${dmyMatch.group(1)!.padLeft(2, '0')}';
    }

    final dMonYMatch = RegExp(r'^(\d{1,2})\s+([a-z]+)\s+(\d{4})$').firstMatch(clean);
    if (dMonYMatch != null) {
      final mNum = _monthMap[dMonYMatch.group(2)!];
      if (mNum != null) {
        return '${dMonYMatch.group(3)!}-${mNum.toString().padLeft(2, '0')}-${dMonYMatch.group(1)!.padLeft(2, '0')}';
      }
    }

    final monDYMatch = RegExp(r'^([a-z]+)\s+(\d{1,2}),?\s+(\d{4})$').firstMatch(clean);
    if (monDYMatch != null) {
      final mNum = _monthMap[monDYMatch.group(1)!];
      if (mNum != null) {
        return '${monDYMatch.group(3)!}-${mNum.toString().padLeft(2, '0')}-${monDYMatch.group(2)!.padLeft(2, '0')}';
      }
    }

    return null;
  }

  static ParsedNaturalCommand? parseNaturalQuery(String rawQuery, String todayIso) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return null;

    final ageMatch = RegExp(r'^(?:age\s+(?:from|since|for)?|born\s+(?:on)?)\s*(.+)$').firstMatch(q);
    if (ageMatch != null) {
      final dob = parseDateToken(ageMatch.group(1), todayIso);
      if (dob != null) {
        return ParsedNaturalCommand(
          mode: AppMode.age,
          birthDate: dob,
          asOfDate: todayIso,
          label: 'Age from $dob',
        );
      }
    }

    final untilMatch = RegExp(r'^(?:days\s+until|until|to)\s+(.+)$').firstMatch(q);
    if (untilMatch != null) {
      final target = parseDateToken(untilMatch.group(1), todayIso);
      if (target != null) {
        return ParsedNaturalCommand(
          mode: AppMode.difference,
          diffStart: todayIso,
          diffEnd: target,
          label: 'Days until $target',
        );
      }
    }

    final betweenMatch = RegExp(r'^(?:diff|difference|between)\s+(.+?)\s+(?:and|to|-)\s+(.+)$').firstMatch(q);
    if (betweenMatch != null) {
      final d1 = parseDateToken(betweenMatch.group(1), todayIso);
      final d2 = parseDateToken(betweenMatch.group(2), todayIso);
      if (d1 != null && d2 != null) {
        return ParsedNaturalCommand(
          mode: AppMode.difference,
          diffStart: d1,
          diffEnd: d2,
          label: 'Diff $d1 → $d2',
        );
      }
    }

    final offsetMatch = RegExp(
      r'^([+-]?\d+)\s*(business\s+days?|work(?:ing)?\s+days?|days?|d|weeks?|w|months?|m|years?|y)(?:\s+(from|after|before|ago)\s*(.*))?$',
    ).firstMatch(q);
    if (offsetMatch != null) {
      final numToken = offsetMatch.group(1)!;
      final num = int.tryParse(numToken)?.abs() ?? 0;
      final unitRaw = offsetMatch.group(2)!;
      final dirRaw = offsetMatch.group(3) ?? (numToken.startsWith('-') ? 'before' : 'from');
      final anchorRaw = offsetMatch.group(4) ?? 'today';
      final anchorIso = parseDateToken(anchorRaw, todayIso) ?? todayIso;
      final isBiz = RegExp(r'business|work').hasMatch(unitRaw);
      final operation = (dirRaw == 'before' || dirRaw == 'ago') ? OperationType.sub : OperationType.add;

      var years = 0;
      var months = 0;
      var weeks = 0;
      var days = 0;
      if (unitRaw.startsWith('y')) {
        years = num;
      } else if (unitRaw.startsWith('m')) {
        months = num;
      } else if (unitRaw.startsWith('w')) {
        weeks = num;
      } else {
        days = num;
      }

      final opSymbol = operation == OperationType.add ? '+' : '-';
      final unitInitial = unitRaw.substring(0, 1).toUpperCase();
      final bizSuffix = isBiz ? ' (work)' : '';

      return ParsedNaturalCommand(
        mode: AppMode.addsub,
        startDate: anchorIso,
        operation: operation,
        years: years,
        months: months,
        weeks: weeks,
        days: days,
        excludeNonWorking: isBiz,
        label: '$opSymbol$num$unitInitial$bizSuffix',
      );
    }

    return null;
  }

  static String buildIcsContent({
    required String title,
    required DateTime dateObj,
    String description = '',
  }) {
    final y = dateObj.year.toString().padLeft(4, '0');
    final m = dateObj.month.toString().padLeft(2, '0');
    final d = dateObj.day.toString().padLeft(2, '0');

    final next = DateTime(dateObj.year, dateObj.month, dateObj.day + 1);
    final ny = next.year.toString().padLeft(4, '0');
    final nm = next.month.toString().padLeft(2, '0');
    final nd = next.day.toString().padLeft(2, '0');

    return [
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//Date Calc Mobile App//EN',
      'BEGIN:VEVENT',
      'DTSTART;VALUE=DATE:$y$m$d',
      'DTEND;VALUE=DATE:$ny$nm$nd',
      'SUMMARY:$title',
      'DESCRIPTION:$description',
      'END:VEVENT',
      'END:VCALENDAR',
    ].join('\r\n');
  }
}
