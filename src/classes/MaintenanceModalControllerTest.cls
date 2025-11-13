@isTest
public class MaintenanceModalControllerTest {

    @isTest
    public static void test_updateWorkOrder() {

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
        //or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.Confirmation_Email_Sent__c = null;
        or2.Status = 'In Progress';
        or2.Number_of_WorkOrder_on_Hold__c = 0;
        or2.Release_Order_into_Production__c =true;
        or2.valCustomerPickupWillCall__c = true;
        insert or2; 

        Material__c mat= new Material__c();
        mat.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat.Product_is_Active__c = true;
        insert mat ;

        WorkOrder__c workOrder = new WorkOrder__c();
        workOrder.Status__c = 'New';
        workOrder.Customer_Account__c=acc.id;
        workOrder.Priority__c ='Medium';
        workOrder.Product_to_Manufacture__c=mat.id;
        workOrder.Order_No_SF__c= or2.Id;    
        workOrder.RecordTypeId = '01246000000hrhpAAA';
        insert workOrder;

        Test.startTest();

        String result = MaintenanceModalController.updateWorkOrderToComplete(workOrder.Id);

        Test.stopTest();

        System.assertEquals('Success', result);

    }
}