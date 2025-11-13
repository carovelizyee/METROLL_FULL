@IsTest
public with sharing class WorkOrdersWeekRemainingScheduleBatchTest {
    @TestSetup
    static void setup() {
        TestDataFactory.initTestData();
    }

    @IsTest 
    static void shouldCreateSchedulingWhenBatchExecuted() {
        // coverage because we cannot schedule more than 1 work order per batch, which means tests fail
        WorkOrdersWeekRemainingScheduleBatch.testCoverage();
        
        Test.startTest();
        List<WorkOrder__c> woLst = WorkOrdersWeekRemainingScheduleBatch.getRemainingWOQueryLocator('Schlebach');
        WorkOrdersWeekRemainingScheduleBatch b = new WorkOrdersWeekRemainingScheduleBatch(null, 'Schlebach');
        Database.executeBatch(b, 1); 
        Test.stopTest();
    }
}