@isTest
public with sharing class OrderLineItemTest {
    
    @isTest
    public static void Test_SortLineItems() {
        Gauge_Thickness__c gauge = new Gauge_Thickness__c();
        gauge.name = '12 GA';
        gauge.Thickness_In_Inch__c = .0800;
        insert gauge;
		Material__c mat = new Material__c();
        mat.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        mat.Product_is_Active__c = true;
        mat.Coil_Gauge__c = '12 GA';
        mat.Coil_Width__c = '16.000';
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
        prod1.Work_Order_Attachment_Required__c = true;
        Product2 prod2 = new Product2();
        prod2.Name = 'Test983744';
        prod2.IsActive = true;
        prod2.Family = 'PANEL';
        prod2.Sub_Family_1__c = 'OTHER';
        prod2.Material_Record_Type__c = 'MANUFACTURED';
        prod2.QuantityUnitOfMeasure = 'Each';
        prod2.Raw_Material_Assigned__c = mat.id;
        prod2.Trim_Girth__c = 0.108;
		Product2 prod3 = new Product2();
        prod3.Name = 'Test983745';
        prod3.IsActive = true;
        prod3.Family = 'SERVICES';
        prod3.Sub_Family_1__c = 'FREIGHT';
        prod3.Material_Record_Type__c = 'Not Applicable';
        prod3.QuantityUnitOfMeasure = 'Each';
        insert new List<product2> { prod1, prod2, prod3 };
            Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        //mat1.Product_Catalog_Name__c = prod1.Id;
        mat1.Product_is_Active__c = true;
        Material__c mat2 = new Material__c();
        mat2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat2.Product_Catalog_Name__c = prod2.Id;
        mat2.Product_is_Active__c = true;
        insert new List<Material__c> { mat1, mat2 }; 
        
        
            Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = a.id;
        insert cnt;
            Account a = new Account();
        a.Name = 'Test982632';
        a.Email__c = 'test873682@test.com';
        a.Default_Bill_to_Contact__c = cnt.Id;
        insert a;
        Order o = new Order();
        o.AccountId = a.Id;
        o.EffectiveDate = Date.today();
        o.Status = 'Draft';
        o.valCustomerPickupWillCall__c = true;
        o.Disable_Automatic_Line_Sorting__c = true;
        insert o;
        
        Order_Line_Item__c oli11 = new Order_Line_Item__c();
        oli11.Order__c = o.Id;
        oli11.ProductID__c = prod1.Id;
        oli11.Length_Feet__c = 20;
        oli11.Sales_Price__c = 10;
        Order_Line_Item__c oli12 = new Order_Line_Item__c();
        oli12.Order__c = o.Id;
        oli12.ProductID__c = prod1.Id;
        oli12.Length_Feet__c = 10;
        Order_Line_Item__c oli21 = new Order_Line_Item__c();
        oli21.Order__c = o.Id;
        oli21.ProductID__c = prod2.Id;
        oli21.Qty_Ordered__c = 20;
        Order_Line_Item__c oli22 = new Order_Line_Item__c();
        oli22.Order__c = o.Id;
        oli22.ProductID__c = prod2.Id;
        oli22.Qty_Ordered__c = 10;
        
        // Run the code
        Test.startTest();
        insert new List<Order_Line_Item__c> { oli11, oli12, oli21, oli22 };
            
        
        // Verify Results
        System.assertEquals(1, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli11.Id].Sort_Order__c);
        
        //Delete a line item
        delete oli12;
        
        
        
        //Undelete a line item
        undelete oli12;
        

        
        
        // Test sort turned off, add new item to bottom of list.
        o.Disable_Automatic_Line_Sorting__c = true;
        update o;
                Test.stopTest();
        Order_Line_Item__c oli23 = new Order_Line_Item__c();
        oli23.Order__c = o.Id;
        oli23.ProductID__c = prod2.Id;
        oli23.Qty_Ordered__c = 5;
        
        insert oli23;
        
        System.assertEquals(1, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli11.Id].Sort_Order__c);
        //System.assertEquals(2, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli12.Id].Sort_Order__c);
        //System.assertEquals(3, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli21.Id].Sort_Order__c);
        //System.assertEquals(4, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli22.Id].Sort_Order__c);
        //System.assertEquals(5, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli23.Id].Sort_Order__c);
        
    }
    @isTest
    public static void Test_Invoicing() {
        Gauge_Thickness__c gauge = new Gauge_Thickness__c();
        gauge.name = '12 GA';
        gauge.Thickness_In_Inch__c = .0800;
        insert gauge;
		Material__c mat = new Material__c();
        mat.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        mat.Product_is_Active__c = true;
        mat.Coil_Gauge__c = '12 GA';
        mat.Coil_Width__c = '16.000';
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
        Product2 prod2 = new Product2();
        prod2.Name = 'Test983744';
        prod2.IsActive = true;
        prod2.Family = 'PANEL';
        prod2.Sub_Family_1__c = 'OTHER';
        prod2.Material_Record_Type__c = 'MANUFACTURED';
        prod2.QuantityUnitOfMeasure = 'Each';
        prod2.Raw_Material_Assigned__c = mat.id;
        prod2.Trim_Girth__c = 0.108;
        prod2.Work_Order_Attachment_Required__c = true;
		Product2 prod3 = new Product2();
        prod3.Name = 'Test983745';
        prod3.IsActive = true;
        prod3.Family = 'SERVICES';
        prod3.Sub_Family_1__c = 'FREIGHT';
        prod3.Material_Record_Type__c = 'Not Applicable';
        prod3.QuantityUnitOfMeasure = 'Each';
        insert new List<product2> { prod1, prod2, prod3 };
            Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        //mat1.Product_Catalog_Name__c = prod1.Id;
        mat1.Product_is_Active__c = true;
        Material__c mat2 = new Material__c();
        mat2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat2.Product_Catalog_Name__c = prod2.Id;
        mat2.Product_is_Active__c = true;
        insert new List<Material__c> { mat1, mat2 }; 
    
        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = a.id;
        insert cnt;
            Account a = new Account();
        a.Name = 'Test982632';
        a.Email__c = 'test873682@test.com';
        a.Default_Bill_to_Contact__c = cnt.Id;
        insert a;

        OrderTriggerHandler.runOnceTrigger = true; // avoid some of the logic in triggers

        Order o = new Order();
        o.AccountId = a.Id;
        o.EffectiveDate = Date.today();
        o.Status = 'Draft';
        o.valCustomerPickupWillCall__c = true;
        o.Disable_Automatic_Line_Sorting__c = false;
        insert o;
        
        WorkOrder__c wo = new WorkOrder__c();
        wo.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        wo.Order_No_SF__c = o.Id;
        wo.Product_to_Manufacture__c = mat2.Id;
        wo.Status__c = 'New';
        wo.Customer_Account__c = a.Id;
        wo.Priority__c = 'Medium';
        insert wo;  
        
        Order_Line_Item__c oli11 = new Order_Line_Item__c();
        oli11.Order__c = o.Id;
        oli11.ProductID__c = prod1.Id;
        oli11.Length_Feet__c = 20;

        Order_Line_Item__c oli12 = new Order_Line_Item__c();
        oli12.Order__c = o.Id;
        oli12.ProductID__c = prod1.Id;
        oli12.Length_Feet__c = 10;
        
        Order_Line_Item__c oli21 = new Order_Line_Item__c();
        oli21.Order__c = o.Id;
        oli21.ProductID__c = prod2.Id;
        oli21.Qty_Ordered__c = 20;
        oli21.Work_Order_Number__c = wo.id;
        oli21.valMaterialID__c = mat2.id;
        Order_Line_Item__c oli22 = new Order_Line_Item__c();
        oli22.Order__c = o.Id;
        oli22.ProductID__c = prod2.Id;
        oli22.Qty_Ordered__c = 10;
        oli22.Work_Order_Number__c = wo.id;
        oli22.valMaterialID__c = mat2.id;
        OrderTriggerHandler.runOnceTrigger = true; // avoid some of the logic in triggers
        insert new List<Order_Line_Item__c> { oli11, oli12, oli21, oli22 };   
        
        Test.startTest();
        // Run the code
        Attachment oneAtt = new Attachment();
        oneAtt.ParentId = oli11.Id;
        oneAtt.Name = 'Test32534.txt';
        oneAtt.Body = Blob.valueOf('Test872352');
        insert oneAtt;
        
		oli22.Date_Order_Released__c = date.today();
        oli21.Date_Order_Released__c = date.today();
        oli12.Date_Order_Released__c = date.today();
        oli11.Date_Order_Released__c = date.today();
        oli11.Work_Order_Number__c = wo.Id;

        OrderTriggerHandler.runOnceTrigger = true; // avoid some of the logic in triggers
        update new List<Order_Line_Item__c> { oli11, oli12, oli21, oli22 };

        OrderLineItemHandler.ApplyBulkDiscounts(new Set<Id> { o.Id });
        Test.stopTest();
        
        Map<String, decimal> familyOrder = OrderLineItemHandler.familyOrder;
            
            
	}
    @isTest
    public static void expediteFeeTest(){
        Material__c material2 = new Material__c();
	    material2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        material2.Name = 'EXPEDITE FEE';
        Gauge_Thickness__c gauge = new Gauge_Thickness__c();
        gauge.name = '12 GA';
        gauge.Thickness_In_Inch__c = .0800;
        insert gauge;
		Material__c mat = new Material__c();
        mat.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        mat.Product_is_Active__c = true;
        mat.Coil_Gauge__c = '12 GA';
        mat.Coil_Width__c = '16.000';
        insert new List<Material__c> { mat, material2 }; 
        Product2 p1 = new Product2();
        p1.Name = 'EXPEDITE FEE';
        p1.IsActive = true;
        Product2 prod2 = new Product2();
        prod2.Name = 'Test983744';
        prod2.IsActive = true;
        prod2.Family = 'PANEL';
        prod2.Sub_Family_1__c = 'OTHER';
        prod2.Material_Record_Type__c = 'MANUFACTURED';
        prod2.QuantityUnitOfMeasure = 'Each';
        prod2.Raw_Material_Assigned__c = mat.id;
        prod2.Trim_Girth__c = 0.108;
        prod2.Work_Order_Attachment_Required__c = true;
        insert new List<product2> { p1, prod2};

        // Data setup
        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = a.id;
        insert cnt;
        Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        account.Default_Bill_to_Contact__c = cnt.Id;
        insert account;
        Test.startTest();
        Order order = new Order();
        order.AccountId = account.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
        order.Order_Projected_Due_Date__c = Date.today();
        order.Order_Due_Date__c = Date.today() - 1;
        order.Override_Due_Date__c = Date.today() - 4;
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
        

        Order_Line_Item__c oli = new Order_Line_Item__c();
        oli.Order__c = order.Id;
        oli.ProductID__c = prod2.Id;
        oli.Sales_Price__c = 100;
        oli.Qty_Ordered__c = 5;
        oli.Num_Qty_of_Pieces__c = 5;
        oli.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli.Order_Line_WO_Status__c = 'Work Order Created';
        oli.Length_Inches__c = 100;
        oli.Lead_Time_In_Days__c = 6;
        insert oli;

        oli.Lead_Time_In_Days__c = 5;
        update oli;

        Test.stopTest();
    }
    /**
    @isTest
	public static void TestGenerateInvoice() {
		
		Gauge_Thickness__c gauge = new Gauge_Thickness__c();
        gauge.name = '12 GA';
        gauge.Thickness_In_Inch__c = .0800;
        insert gauge;
		Material__c mat = new Material__c();
        mat.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        mat.Product_is_Active__c = true;
        mat.Coil_Gauge__c = '12 GA';
        mat.Coil_Width__c = '16.000';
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
        Product2 prod2 = new Product2();
        prod2.Name = 'Test983744';
        prod2.IsActive = true;
        prod2.Family = 'PANEL';
        prod2.Sub_Family_1__c = 'OTHER';
        prod2.Material_Record_Type__c = 'MANUFACTURED';
        prod2.QuantityUnitOfMeasure = 'Each';
        prod2.Raw_Material_Assigned__c = mat.id;
        prod2.Trim_Girth__c = 0.108;
		Product2 prod3 = new Product2();
        prod3.Name = 'Test983745';
        prod3.IsActive = true;
        prod3.Family = 'SERVICES';
        prod3.Sub_Family_1__c = 'FREIGHT';
        prod3.Material_Record_Type__c = 'Not Applicable';
        prod3.QuantityUnitOfMeasure = 'Each';
        insert new List<product2> { prod1, prod2, prod3 };
            Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        //mat1.Product_Catalog_Name__c = prod1.Id;
        mat1.Product_is_Active__c = true;
        Material__c mat2 = new Material__c();
        mat2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat2.Product_Catalog_Name__c = prod2.Id;
        mat2.Product_is_Active__c = true;
        insert new List<Material__c> { mat1, mat2 }; 

            Account a = new Account();
        a.Name = 'Test982632';
        a.Email__c = 'test873682@test.com';
        //a.Default_Bill_to_Contact__c = cnt.Id;
        insert a;
                    Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        cnt.AccountId = a.id;
        insert cnt;
        
        
        Order ord = new Order();
        ord.AccountId = a.Id;
        ord.Payment_Terms__c = 'Net 30 Days';
        ord.EffectiveDate = Date.today().addDays(-1);
        ord.Status = 'Created';
        ord.BillToContactId = cnt.Id;
        ord.Bill_To_CC_Emails__c ='test2@test.com';
        ord.valCustomerPickupWillCall__c = true;
        insert ord;        
     
        
        WorkOrder__c wo = new WorkOrder__c();
        wo.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        wo.Order_No_SF__c = ord.Id;
        wo.Product_to_Manufacture__c = mat2.Id;
        wo.Status__c = 'New';
        wo.Customer_Account__c = a.Id;
        wo.Priority__c = 'Medium';
        insert wo;        
        
        Order_Line_Item__c oli1 = new Order_Line_Item__c();
        oli1.Order__c = ord.Id;
        oli1.ProductID__c = prod1.Id;
        oli1.Work_Order_Number__c = wo.Id;        
        oli1.Sales_Price__c = 100;
        oli1.Qty_Ordered__c = 5;
        oli1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli1.Order_Line_WO_Status__c = 'Pending Work Order';
        Order_Line_Item__c oli2 = new Order_Line_Item__c();
        oli2.Order__c = ord.Id;
        oli2.ProductID__c = prod2.Id;
        oli2.Work_Order_Number__c = wo.Id;        
        oli2.Sales_Price__c = 100;
        oli2.Qty_Ordered__c = 5;
        oli2.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli2.Order_Line_WO_Status__c = 'Pending Work Order';
        Order_Line_Item__c oli3 = new Order_Line_Item__c();
        oli3.Order__c = ord.Id;
        oli3.ProductID__c = prod3.Id;
        oli3.Work_Order_Number__c = wo.Id;        
        oli3.Sales_Price__c = 100;
        oli3.Qty_Ordered__c = 5;
        oli3.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli3.Order_Line_WO_Status__c = 'Pending Work Order';
        
		// Run the code
		Test.startTest();
		
        insert new List<Order_Line_Item__c> { oli1, oli2, oli3 };
              
		
        oli1.Date_Order_Released__c = date.today();
        oli2.Date_Order_Released__c = date.today();
        oli3.Date_Order_Released__c = date.today();
        update new List<Order_Line_Item__c> { oli1, oli2, oli3 };
		Test.stopTest();
		

	}**/
    

    static testMethod void Test_setFieldsFromOrderLineItem(){

        // Data setup
        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = a.id;
        insert cnt;
        Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        account.Default_Bill_to_Contact__c = cnt.Id;
        insert account;
        
        Order order = new Order();
        order.AccountId = account.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
        order.Tax_Exempt_Order__c = true;
        insert order;

        Product2 prod = new Product2();
        prod.Name = 'Test834743';
        prod.IsActive = true;
        insert prod;

        Material__c material = new Material__c();
        material.Name = 'test';
        material.Coil_Gauge__c = '16 GA';
        material.Coil_Width__c = '10.500';
        material.Coil_Paint_System__c = 'Polyester';
        material.Coil_Color__c = 'Economy Light Beige';
        material.Coil_Grade__c = '30 GR';
        material.Coil_Substrate__c = 'Aluminium';
        material.Coil_Speciality_Finish__c = 'Embossed';
        
        Material__c material2 = new Material__c();
        material2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        material2.Name = 'test2';
        material2.Product_Catalog_Name__c = prod.Id;
        insert new List<Material__c> {material, material2};
        
        Coil_Requirement__c req = new Coil_Requirement__c();
        req.vProductID__c = prod.Id;
        req.valMaterialID__c = material.Id;
        insert req;

        Coil_Inventory__c inv = new Coil_Inventory__c();
        inv.Material_Name__c = material.Id;
        inv.Coil_Used_Completely__c = false;
        inv.Estimated_Linear_Ft__c = 10;
        inv.Coil_Cost__c = 10;
        inv.Coil_Weight__c = 10;
        Coil_Inventory__c inv2 = new Coil_Inventory__c();
        inv2.Material_Name__c = material.Id;
        inv2.Coil_Used_Completely__c = false;
        inv2.Estimated_Linear_Ft__c = 1000;
        inv2.Coil_Cost__c = 10;
        inv2.Coil_Weight__c = 10;
        insert new List<Coil_Inventory__c> { inv, inv2 };


        Order_Line_Item__c oli = new Order_Line_Item__c();
        oli.Order__c = order.Id;
        oli.ProductID__c = prod.Id;
        //oli.Work_Order_Number__c = testWo1.Id;
        oli.Sales_Price__c = 100;
        oli.Qty_Ordered__c = 5;
        oli.Num_Qty_of_Pieces__c = 5;
        oli.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli.Order_Line_WO_Status__c = 'Work Order Created';
        oli.Length_Inches__c = 100;
        oli.Order_Line_Description__c = 'test1';
        insert oli;

        // Run the code
        Test.startTest();

        Bundle__c bundle = new Bundle__c();
        insert bundle;

        Bundle_Line_Item__c bli = new Bundle_Line_Item__c();
        bli.Order_Line_Item__c = oli.Id;
        bli.Bundle__c = bundle.Id;
        bli.Quantity__c = 50;
        
        insert bli;
        
        Test.stopTest();

        oli.Order_Line_Description__c = 'test2';
        update oli;

        String result = [SELECT Order_Line_Item_Description__c FROM Bundle_Line_Item__c WHERE Id =: bli.Id LIMIT 1].Order_Line_Item_Description__c;
        System.assertEquals('test2', result);
    }

     static testMethod void Test_setFieldsOnBundle(){

        // Data setup
        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = a.id;
        insert cnt;
        Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        account.Default_Bill_to_Contact__c = cnt.Id;
        insert account;
        
        Order order = new Order();
        order.AccountId = account.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
        order.Tax_Exempt_Order__c = true;
        insert order;

        Product2 prod = new Product2();
        prod.Name = 'Test834743';
        prod.IsActive = true;
        insert prod;

        Material__c material = new Material__c();
        material.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        material.Product_Catalog_Name__c = prod.Id;
        material.Product_is_Active__c = true;
        insert new List<Material__c> { material };  

        WorkOrder__c wo = new WorkOrder__c();
        wo.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        wo.Order_No_SF__c = order.Id;
        wo.Product_to_Manufacture__c = material.Id;
        wo.Status__c = 'New';
        wo.Customer_Account__c = account.Id;
        wo.Priority__c = 'Medium';
        wo.Delivery_Area__c = 'Bakersfield';
        wo.sk_Qty_to_Make__c = 1;
        wo.Work_Order_Due_Date__c = Date.today().addDays(7);
        wo.Machine__c = 'EconoRib Roll Former';
        wo.Pre_Step_Machine__c = 'Bradbury Panther Club Slitter';
        insert wo;           

        Order_Line_Item__c oli = new Order_Line_Item__c();
        oli.Order__c = order.Id;
        oli.ProductID__c = prod.Id;
        oli.Work_Order_Number__c = wo.Id;
        oli.Sales_Price__c = 100;
        oli.Qty_Ordered__c = 5;
        oli.Num_Qty_of_Pieces__c = 5;
        oli.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli.Order_Line_WO_Status__c = 'Work Order Created';
        oli.Length_Inches__c = 100;
        insert oli;

        Bundle__c bundle = new Bundle__c();
        insert bundle;

        Bundle_Line_Item__c bli = new Bundle_Line_Item__c();
        bli.Order_Line_Item__c = oli.Id;
        bli.Bundle__c = bundle.Id;
        bli.Quantity__c = 5;
        
        insert bli;

        // Run the code
        Test.startTest();

        oli.Length_Inches__c = 120;
        update oli;
        
        Test.stopTest();

        Bundle__c result = [SELECT Machine__c, Pre_Step_Machine__c, Total_Linear_Ft_Used__c FROM Bundle__c WHERE Id =: bundle.Id LIMIT 1];
        oli = [SELECT Total_Length_in_Inches__c FROM Order_Line_Item__c WHERE Id =: oli.Id LIMIT 1];
        System.assertEquals(wo.Machine__c, result.Machine__c);
        System.assertEquals(wo.Pre_Step_Machine__c, result.Pre_Step_Machine__c);
        System.assertEquals((oli.Total_Length_in_Inches__c * bli.Quantity__c) / 12, result.Total_Linear_Ft_Used__c);

    }
}