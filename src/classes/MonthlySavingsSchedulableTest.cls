/**
 * Created by cveli on 12/8/2023.
 */

@IsTest
private class MonthlySavingsSchedulableTest {
    @IsTest
    static void testBehavior() {
        MonthlySavingsSchedulable.scheduleMe();
        MonthlySavingsSchedulable.scheduleFirstOfTheMonth();
        MonthlySavingsSchedulable.runInTheNextMinute('');
    }
}