@IsTest
public with sharing class WorkOrdersWeekScheduleBatchTest {
    @TestSetup
    static void setup() {
        TestDataFactory.initTestData();
    }

    @IsTest 
    static void shoulCreateSchedulingWhenBatchExecuted() {
        Test.startTest();
        WorkOrdersWeekScheduleBatch b = new WorkOrdersWeekScheduleBatch(true, 'Schlebach');
        Database.executeBatch(b, 1); 
        Test.stopTest();
        System.assertEquals(true, [SELECT Id FROM Scheduling__c].size() > 0);
    }
}