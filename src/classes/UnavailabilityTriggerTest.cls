@isTest
public class UnavailabilityTriggerTest {
    @TestSetup
    static void makeData() {
        TestDataFactory.initTestData();
    }

    @isTest
	public static void TestCreateUnavailability() {
        Test.startTest();

        Unavailability__c newUn = new Unavailability__c();
        newUn.RecordTypeId =  Schema.SobjectType.Unavailability__c.getRecordTypeInfosByName().get('Operator').getRecordTypeId();
        newUn.Reason__c = 'Lunch Break';
        newUn.Operator__c = [SELECT Id FROM Operator__c LIMIT 1].Id;
        newUn.Machine__c = [SELECT Id FROM Machine__c LIMIT 1].Id;
        newUn.StartTime__c = Datetime.now();
        newUn.EndTime__c = newUn.StartTime__c.addMinutes(10);

        
        insert newUn;
        Test.stopTest();

        System.assertEquals(true, [SELECT Id FROM Scheduling__c].size() > 0);
    }
}