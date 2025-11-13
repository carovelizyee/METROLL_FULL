@isTest
public class PortalPODPrintTest {
    
    @isTest
    public static void Test1() {
        
        // Data setup
        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        insert cnt;
        
        Account acc = new Account();
        acc.Name = 'Test932623';
        acc.Terms__c = 'Net 30 Days';
        acc.Email__c = 'test873682@test.com';
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        acc.Default_Bill_to_Contact__c = cnt.id;
        insert acc;
        
        cnt.accountId = acc.Id;
        update cnt;
        
        acc.Default_Bill_to_Contact__c = cnt.Id;
        update acc;

        Order ord = new Order();
        ord.AccountId = acc.Id;
        ord.Payment_Terms__c = 'Net 30 Days';
        ord.EffectiveDate = Date.today().addDays(-1);
        ord.Status = 'Created';
        ord.BillToContactId = cnt.Id;
        ord.Bill_To_CC_Emails__c ='test2@test.com';
        ord.valCustomerPickupWillCall__c = true;
        insert ord;

        Packing_Slip__c packSlip = new Packing_Slip__c();
        packSlip.Order__c = ord.id;
        packSlip.Signature_Date__c = ord.Signature_Date__c;
        packSlip.Signature__c = ord.Most_Recent_Signature__c;
        packSlip.Signer_Name__c = ord.Signature_Name__c;
        insert packSlip;
        
        // Run the code
        Test.startTest();

        PortalPODPrint ctrl = new PortalPODPrint(new ApexPages.StandardController(packSlip));
        boolean hasAtts = ctrl.hasAttachments;
        
        Test.stopTest();
        
        // Verify Results
        System.assertEquals(false, hasAtts);
    }
}