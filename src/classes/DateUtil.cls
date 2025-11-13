public without sharing class DateUtil {
    public static Date addWeekdays(Date startDate, Integer numberOfWeekdays) {
        if (startDate == null || numberOfWeekdays == null) {
            return null;
        }

        Date resultDate = startDate;
        Integer weekdaysToAdjust = Math.abs(numberOfWeekdays);

        while (weekdaysToAdjust != 0) {
            if (numberOfWeekdays > 0) {
                resultDate = resultDate.addDays(1);
            } else {
                resultDate = resultDate.addDays(-1);
            }

            // Check if the current day is not Saturday or Sunday
            Datetime resultDateTime = Datetime.newInstance(resultDate, Time.newInstance(0,0,0,0));
            if (resultDateTime.format('EEEE') != 'Saturday' && resultDateTime.format('EEEE') != 'Sunday') {
                weekdaysToAdjust--;
            }
        }

        return resultDate;
    }

    public static Date getNextWeekday(Date startDate, String targetWeekday) {
        if (startDate == null || targetWeekday == null) {
            return null;
        }
        Datetime targetDateTime = Datetime.newInstance(startDate, Time.newInstance(0,0,0,0));
        
        String dayOfWeek = targetDateTime.format('EEEE');
        while (dayOfWeek != targetWeekday) {
            targetDateTime = targetDateTime.addDays(1);
            dayOfWeek = targetDateTime.format('EEEE');
        }

        return targetDateTime.date();
    }
}