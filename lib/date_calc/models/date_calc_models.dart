// --- Enums & Domain Models ---
enum AppMode { addsub, difference, age, schedules }

enum OperationType { add, sub }

enum DateDisplayFormat { dmy, mdy, ymd }

enum WeekendRule { satSun, sunOnly }

enum MonthEndRule { clamp, overflow }

enum ColorThemeKey { emerald, rose, amber, navy, stealth }

enum AppearanceMode { light, dark }

enum SchedulesSubTab { milestones, recurring }

enum RecurSubTab { recurring, countdown }

enum RecurringRuleType { weekly, biweekly, monthly, monthEnd, firstMonday }

enum AppIconName {
  calendar,
  plusMinus,
  diff,
  plan,
  plus,
  minus,
  copy,
  reset,
  swap,
  briefcase,
  history,
  chain,
  bookmark,
  cake,
  trash,
  check,
  download,
  close,
  arrowLeft,
  sparkles,
  share,
  chevronLeft,
  chevronRight,
  eye,
  users,
  sliders,
  moreHorizontal,
}

class HolidayItem {
  final String id;
  final String date; // YYYY-MM-DD
  final String name;
  final String region;
  final bool enabled;

  const HolidayItem({
    required this.id,
    required this.date,
    required this.name,
    required this.region,
    required this.enabled,
  });

  HolidayItem copyWith({
    String? id,
    String? date,
    String? name,
    String? region,
    bool? enabled,
  }) {
    return HolidayItem(
      id: id ?? this.id,
      date: date ?? this.date,
      name: name ?? this.name,
      region: region ?? this.region,
      enabled: enabled ?? this.enabled,
    );
  }
}

class MilestoneItem {
  final String id;
  final String title;
  final int offsetDays;
  final bool completed;

  const MilestoneItem({
    required this.id,
    required this.title,
    required this.offsetDays,
    required this.completed,
  });

  MilestoneItem copyWith({
    String? id,
    String? title,
    int? offsetDays,
    bool? completed,
  }) {
    return MilestoneItem(
      id: id ?? this.id,
      title: title ?? this.title,
      offsetDays: offsetDays ?? this.offsetDays,
      completed: completed ?? this.completed,
    );
  }
}

class ComputedMilestone {
  final MilestoneItem item;
  final DateTime targetDate;
  final String iso;
  final String formatted;
  final String weekdayShort;

  const ComputedMilestone({
    required this.item,
    required this.targetDate,
    required this.iso,
    required this.formatted,
    required this.weekdayShort,
  });
}

class PinnedEventItem {
  final String id;
  final String title;
  final String date; // YYYY-MM-DD

  const PinnedEventItem({
    required this.id,
    required this.title,
    required this.date,
  });
}

class RecurringOccurrence {
  final int index;
  final String iso;
  final DateTime dateObj;
  final String formatted;
  final String numeric;
  final String weekday;
  final String isoWeek;

  const RecurringOccurrence({
    required this.index,
    required this.iso,
    required this.dateObj,
    required this.formatted,
    required this.numeric,
    required this.weekday,
    required this.isoWeek,
  });
}

class BatchStepItem {
  final int step;
  final String deltaLabel;
  final String numeric;
  final String weekday;
  final String isoWeek;

  const BatchStepItem({
    required this.step,
    required this.deltaLabel,
    required this.numeric,
    required this.weekday,
    required this.isoWeek,
  });
}

class HistoryEntry {
  final String id;
  final AppMode mode;
  final String title;
  final String subtitle;
  final Map<String, dynamic> payload;

  const HistoryEntry({
    required this.id,
    required this.mode,
    required this.title,
    required this.subtitle,
    required this.payload,
  });
}

class OffsetPreset {
  final String label;
  final int years;
  final int months;
  final int weeks;
  final int days;

  const OffsetPreset({
    required this.label,
    this.years = 0,
    this.months = 0,
    this.weeks = 0,
    this.days = 0,
  });
}

