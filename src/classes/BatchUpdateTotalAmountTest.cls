@isTest
public class BatchUpdateTotalAmountTest {
    @isTest
    public static void testBatch(){
        // Data setup
        Product2 p1 = new Product2();
        p1.Name = 'EXPEDITE FEE';
        p1.IsActive = true;
        insert p1;

        Material__c material2 = new Material__c();
	    material2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        material2.Name = 'EXPEDITE FEE';
        insert material2;

        // Data setup
        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = a.id;
        insert cnt;
        Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        account.Default_Bill_to_Contact__c = cnt.Id;
        insert account;
        Order order = new Order();
        order.AccountId = account.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.Order_Contact__c = cnt.Id;
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
        order.Order_Projected_Due_Date__c = Date.today();
        order.Order_Due_Date__c = Date.today() - 1;
        insert order;

        Invoice__c inv = new Invoice__c();
        inv.Account_ID__c = account.id;
        inv.Date_Invoiced__c = System.Today();
        inv.Customer_Order_ID__c = order.id;
        insert inv;

        Invoice_Line_Item__c tmpinv = new Invoice_Line_Item__c();
        tmpinv.Invoice__c = inv.id;
        tmpinv.Qty__c = 2;
        tmpinv.Price__c = 3; 
        insert tmpinv;


        test.startTest();
            Database.executeBatch(new BatchUpdateTotalAmount(), 200);
        test.stopTest();
    }
}