/// The holidays: from 20 December to 7 January some passengers of the winter world wear Santa hats (Nick, 28.12.).
bool isHoliday(DateTime day) => (day.month == 12 && day.day >= 20) || (day.month == 1 && day.day <= 7);
