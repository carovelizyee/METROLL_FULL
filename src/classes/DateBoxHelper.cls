/**
 * Created by cveli on 5/12/2025.
 */

public with sharing class DateBoxHelper {
    // Custom class to represent each "box" (time period)
    public class DateBox {
        @AuraEnabled
        public String name { get; set; }
        @AuraEnabled
        public String quoteName { get; set; }
        @AuraEnabled
        public String orderName { get; set; }
        @AuraEnabled
        public String quoteCountName { get; set; }
        @AuraEnabled
        public String orderCountName { get; set; }

        @AuraEnabled
        public Decimal totalQuotes { get; set; }
        @AuraEnabled
        public Decimal totalOrders { get; set; }
        @AuraEnabled
        public Integer totalQuotesCount { get; set; }
        @AuraEnabled
        public Integer totalOrdersCount { get; set; }

        @AuraEnabled
        public Date startDate { get; set; }
        @AuraEnabled
        public Date endDate { get; set; }

        public DateBox(String name, Date startDate, Date endDate) {
            this.name = name;
            this.startDate = startDate;
            this.endDate = endDate;
            this.orderName  = name + '-Orders';
            this.quoteName  = name + '-Quotes';
            this.orderCountName = name + '-O #';
            this.quoteCountName = name + '-Q #';
            this.totalQuotes = 0;
            this.totalOrders = 0;
            this.totalQuotesCount = 0;
            this.totalOrdersCount = 0;
        }
    }

    // Main method to generate boxes based on dateView, startDate, and endDate
    public static List<DateBox> generateBoxes(String dateView, Date startDate, Date endDate) {
        List<DateBox> boxes = new List<DateBox>();
        if (startDate == null || endDate == null || startDate > endDate || String.isBlank(dateView)) {
            return boxes; // Return empty list for invalid inputs
        }

        dateView = dateView.toLowerCase();
        if (dateView == 'year') {
            boxes = generateYearBoxes(startDate, endDate);
        } else if (dateView == 'quarter') {
            boxes = generateQuarterBoxes(startDate, endDate);
        } else if (dateView == 'month') {
            boxes = generateMonthBoxes(startDate, endDate);
        } else if (dateView == 'week') {
            boxes = generateWeekBoxes(startDate, endDate);
        } else if (dateView == 'day') {
            boxes = generateDayBoxes(startDate, endDate);
        }

        return boxes;
    }

    // Generate boxes for year view (each box is a year)
    private static List<DateBox> generateYearBoxes(Date startDate, Date endDate) {
        List<DateBox> boxes = new List<DateBox>();
        Date currentDate = startDate;

        while (currentDate <= endDate) {
            // Get the first day of the year
            Date firstOfYear = Date.newInstance(currentDate.year(), 1, 1);
            // Get the last day of the year
            Date lastOfYear = Date.newInstance(currentDate.year(), 12, 31);

            // Adjust start/end dates to stay within input range
            Date boxStart = firstOfYear < startDate ? startDate : firstOfYear;
            Date boxEnd = lastOfYear > endDate ? endDate : lastOfYear;

            if (boxStart <= boxEnd) {
                boxes.add(new DateBox(String.valueOf(boxStart.year()), boxStart, boxEnd));
            }

            // Move to the next year
            currentDate = firstOfYear.addYears(1);
        }
        return boxes;
    }

    // Generate boxes for quarter view (each box is a quarter: Q1, Q2, Q3, Q4)
    private static List<DateBox> generateQuarterBoxes(Date startDate, Date endDate) {
        List<DateBox> boxes = new List<DateBox>();
        Date currentDate = startDate;

        while (currentDate <= endDate) {
            Integer month = currentDate.month();
            Integer quarter = (month - 1) / 3 + 1;
            // Get the first month of the quarter
            Integer firstMonthOfQuarter = (quarter - 1) * 3 + 1;
            // First day of the quarter
            Date firstOfQuarter = Date.newInstance(currentDate.year(), firstMonthOfQuarter, 1);
            // Last day of the quarter
            Date lastOfQuarter = firstOfQuarter.addMonths(3).addDays(-1);

            // Adjust start/end dates to stay within input range
            Date boxStart = firstOfQuarter < startDate ? startDate : firstOfQuarter;
            Date boxEnd = lastOfQuarter > endDate ? endDate : lastOfQuarter;

            if (boxStart <= boxEnd) {
                boxes.add(new DateBox('Q' + quarter, boxStart, boxEnd));
            }

            // Move to the first day of the next quarter
            currentDate = firstOfQuarter.addMonths(3);
        }
        return boxes;
    }

    // Generate boxes for month view (each box is a month)
    private static List<DateBox> generateMonthBoxes(Date startDate, Date endDate) {
        List<DateBox> boxes = new List<DateBox>();
        Date currentDate = startDate;

        while (currentDate <= endDate) {
            // Get the first day of the current month
            Date firstOfMonth = Date.newInstance(currentDate.year(), currentDate.month(), 1);
            // Get the last day of the current month
            Date lastOfMonth = firstOfMonth.addMonths(1).addDays(-1);

            // Adjust start/end dates to stay within input range
            Date boxStart = firstOfMonth < startDate ? startDate : firstOfMonth;
            Date boxEnd = lastOfMonth > endDate ? endDate : lastOfMonth;

            if (boxStart <= boxEnd) {
                String monthName = Datetime.newInstance(boxStart, Time.newInstance(0, 0, 0, 0)).format('MMM');
                boxes.add(new DateBox(monthName, boxStart, boxEnd));
            }

            // Move to the next month
            currentDate = firstOfMonth.addMonths(1);
        }
        return boxes;
    }

    // Generate boxes for week view (each box is a week, e.g., Jan W1, Jan W2)
    private static List<DateBox> generateWeekBoxes(Date startDate, Date endDate) {
        List<DateBox> boxes = new List<DateBox>();
        Date currentDate = startDate;

        while (currentDate <= endDate) {
            // Get the start of the week (Monday)
            Date weekStart = currentDate.toStartOfWeek().addDays(1); // Apex's toStartOfWeek returns Sunday, so adjust to Monday
            // Get the end of the week (Sunday)
            Date weekEnd = weekStart.addDays(6);

            // Adjust start/end dates to stay within input range
            Date boxStart = weekStart < startDate ? startDate : weekStart;
            Date boxEnd = weekEnd > endDate ? endDate : weekEnd;

            if (boxStart <= boxEnd) {
                // Calculate the week number within the month
                Date firstOfMonth = Date.newInstance(boxStart.year(), boxStart.month(), 1);
                // Count weeks by iterating week-by-week from firstOfMonth
                Integer weekNumber = 1;
                Date tempDate = firstOfMonth;
                while (tempDate <= boxStart) {
                    Date tempWeekStart = tempDate.toStartOfWeek().addDays(1);
                    Date tempWeekEnd = tempWeekStart.addDays(6);
                    if (tempWeekStart <= boxStart && boxStart <= tempWeekEnd) {
                        break; // Found the week containing boxStart
                    }
                    weekNumber++;
                    tempDate = tempWeekStart.addDays(7);
                }

                String monthName = Datetime.newInstance(boxStart, Time.newInstance(0, 0, 0, 0)).format('MMM');
                boxes.add(new DateBox(monthName + ' W' + weekNumber, boxStart, boxEnd));
            }

            // Move to the next week
            currentDate = weekStart.addDays(7);
        }
        return boxes;
    }

    // Generate boxes for day view (each box is a day, e.g., Jan-1, Jan-2)
    private static List<DateBox> generateDayBoxes(Date startDate, Date endDate) {
        List<DateBox> boxes = new List<DateBox>();
        Date currentDate = startDate;

        while (currentDate <= endDate) {
            Date boxStart = currentDate;
            Date boxEnd = currentDate; // Single day

            if (boxStart <= endDate) {
                String monthName = Datetime.newInstance(boxStart, Time.newInstance(0, 0, 0, 0)).format('MMM');
                String dayOfMonth = String.valueOf(boxStart.day());
                boxes.add(new DateBox(monthName + '-' + dayOfMonth, boxStart, boxEnd));
            }

            // Move to the next day
            currentDate = currentDate.addDays(1);
        }
        return boxes;
    }
}