@isTest
public class AccountTriggerHandlerTest {
    @testSetup
    static void dataSetup() {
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
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
        insert order;
        
        Invoice__c inv = new Invoice__c();
        inv.Account_ID__c = account.id;
        inv.Date_Invoiced__c = System.Today();
        inv.Customer_Order_ID__c = order.id;
        insert inv;
 
	}
    
    @isTest
    public static void Test1() {
		Account account = [SELECT name FROM ACCOUNT WHERE name = 'test' LIMIT 1];
        account.Name = 'Test Status';
        update account;
        
        
    }

}