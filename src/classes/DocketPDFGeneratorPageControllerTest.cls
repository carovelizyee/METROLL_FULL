@isTest
public class DocketPDFGeneratorPageControllerTest {

	private static testMethod void test() {
	    
        Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        
        insert account;
        
        Order order = new Order();
        order.AccountId = account.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        
        insert order;
        
        List<Id> recordIds = new List<Id>();
        recordIds.add(order.Id);
        
        
	    
        Test.startTest();
        Test.setCurrentPage(Page.DocketPDFGeneratorPage);
        
        apexpages.currentpage().getparameters().put('id', order.Id);
        apexpages.currentpage().getparameters().put('recordIds', JSON.serialize(recordIds));
        apexpages.currentpage().getparameters().put('templateName', 'Template');
        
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
        testWo1.Order_No_SF__c = order.id;
        insert testWo1;
        
        DocketPDFGeneratorPageController controller = new DocketPDFGeneratorPageController();
        
        controller.generate();
        controller.send();
        controller.save();
        controller.cancel();
        controller.getItems();
        
        Test.stopTest();
	}
 
    
}