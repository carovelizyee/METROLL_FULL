@isTest
public class OrderToLoadingTriggerHandlerTest {
	@isTest
    public static void Test1() {
		
        Schedule_Loading_Event__c newSch = new Schedule_Loading_Event__c();
        newSch.Start_Time__c = System.now();
        insert newSch;
        Order_to_Loading_Event__c ordToLod = new Order_to_Loading_Event__c();
        ordToLod.Schedule_Loading_Event__c = newSch.id;
        insert ordToLod;
        ordToLod.Loader_Began_Loading__c = System.now().addDays(1);
        update ordToLod;
        Schedule_Loading_Event__c updatedSch = [SELECT id,Loader_Began_Loading__c FROM Schedule_Loading_Event__c WHERE ID = :newSch.Id ];
        System.assertEquals(ordToLod.Loader_Began_Loading__c, updatedSch.Loader_Began_Loading__c);
    }
}