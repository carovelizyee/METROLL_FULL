@isTest
public class PDFGeneratorListTest {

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
	    
	    List <WorkOrder__c> lst = new List<WorkOrder__c>();
 
        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.id;
        lst.add(testWo1);
        
        WorkOrder__c testWo2 = new WorkOrder__c();
        testWo2.sk_Qty_to_Make__c = 10;
        testWo2.Needed_Coil_Name__c = material.Id;
        testWo2.Product_to_Manufacture__c = material2.Id;
        testWo2.Order_No_SF__c = order.id;
        lst.add(testWo2);
        
        insert lst;
        
        Test.startTest();
        Test.setCurrentPage(Page.PDFGeneratorListWorkOrder);
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(lst);
        stdSetController.setSelected(lst);
        PDFGeneratorList ext = new PDFGeneratorList(stdSetController);
        ext.doSomething();
        
        
        
        Test.stopTest();
	}

}