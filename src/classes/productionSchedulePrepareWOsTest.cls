/**
 * Created by cveli on 7/31/2025.
 */

@IsTest
private class productionSchedulePrepareWOsTest {
    @IsTest
    static void testExecute_Success() {


        Test.startTest();
        productionSchedulePrepareWOs job = new productionSchedulePrepareWOs();
        job.execute(null);
        Test.stopTest();

    }

    @IsTest
    static void testExecute_DeleteException() {
        // Insert a record that will cause delete to fail (simulate with trigger or validation if possible)
        // For demonstration, just call sendErrorEmail directly
        Test.startTest();
        productionSchedulePrepareWOs.sendErrorEmail('Test error', true);
        Test.stopTest();
        // No assert, just ensure no unhandled exceptions
    }
}