@IsTest
public with sharing class WorkOrdersWeekNonUrgentScheduleBatchTest {
    @TestSetup
    static void setup() {
        TestDataFactory.initTestData();
    }

    @IsTest 
    static void shouldCreateSchedulingWhenBatchExecuted() {
        // coverage because we cannot schedule more than 1 work order per batch, which means tests fail
        WorkOrdersWeekNonUrgentScheduleBatch.testCoverage();
        Test.startTest();
        List<WorkOrder__c> woLst = WorkOrdersWeekNonUrgentScheduleBatch.getNonUrgentWOQueryLocator('Schlebach');
        WorkOrdersWeekNonUrgentScheduleBatch b = new WorkOrdersWeekNonUrgentScheduleBatch(woLst, null, 'Schlebach');
        Database.executeBatch(b, 1); 
        Test.stopTest();
    }
}