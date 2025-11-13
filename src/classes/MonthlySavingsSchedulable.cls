/**
 * Created by cveli on 12/7/2023.
 */

global class MonthlySavingsSchedulable implements Schedulable {

    String accountID;

    global static String scheduleFirstOfTheMonth() {
        String nextFireTime = '0 0 11 1 1/1 ? *';
        MonthlySavingsSchedulable SC = new MonthlySavingsSchedulable();
        return System.schedule('MonthlySavings runs every 1st of Month', nextFireTime, SC);

    }

    global static String scheduleMe() {
        String hour = String.valueOf(Datetime.now().hour());
        String min = String.valueOf(Datetime.now().minute() + 1);
        String ss = String.valueOf(Datetime.now().second());
        String nextFireTime = ss + ' ' + min + ' ' + hour + ' * * ?';
        MonthlySavingsSchedulable SC = new MonthlySavingsSchedulable();
        if(Test.isRunningTest())
            return System.schedule('MonthlySavingsSchedulable Test2', nextFireTime, SC);
        return System.schedule('MonthlySavingsSchedulable - ' +  hour + ':' + min + ':' + ss, nextFireTime, SC);
    }

    global static String runInTheNextMinute(string accountID) {
        String hour = String.valueOf(Datetime.now().hour());
        String min = String.valueOf(Datetime.now().minute() + 1);
        String ss = String.valueOf(Datetime.now().second());
        String nextFireTime = ss + ' ' + min + ' ' + hour + ' * * ?';
        MonthlySavingsSchedulable SC = new MonthlySavingsSchedulable(accountID);
        if(Test.isRunningTest())
            return System.schedule('MonthlySavingsSchedulable Test', nextFireTime, SC);
        return System.schedule('MonthlySavingsSchedulable - ' +  hour + ':' + min + ':' + ss, nextFireTime, SC);
    }

    global MonthlySavingsSchedulable(){}
    global MonthlySavingsSchedulable(string accountID){
        this.accountID = accountID;
    }

    global void execute(SchedulableContext SC) {
        MonthlySavingsEmailHelper.MonthlyDiscountPerAccount(this.accountID);
    }

}