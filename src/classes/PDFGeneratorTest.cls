@isTest
public class PDFGeneratorTest {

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
        Test.setCurrentPage(Page.PDFGenerator);
        
        apexpages.currentpage().getparameters().put('id', order.Id);
        apexpages.currentpage().getparameters().put('recordIds', JSON.serialize(recordIds));
        apexpages.currentpage().getparameters().put('templateName', 'Template');
        
        /*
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
	    material2.Name = 'test2';
	    
	    insert material2;
	    
        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Product_to_Manufacture__c = material2.Id;
        insert testWo1;
        
        List<Id> recordIds = new List<Id>();
        recordIds.add(testWo1.Id);
	    
        Test.startTest();
        Test.setCurrentPage(Page.PDFGenerator);
        
        apexpages.currentpage().getparameters().put('id', testWo1.Id);
        apexpages.currentpage().getparameters().put('recordIds', JSON.serialize(recordIds));
        apexpages.currentpage().getparameters().put('templateName', 'Template');
		*/
        
        PDFGenerator controller = new PDFGenerator();
        
        Test.stopTest();
	}

}