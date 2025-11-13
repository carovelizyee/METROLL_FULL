@isTest
public class BundleLineItemBackfillBatchTest {

    @isTest
    static void testBatchUpdateBundleLineItems() {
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

        oli.Order_Line_Description__c = 'test1 Number of Pieces: 60';
        update oli;

        Bundle__c bundle = new Bundle__c();
        insert bundle;

        Bundle_Line_Item__c bli = new Bundle_Line_Item__c();
        bli.Order_Line_Item__c = oli.Id;
        bli.Bundle__c = bundle.Id;
        bli.Quantity__c = 50;
        
        insert bli;

        // Run the batch class
        Test.startTest();
        BundleLineItemBackfillBatch batch = new BundleLineItemBackfillBatch();
        Database.executeBatch(batch, 200);
        Test.stopTest();

        // Verify results
        bli = [SELECT Id, Order_Line_Item_Description__c FROM Bundle_Line_Item__c WHERE Id =: bli.Id LIMIT 1];
        System.assertEquals('test1', bli.Order_Line_Item_Description__c);
        
    }
}