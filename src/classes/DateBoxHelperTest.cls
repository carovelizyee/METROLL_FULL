/**
 * Created by cveli on 5/27/2025.
 */

@IsTest
private class DateBoxHelperTest {
    @IsTest
    static void testYearView() {
        // Test with valid inputs
        Date startDate = Date.newInstance(System.today().year()-1, 1, 1);
        Date endDate = Date.newInstance(System.today().year(), 12, 31);
        List<DateBoxHelper.DateBox> boxes = DateBoxHelper.generateBoxes('year', startDate, endDate);

        System.assertEquals(2, boxes.size());
        System.assertEquals(startDate.year().toString(), boxes[0].name);
        System.assertEquals(startDate, boxes[0].startDate);
        System.assertEquals(endDate, boxes[1].endDate);

    }

    @IsTest
    static void testQuarterView() {
        // Test with valid inputs
        Date startDate = Date.newInstance(System.today().year(), 1, 1);
        Date endDate = Date.newInstance(System.today().year(), 12, 31);
        List<DateBoxHelper.DateBox> boxes = DateBoxHelper.generateBoxes('quarter', startDate, endDate);

        System.assertEquals(4, boxes.size());
        System.assertEquals('Q1', boxes[0].name);
        System.assertEquals(startDate, boxes[0].startDate);

    }

    @IsTest
    static void testMonthView() {
        // Test with valid inputs
        Date startDate = Date.newInstance(System.today().year(), 1, 1);
        Date endDate = Date.newInstance(System.today().year(), 12, 31);
        List<DateBoxHelper.DateBox> boxes = DateBoxHelper.generateBoxes('month', startDate, endDate);

        System.assertEquals(12, boxes.size());
        System.assertEquals('Jan', boxes[0].name);
        System.assertEquals(startDate, boxes[0].startDate);

    }

    @IsTest
    static void testWeekView() {
        // Test with valid inputs
        Date startDate = Date.newInstance(System.today().year(), 1, 1);
        Date endDate = Date.newInstance(System.today().year(), 12, 31);
        List<DateBoxHelper.DateBox> boxes = DateBoxHelper.generateBoxes('week', startDate, endDate);

        System.assertEquals(53, boxes.size());
        System.assertEquals('Jan W1', boxes[0].name);
        System.assertEquals(startDate, boxes[0].startDate);

    }

    @IsTest
    static void testDayView() {
        Date startDate = Date.newInstance(System.today().year(), 1, 1);
        Date endDate = Date.newInstance(System.today().year(), 1, 31);
        List<DateBoxHelper.DateBox> boxes = DateBoxHelper.generateBoxes('day', startDate, endDate);

        System.assertEquals(31, boxes.size());
        System.assertEquals('Jan-1', boxes[0].name);
        System.assertEquals(startDate, boxes[0].startDate);
        System.assertEquals(startDate, boxes[0].endDate);
    }
}