class TimeZoneSpec {
  final String id;
  final String label;
  final int offsetMinutes;

  const TimeZoneSpec({
    required this.id,
    required this.label,
    required this.offsetMinutes,
  });
}

class DateMetadata {
  final String isoWeek;
  final String dayOfYear;
  final String quarter;
  final bool isLeapYear;

  const DateMetadata({
    required this.isoWeek,
    required this.dayOfYear,
    required this.quarter,
    required this.isLeapYear,
  });
}

class AddSubComputation {
  final DateTime date;
  final String iso;
  final String formatted;
  final String numericFormatted;
  final String weekday;
  final DateMetadata metadata;
  final String summaryLine;

  const AddSubComputation({
    required this.date,
    required this.iso,
    required this.formatted,
    required this.numericFormatted,
    required this.weekday,
    required this.metadata,
    required this.summaryLine,
  });
}

class CalendarDiffBreakdown {
  final int years;
  final int months;
  final int days;
  final int totalDays;
  final int totalWeeks;
  final int remWeekDays;
  final bool isReverse;

  const CalendarDiffBreakdown({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
    required this.totalWeeks,
    required this.remWeekDays,
    required this.isReverse,
  });
}

class DiffComputation {
  final int years;
  final int months;
  final int days;
  final int totalDays;
  final int totalWeeks;
  final int remWeekDays;
  final bool isReverse;
  final int businessDays;
  final int nonWorkingDays;
  final Map<int, int> weekdayCounts;
  final DateMetadata endMeta;

  const DiffComputation({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
    required this.totalWeeks,
    required this.remWeekDays,
    required this.isReverse,
    required this.businessDays,
    required this.nonWorkingDays,
    required this.weekdayCounts,
    required this.endMeta,
  });
}

class AgeComputation {
  final int years;
  final int months;
  final int days;
  final int totalDays;
  final int totalWeeks;
  final int remWeekDays;
  final bool isReverse;
  final bool isFutureBirth;
  final String zodiac;
  final String bornWeekday;
  final String nextBdayFormatted;
  final String nextBdayWeekday;
  final int daysUntilNextBday;
  final int yearProgressPct;
  final int safeTargetAge;
  final String milestoneFormatted;
  final String milestoneNumeric;
  final String milestoneWeekday;
  final int milestoneDiffDays;
  final CalendarDiffBreakdown gapBreakdown;
  final String olderLabel;

  const AgeComputation({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
    required this.totalWeeks,
    required this.remWeekDays,
    required this.isReverse,
    required this.isFutureBirth,
    required this.zodiac,
    required this.bornWeekday,
    required this.nextBdayFormatted,
    required this.nextBdayWeekday,
    required this.daysUntilNextBday,
    required this.yearProgressPct,
    required this.safeTargetAge,
    required this.milestoneFormatted,
    required this.milestoneNumeric,
    required this.milestoneWeekday,
    required this.milestoneDiffDays,
    required this.gapBreakdown,
    required this.olderLabel,
  });
}

class ParsedNaturalCommand {
  final AppMode mode;
  final String label;
  final String? startDate;
  final OperationType? operation;
  final int years;
  final int months;
  final int weeks;
  final int days;
  final bool excludeNonWorking;
  final String? diffStart;
  final String? diffEnd;
  final String? birthDate;
  final String? asOfDate;

  const ParsedNaturalCommand({
    required this.mode,
    required this.label,
    this.startDate,
    this.operation,
    this.years = 0,
    this.months = 0,
    this.weeks = 0,
    this.days = 0,
    this.excludeNonWorking = false,
    this.diffStart,
    this.diffEnd,
    this.birthDate,
    this.asOfDate,
  });
}

class HolidayPackData {
  final String label;
  final List<HolidayItem> items;

  const HolidayPackData({required this.label, required this.items});
}

class MilestoneTemplateData {
  final String label;
  final List<MilestoneItem> items;

  const MilestoneTemplateData({required this.label, required this.items});
}
