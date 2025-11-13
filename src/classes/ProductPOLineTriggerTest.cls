@isTest
public class ProductPOLineTriggerTest {
    @isTest
    public static void Test_ProductPOLine() {
		
		// Data setup
		List<Product_Family_Order__mdt> mdts = [SELECT Family__c, Order__c FROM Product_Family_Order__mdt ORDER BY Order__c ASC];
        
        Product2 p1 = new Product2();
        p1.Name = 'Test983731';
        p1.Family = mdts[0].Family__c;
        p1.IsActive = true;
        Product2 p2 = new Product2();
        p2.Name = 'Test983732';
        p2.Family = mdts[1].Family__c;
        p2.IsActive = true;
        insert new List<Product2> { p1, p2 };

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
        material2.Product_Catalog_Name__c = p1.Id;
        insert material2;
        
        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        insert cnt;

        Account a = new Account();
        a.Name = 'Test982632';
        a.Email__c = 'test873682@test.com';
        a.recordtypeid = '01246000000hQWB';
        a.Default_Bill_to_Contact__c = cnt.Id;
        insert a;   
        
        Purchase_Order__c po = new Purchase_Order__c();
        po.recordtypeid = '01246000000hrgF';
        po.Name = 'TEST 123';
        po.Vendor_Account_Name__c = a.id;
        insert po;
        
        Product_PO_Line__c PLI = new Product_PO_Line__c();
        PLI.PO_Line_Status__c = 'Ordered';
        PLI.Metroll_PO_Number__c = po.id;
        PLI.Material_Name__c = material.Id;
		PLI.Qty_Ordered__c = 10;  
        PLI.Unit_Price__c = 10;
        insert PLI;
    }

    @isTest
    public static void Test_WorkOrderStatusUpdatedToCompleted() {
        Material__c mat = new Material__c();
        mat.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        mat.Product_is_Active__c = true;
        insert new List<Material__c> { mat }; 
		// Data setup
		Product2 prod1 = new Product2();
        prod1.Name = 'Test983743';
        prod1.IsActive = true;
        prod1.Family = 'PANEL';
        prod1.Sub_Family_1__c = 'OTHER';
        prod1.Material_Record_Type__c = 'MANUFACTURED';
        prod1.QuantityUnitOfMeasure = 'Each';
        prod1.Raw_Material_Assigned__c = mat.id;
        insert new List<product2> { prod1 };
        
        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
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
        
        
        Order ord = new Order();
        ord.AccountId = acc.Id;
        ord.Payment_Terms__c = 'Net 30 Days';
        ord.EffectiveDate = Date.today().addDays(-1);
        ord.Status = 'Created';
        ord.BillToContactId = cnt.Id;
        ord.Bill_To_CC_Emails__c ='test2@test.com';
        ord.valCustomerPickupWillCall__c = true;
        ord.Ship_or_Pick_Up_Date__c = Date.today();
        insert ord; 
             
        
        Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat1.Product_Catalog_Name__c = prod1.Id;
        mat1.Product_is_Active__c = true;
        insert new List<Material__c> { mat1 };        
        
        WorkOrder__c wo = new WorkOrder__c();
        wo.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        // wo.Order_No_SF__c = ord.Id;
        wo.Product_to_Manufacture__c = mat1.Id;
        wo.Status__c = 'New';
        wo.Customer_Account__c = acc.Id;
        wo.Priority__c = 'Medium';
        wo.Delivery_Area__c = 'Bakersfield';
        insert wo;          
        
        Account vendorAcc = new Account();
        vendorAcc.Name = 'Test943t332';
        vendorAcc.Email__c = 'test8y5y3yge2@test.com';
        vendorAcc.Default_Bill_to_Contact__c = cnt.id;
        vendorAcc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Vendor').getRecordTypeId();
        insert vendorAcc; 

        Purchase_Order__c po = new Purchase_Order__c();
        po.Name = 'Test146223';
        po.Vendor_Account_Name__c = vendorAcc.id;
        insert po;
        
        Product_PO_Line__c line = new Product_PO_Line__c();
        line.Metroll_PO_Number__c = po.Id;
        line.Material_Name__c = mat1.Id;
        line.Qty_Ordered__c = 1;
        line.PO_Line_Status__c = 'Ordered';
        insert line;

        Order_Line_Item__c oli1 = new Order_Line_Item__c();
        oli1.Order__c = ord.Id;
        oli1.ProductID__c = prod1.Id;
        oli1.Work_Order_Number__c = wo.Id;        
        oli1.Sales_Price__c = 100;
        oli1.Qty_Ordered__c = 5;
        oli1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli1.Order_Line_WO_Status__c = 'Pending Work Order';
        oli1.Product_PO_Line_ID__c = line.Id;
        insert new List<Order_Line_Item__c> { oli1 };

        Test.startTest();
        line.PO_Line_Status__c = 'Received';
        update line;
        Test.stopTest(); 

        // System.assert([SELECT Status__c FROM WorkOrder__c WHERE Id = :wo.Id].Status__c == 'Completed');
    }

}