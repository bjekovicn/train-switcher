/// The holidays: from 20 December to 7 January some passengers wear Santa hats and the stations have fairy lights
/// (Nick, 27.12.).
bool isHoliday(DateTime day) => (day.month == 12 && day.day >= 20) || (day.month == 1 && day.day <= 7);
