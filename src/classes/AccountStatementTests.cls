@isTest
public class AccountStatementTests {
    
    @isTest
	public static void Test_Batch() {
		
		// Data setup
		 
		Contact cnt = new Contact();
        cnt.LastName = 'Test873682';
        cnt.Email = 'test873682@test.com';
        insert cnt;

        Account acc = new Account();
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        acc.Name = 'Test928633';
        acc.Email__c = 'test873682@test.com';
        acc.Default_Bill_to_Contact__c = cnt.id;
        insert acc;

        cnt.AccountId = acc.Id;
        update cnt;
 
        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.valCustomerPickupWillCall__c = true;
        or2.ShipToContactId = cnt.Id;
        insert or2;

        Invoice__c inv = new Invoice__c();
        inv.Account_ID__c = acc.Id;
        inv.Total_Payment_Received__c = 0;
        inv.Customer_Order_ID__c = or2.Id;
        inv.Invoice_Status__c = 'Sent';
        insert inv;

        Invoice_Line_Item__c invLI = new Invoice_Line_Item__c();
        invLI.Invoice__c = inv.Id;
        invLI.Price__c = 1000;
        invLI.Qty__c = 1;
        insert invLI;
		
		// Run the code
		Test.startTest();
        
        (new SendAccountStatementsBatch()).execute(null);
        
		Test.stopTest();
		
		// Verify Results
		//
	}

}