DateTime calendarDate(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime previousCalendarDay(DateTime date) =>
    DateTime(date.year, date.month, date.day - 1);

DateTime nextCalendarDay(DateTime date) =>
    DateTime(date.year, date.month, date.day + 1);
