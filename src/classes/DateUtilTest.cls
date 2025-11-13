@isTest
public with sharing class DateUtilTest {
    @isTest
    static void testAddDays() {
        Datetime today = Datetime.newInstance(Date.today(), Time.newInstance(0,0,0,0));
        String todayWeekday = today.format('EEEE');
        if (todayWeekday == 'Friday') {
            System.assertEquals(Date.today().addDays(3), DateUtil.addWeekdays(Date.today(), 1));
        }
        else if (todayWeekday == 'Saturday') {
            System.assertEquals(Date.today().addDays(2), DateUtil.addWeekdays(Date.today(), 1));
        }
        else {
            System.assertEquals(Date.today().addDays(1), DateUtil.addWeekdays(Date.today(), 1));
        }
    }

    @isTest
    static void testGetWeekDay() {
        Datetime today = Datetime.newInstance(Date.today(), Time.newInstance(0,0,0,0));
        String todayWeekday = today.format('EEEE');
        if (todayWeekday == 'Monday') {
            System.assertEquals(Date.today().addDays(6), DateUtil.getNextWeekday(Date.today(), 'Sunday'));
        }
        else if (todayWeekday == 'Tuesday') {
            System.assertEquals(Date.today().addDays(6), DateUtil.getNextWeekday(Date.today(), 'Monday'));
        }
        else if (todayWeekday == 'Wednesday') {
            System.assertEquals(Date.today().addDays(6), DateUtil.getNextWeekday(Date.today(), 'Tuesday'));
        }
        else if (todayWeekday == 'Thursday') {
            System.assertEquals(Date.today().addDays(6), DateUtil.getNextWeekday(Date.today(), 'Thursday'));
        }
        else if (todayWeekday == 'Friday') {
            System.assertEquals(Date.today().addDays(6), DateUtil.getNextWeekday(Date.today(), 'Friday'));
        }
        else if (todayWeekday == 'Saturday') {
            System.assertEquals(Date.today().addDays(6), DateUtil.getNextWeekday(Date.today(), 'Saturday'));
        }
        else if (todayWeekday == 'Sunday') {
            System.assertEquals(Date.today().addDays(6), DateUtil.getNextWeekday(Date.today(), 'Sunday'));
        }
        
    }
}