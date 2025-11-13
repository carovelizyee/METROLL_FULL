/**
 * Created by cveli on 3/10/2025.
 */

@IsTest
private class PurchaseOrderItemsControllerTest{

    @TestSetup
    static void makeData() {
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
        insert new List<Product2>{
                p1, p2
        };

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

        Account customer = new Account();
        customer.Name = 'Test982632';
        customer.Email__c = 'test873682@test.com';
        customer.Default_Bill_to_Contact__c = cnt.Id;
        customer.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        insert customer;

        Order order = new Order();
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.Name = 'Test Order';
        order.AccountId = customer.Id;
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
        insert order;

        Product2 prod = new Product2();
        prod.Name = 'Test834743';
        prod.IsActive = true;
        insert prod;


        // Create test Order Line Items
        List<Order_Line_Item__c> orderLineItems = new List<Order_Line_Item__c>();
        Order_Line_Item__c oli = new Order_Line_Item__c();
        oli.Order__c = order.Id;
        oli.ProductID__c = prod.Id;
        oli.Sales_Price__c = 100;
        oli.Qty_Ordered__c = 5;
        oli.Num_Qty_of_Pieces__c = 5;
        oli.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli.Length_Inches__c = 100;
        oli.Order_Line_Description__c = 'Test Description ';
        oli.Sort_Order__c = 0 ;
        oli.Qty_Ordered__c = 10;
        oli.Sales_Price__c = 100.00;
        oli.Create_PO__c = true;
        oli.Order_Line_WO_Status__c = 'Pending Work Order';
        oli.Outsourced_Product__c = true;
        orderLineItems.add(oli);
        insert orderLineItems;

        Account vendor = new Account();
        vendor.Name = 'TestVendor';
        vendor.Email__c = 'testVender@test.com';
        vendor.Default_Bill_to_Contact__c = cnt.Id;
        vendor.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Vendor').getRecordTypeId();
        insert vendor;


        Purchase_Order__c po = new Purchase_Order__c();
        po.RecordTypeId = Schema.SObjectType.Purchase_Order__c.getRecordTypeInfosByName().get('Product PO').getRecordTypeId();
        po.Name = 'TEST 123';
        po.Vendor_Account_Name__c = vendor.Id;
        insert po;

        Product_PO_Line__c PLI = new Product_PO_Line__c();
        PLI.PO_Line_Status__c = 'Ordered';
        PLI.Metroll_PO_Number__c = po.Id;
        PLI.Material_Name__c = material.Id;
        PLI.Qty_Ordered__c = 10;
        PLI.Unit_Price__c = 10;
        PLI.OLI_Id__c = oli.Id;
        insert PLI;


    }
    @IsTest
    static void testBehavior(){
        Product_PO_Line__c PLI = [SELECT Id, OLI_Id__c, Name, Material_Name__c, Material_Name_fx__c, Qty_Ordered__c, NET_Qty_on_Order__c, Unit_Price__c, U_M__c, Line_Item_Total__c, PO_Line_Status__c, Description__c from Product_PO_Line__c LIMIT 1];
        PurchaseOrderDraftValues podv = new PurchaseOrderDraftValues(PLI);

        Purchase_Order__c po = [SELECT Id from Purchase_Order__c LIMIT 1];
        PurchaseOrderItemsController.getOrderLineItems(po.Id);
        PurchaseOrderItemsController.getOrderLineItems2(po.Id);
        PurchaseOrderItemsController.getOLI(po.Id);

    }
}