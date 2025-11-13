/**
 * Created by cveli on 7/31/2025.
 */

@IsTest
private class productionScheduleBatchTest {
    @IsTest
    static void testBatchExecution() {

        Material__c mat = new Material__c();
        mat.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat.Product_is_Active__c = true;
        insert  mat;

        // Create test WorkOrder__c records
        WorkOrder__c wo = new WorkOrder__c(
                To_Be_Scheduled__c = true,
                RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId(),
                Work_Order_Due_Date__c = Date.today(),
                Status__c = 'New',
                Urgent__c = true,
                Product_to_Manufacture__c = mat.Id,
                Machine__c = 'Purlin Mill',
                Pre_Step_Machine__c = 'PBR Roll Former'
        );
        insert wo;

        Test.startTest();
        productionScheduleBatch batch = new productionScheduleBatch();
        Database.executeBatch(batch, 1);
        Test.stopTest();

    }

    @IsTest
    static void testSendErrorEmail() {
        Test.startTest();
        productionScheduleBatch.sendErrorEmail('Test error message', true);
        Test.stopTest();
    }
}