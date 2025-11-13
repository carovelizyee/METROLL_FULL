@isTest
public with sharing class PDFGeneratorNoSharingTest {
    
    private static testMethod void test() {

        Contact con = new Contact();
        con.LastName = 'Test con';
        insert con;

        Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        account.Default_Bill_to_Contact__c = con.id;
        insert account;
        
        Order order = new Order();
        order.AccountId = account.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
        
        insert order;
        
        List<Id> recordIds = new List<Id>();
        recordIds.add(order.Id);
        
        Test.startTest();

        Test.setCurrentPage(Page.PDFGenerated);
        
        apexpages.currentpage().getparameters().put('id', order.Id);
        apexpages.currentpage().getparameters().put('recordIds', JSON.serialize(recordIds));
        apexpages.currentpage().getparameters().put('templateName', 'Template');
        
        PDFGeneratorNoSharing controller = new PDFGeneratorNoSharing();
        
        Test.stopTest();
    }
}