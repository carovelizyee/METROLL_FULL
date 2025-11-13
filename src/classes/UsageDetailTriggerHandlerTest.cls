/**
 * Created by cveli on 8/3/2023.
 */

@IsTest
private class UsageDetailTriggerHandlerTest {
    @IsTest
    static void testBehavior() {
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

        test.startTest();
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
        //material2.Product_Catalog_Name__c = prod.Id;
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
        oli.Length_Inches__c = 120;

        Order_Line_Item__c oli2 = new Order_Line_Item__c();
        oli2.Order__c = order.Id;
        oli2.ProductID__c = prod.Id;
        //oli2.Work_Order_Number__c = testWo1.Id;
        oli2.Sales_Price__c = 100;
        oli2.Qty_Ordered__c = 5;
        oli2.Num_Qty_of_Pieces__c = 5;
        oli2.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli2.Order_Line_WO_Status__c = 'Work Order Created';
        oli2.Length_Inches__c = 180;
        insert new List<Order_Line_Item__c>{oli, oli2};

        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        //testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.id;
        insert testWo1;

        Coil_Usage__c coilUsage = new Coil_Usage__c();
        coilUsage.Work_Order_No__c = testWo1.Id;
        coilUsage.Coil_Id__c = inv.Id;
        coilUsage.Date_of_Use__c = Date.today();
        coilUsage.Employee_Name__c = 'Arballo, John';
        coilUsage.Linear_Feet_Used__c = 0;
        coilUsage.Linear_Feet_Scrapped__c = 0;
        coilUsage.Scrap_Type__c = 'Normal';
        coilUsage.Scrap_Usability__c = 'Usable';
        insert coilUsage;

        Bundle__c bundle = new Bundle__c();
        insert bundle;

        List<Bundle_Line_Item__c> blis = new List<Bundle_Line_Item__c>();
        Bundle_Line_Item__c bli = new Bundle_Line_Item__c();
        bli.Order_Line_Item__c = oli.Id;
        bli.Bundle__c = bundle.Id;
        blis.add(bli);


        Bundle_Line_Item__c bli2 = new Bundle_Line_Item__c();
        bli2.Order_Line_Item__c = oli2.Id;
        bli2.Bundle__c = bundle.Id;
        blis.add(bli2);
        //insert blis;

        List<Usage_Detail__c> usageDetails = new List<Usage_Detail__c>();

        Usage_Detail__c usageDetail = new Usage_Detail__c();
        usageDetail.Coil_Usage__c = coilUsage.id;
        usageDetail.Order_Line_Item__c = oli.id;
        usageDetail.Bundle_Line_Item__c = bli.id;
        usageDetail.Quantity__c = 1;



        Usage_Detail__c usageDetail2 = new Usage_Detail__c();
        usageDetail2.Coil_Usage__c = coilUsage.id;
        usageDetail2.Order_Line_Item__c = oli2.id;
        usageDetail2.Bundle_Line_Item__c = bli2.id;
        usageDetail2.Quantity__c = 2;



        insert usageDetail;
        //insert usageDetail2;
        usageDetail.Quantity__c = usageDetail.Quantity__c + 1;
        update usageDetail;
        test.stopTest();

        /*system.debug([SELECT id, name, Linear_Feet_Used__c  from Coil_Usage__c]);
        system.debug([SELECT id, name, Quantity__c  from Bundle_Line_Item__c]);*/
    }
}