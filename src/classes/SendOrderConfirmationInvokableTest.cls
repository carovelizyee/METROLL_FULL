@istest
public class SendOrderConfirmationInvokableTest {

    public static testMethod void TestSendOrderEmail() {
        
        // Data setup
        Product2 p1 = new Product2();
        p1.Name = 'Test983731';
        p1.IsActive = true;
        insert p1;
        

        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = acc.id;
        insert cnt;
        
        Account acc = new Account();
        acc.Name = 'Test982632';
        acc.Email__c = 'test873682@test.com';
        acc.ShippingCity = 'San Diego';
        acc.ShippingStreet = '123 Street Test';
        acc.ShippingStateCode = 'CA';
        acc.ShippingPostalCode = '92020';
        acc.BillingCity = 'San Diego';
        acc.BillingStreet = '123 Street Test';
        acc.BillingStateCode = 'CA';
        acc.BillingPostalCode = '92020';
        acc.Default_Bill_to_Contact__c = cnt.Id;
        insert acc;
        

        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.valCustomerPickupWillCall__c = true;
        insert or2;
        
        Order_Line_Item__c or1 = new Order_Line_Item__c();
        or1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        or1.Order__c = or2.Id;
        or1.Order_Line_WO_Status__c = 'Pending Work Order';
        or1.Order_Line_Description__c = '';
        or1.Qty_Ordered__c = 12;
        or1.ProductID__c = p1.Id;
        or1.Length_Feet__c = 20;
        Test.startTest();
        insert or1;
        Schedule_Loading_Event__c newSLE = new Schedule_Loading_Event__c();
        newSLE.Account__c = acc.id;
        insert newSLE;
        SendOrderConfirmationInvokable.sendEmailRequest newRequest = new SendOrderConfirmationInvokable.sendEmailRequest();
        newRequest.oOrderId = or2.id;
        List<SendOrderConfirmationInvokable.sendEmailRequest> newRequestList = new List<SendOrderConfirmationInvokable.sendEmailRequest>();
        newRequestList.add(newRequest);
        SendOrderConfirmationInvokable.createOrAddtoWorkOrders(newRequestList);
        Test.stopTest();
        
    }
}