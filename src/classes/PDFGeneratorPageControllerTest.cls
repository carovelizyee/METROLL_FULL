@isTest
public class PDFGeneratorPageControllerTest {

	private static testMethod void test() {

        Contact contact = new Contact();
        contact.FirstName = 'Test';
        contact.LastName = 'User';
        contact.Email = 'test@tes.com';
        contact.Phone = '1234567890';
        insert contact;

	    Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        account.Default_Bill_to_Contact__c = contact.Id;
        insert account;
        
        Order order = new Order();
        order.AccountId = account.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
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
	    
        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.id;
        insert testWo1;
	    
        
        List<Id> recordIds = new List<Id>();
        recordIds.add(testWo1.Id);
	    
        Test.startTest();
        Test.setCurrentPage(Page.PDFGeneratorPage);
        
        apexpages.currentpage().getparameters().put('id', testWo1.Id);
        apexpages.currentpage().getparameters().put('recordTypeId', Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Stock Keeping').getRecordTypeId());
        apexpages.currentpage().getparameters().put('recordIds', JSON.serialize(recordIds));
        
        PDFGeneratorPageController controller = new PDFGeneratorPageController();

        
        controller.generate();
        controller.send();
        controller.save();
        controller.cancel();
        controller.getItems();
        
        Test.stopTest();
	}

    private static testMethod void test2() {

        Contact contact = new Contact();
        contact.FirstName = 'Test';
        contact.LastName = 'User';
        contact.Email = 'test@tes.com';
        contact.Phone = '1234567890';
        insert contact;

        Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        account.Default_Bill_to_Contact__c = contact.Id;
        insert account;

        Order order = new Order();
        order.AccountId = account.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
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

        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.id;
        insert testWo1;


        Account vendor = new Account();
        vendor.Name = 'vendor';
        vendor.Email__c = 'vendor@test.com';
        vendor.Default_Bill_to_Contact__c = contact.Id;
        vendor.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Vendor').getRecordTypeId();
        insert vendor;

        Purchase_Order__c po = new Purchase_Order__c();
        po.Name = 'test po';
        po.Vendor_Account_Name__c = vendor.Id;
        insert po;

        Product_PO_Line__c poli = new Product_PO_Line__c();
        poli.Metroll_PO_Number__c = po.Id;
        poli.Material_Name__c = material.Id;
        poli.Unit_Price__c = 0;
        insert poli;

        List<Id> recordIds = new List<Id>();
        recordIds.add(testWo1.Id);

        Test.startTest();
        Test.setCurrentPage(Page.PDFGeneratorPage);

        apexpages.currentpage().getparameters().put('id', po.Id);
        //apexpages.currentpage().getparameters().put('recordTypeId', Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Stock Keeping').getRecordTypeId());
        //apexpages.currentpage().getparameters().put('recordIds', JSON.serialize(recordIds));

        PDFGeneratorPageController controller = new PDFGeneratorPageController();
        controller.getPOLineswithoutZero();

        //controller.generate();
        //controller.send();
        //controller.save();
        //controller.cancel();
        //controller.getItems();

        Test.stopTest();
    }

}