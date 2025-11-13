@isTest
public class BundleLineItemTriggerHandlerTest {

    static testMethod void bliToOliRollupsTest(){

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

        Order_Line_Item__c oli2 = new Order_Line_Item__c();
        oli2.Order__c = order.Id;
        oli2.ProductID__c = prod.Id;
        //oli2.Work_Order_Number__c = testWo1.Id;
        oli2.Sales_Price__c = 100;
        oli2.Qty_Ordered__c = 5;
        oli2.Num_Qty_of_Pieces__c = 5;
        oli2.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli2.Order_Line_WO_Status__c = 'Work Order Created';
        oli2.Length_Inches__c = 100;
        insert new List<Order_Line_Item__c>{oli, oli2};

        // Run the code
        Test.startTest();

        Bundle__c bundle = new Bundle__c();
        insert bundle;

        Bundle_Line_Item__c bli = new Bundle_Line_Item__c();
        bli.Order_Line_Item__c = oli.Id;
        bli.Bundle__c = bundle.Id;
        bli.Quantity__c = 50;
        
        insert bli;

        Order_Line_Item__c orderLi = [SELECT Id, Quantity_Manufactured__c From Order_Line_Item__c Where Id =: oli.Id];
        System.assertEquals(50, orderLi.Quantity_Manufactured__c);

        bundle = [SELECT Id, Number_of_Pieces_in_the_Bundle__c, Length_of_Longest_Piece__c FROM Bundle__c WHERE Id =: bundle.Id];
        System.assertEquals(50, bundle.Number_of_Pieces_in_the_Bundle__c);
        System.assertEquals(oli.Length_Inches__c / 12, bundle.Length_of_Longest_Piece__c); // check longest linear foot after insert

        bli.Quantity__c = 60;
        update bli;

        bundle = [SELECT Id, Number_of_Pieces_in_the_Bundle__c, Length_of_Longest_Piece__c FROM Bundle__c WHERE Id =: bundle.Id];
        System.assertEquals(60, bundle.Number_of_Pieces_in_the_Bundle__c);
        System.assertEquals(oli.Length_Inches__c / 12, bundle.Length_of_Longest_Piece__c); // check longest linear foot after update

        orderLi = [SELECT Id, Quantity_Manufactured__c From Order_Line_Item__c Where Id =: oli.Id];
        System.assertEquals(60, orderLi.Quantity_Manufactured__c);

        bli.Order_Line_Item__c = oli2.Id;
        update bli;

        orderLi = [SELECT Id, Quantity_Manufactured__c From Order_Line_Item__c Where Id =: oli.Id];
        System.assertEquals(0, orderLi.Quantity_Manufactured__c);
        Order_Line_Item__c orderLi2 = [SELECT Id, Quantity_Manufactured__c From Order_Line_Item__c Where Id =: oli2.Id];
        System.assertEquals(60, orderLi2.Quantity_Manufactured__c);

        delete bli;
        orderLi2 = [SELECT Id, Quantity_Manufactured__c From Order_Line_Item__c Where Id =: oli2.Id];
        System.assertEquals(0, orderLi2.Quantity_Manufactured__c);

        bundle = [SELECT Id, Number_of_Pieces_in_the_Bundle__c, Length_of_Longest_Piece__c FROM Bundle__c WHERE Id =: bundle.Id];
        System.assertEquals(0, bundle.Number_of_Pieces_in_the_Bundle__c);
        
        Test.stopTest();
    }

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
        insert oli;

        oli.Order_Line_Description__c = 'test1';
        update oli;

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

        String result = [SELECT Order_Line_Item_Description__c FROM Bundle_Line_Item__c WHERE Id =: bli.Id LIMIT 1].Order_Line_Item_Description__c;
        System.assertEquals('test1', result);

        oli.Order_Line_Description__c = 'test2';
        update oli;

        result = [SELECT Order_Line_Item_Description__c FROM Bundle_Line_Item__c WHERE Id =: bli.Id LIMIT 1].Order_Line_Item_Description__c;
        System.assertEquals('test2', result);
    }


    static testMethod void Test_setMachineFieldsOnBundle(){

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

        Bundle__c result = [SELECT Machine__c, Pre_Step_Machine__c, Total_Linear_Ft_Used__c FROM Bundle__c WHERE Id =: bundle.Id LIMIT 1];
        System.assertEquals(wo.Machine__c, result.Machine__c);
        System.assertEquals(wo.Pre_Step_Machine__c, result.Pre_Step_Machine__c);
        System.assertEquals((oli.Length_Inches__c * bli.Quantity__c) / 12, result.Total_Linear_Ft_Used__c);

    }
}