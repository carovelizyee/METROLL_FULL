@isTest
public class PaymentXTriggerHandlerTest {
    @isTest
    public static void TestGeneratePayment() {
        
        Account acc = new Account();
        acc.Name = 'Test932623';
        acc.Terms__c = 'Net 30 Days';
        acc.Email__c = 'test873682@test.com';
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        insert acc;
        
        Contact cnt = new Contact();
        cnt.accountId = acc.Id;
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        insert cnt;
        
        acc.Default_Bill_to_Contact__c = cnt.Id;
        update acc;
        
        Order ord = new Order();
        ord.AccountId = acc.Id;
        ord.Payment_Terms__c = 'Net 30 Days';
        ord.EffectiveDate = Date.today().addDays(-1);
        ord.Status = 'Created';
        ord.BillToContactId = cnt.Id;
        ord.Bill_To_CC_Emails__c ='test2@test.com';
        insert ord;  
        
        Invoice__c Inv = new Invoice__c();
        Inv.Account_ID__c = acc.id;
        Inv.Date_Invoiced__c = Date.today().addDays(-40);
        Inv.Customer_Order_ID__c = ord.id;
        Inv.Invoice_Status__c = 'Sent';
        Inv.Payment_Terms__c = 'Net 30 Days';
        Inv.Invoice_Due_Date__c = Date.today().addDays(-30);
        insert Inv;
        
        
        pymt__PaymentX__c pay = new pymt__PaymentX__c();
        pay.Name = 'Test123';
        pay.sh_Invoice__c = inv.id;
        insert pay;
    }

}