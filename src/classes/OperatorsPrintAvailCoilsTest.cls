@isTest
public class OperatorsPrintAvailCoilsTest {

	private static testMethod void test() {
	    Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = acc.id;
        insert cnt;

        Account account = new Account();
        account.Name = 'Test982632';
        account.Email__c = 'test873682@test.com';
        account.ShippingCity = 'San Diego';
        account.ShippingStreet = '123 Street Test';
        account.ShippingStateCode = 'CA';
        account.ShippingPostalCode = '92020';
        account.BillingCity = 'San Diego';
        account.BillingStreet = '123 Street Test';
        account.BillingStateCode = 'CA';
        account.BillingPostalCode = '92020';
        account.Overdue_Invoices__c = true;
        account.Default_Bill_to_Contact__c = cnt.Id;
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
 
		Material__c material = new Material__c();
	    material.Name = 'test';
	    material.Coil_Gauge__c = '16 GA';
	    material.Coil_Width__c = '10.500';
	    material.Coil_Paint_System__c = 'Polyester';
	    material.Coil_Color__c = 'Economy Light Beige';
	    material.Coil_Grade__c = '30 GR';
	    material.Coil_Substrate__c = 'Aluminium';
	    material.Coil_Speciality_Finish__c = 'Embossed';
	    
	    insert material;
	    
	    Material__c material2 = new Material__c();
	    material2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
	    material2.Name = 'SCRAP-COIL';
	    
	    insert material2;
	    
        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.id;
        insert testWo1;
        
        Test.startTest();
        Test.setCurrentPage(Page.OperatorsPrintPDFGenerator);
        
        apexpages.currentpage().getparameters().put('id', testWo1.Id);
        apexpages.currentpage().getparameters().put('recordIds', JSON.serialize(recordIds));
        apexpages.currentpage().getparameters().put('templateName', 'Template');
        
        OperatorsPrintAvailCoils controller = new OperatorsPrintAvailCoils();

        
        Test.stopTest();
	}
}