@isTest
public class BundleTriggerHandlerTest {
    @isTest
    static void testHandleBeforeInsert() {
        // Create test data
        
        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        insert cnt;

        Account acc = new Account();
        acc.Name = 'Test932623';
        acc.Terms__c = 'Net 30 Days';
        acc.Email__c = 'test873682@test.com';
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        acc.Default_Bill_to_Contact__c = cnt.Id;
        insert acc;

        cnt.accountId = acc.Id;
        update cnt;

        Order ord = new Order();
        ord.AccountId = acc.Id;
        ord.Payment_Terms__c = 'Net 30 Days';
        ord.EffectiveDate = Date.today().addDays(-1);
        ord.Status = 'Created';
        ord.BillToContactId = cnt.Id;
        ord.Bill_To_CC_Emails__c ='test2@test.com';
        ord.valCustomerPickupWillCall__c = true;
        insert ord;   

        Schedule_Loading_Event__c testLoadingEvent = new Schedule_Loading_Event__c(
            Loader_Finished_Loading__c = null
        );
        insert testLoadingEvent;

        Order_To_Loading_Event__c testOrderToLoadingEvent = new Order_To_Loading_Event__c(
            Order__c = ord.Id,
            Schedule_Loading_Event__c = testLoadingEvent.Id
        );
        insert testOrderToLoadingEvent;

        Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        mat1.Product_is_Active__c = true;
        Material__c mat2 = new Material__c();
        mat2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        mat2.Product_is_Active__c = true;
        insert new List<Material__c> { mat1, mat2 };

        WorkOrder__c workOrder = new WorkOrder__c();
        workOrder.Needed_Coil_Name__c = mat1.Id;
        workOrder.Status__c = 'Inventory Hold';
        workOrder.Product_to_Manufacture__c = mat2.Id;
        insert workOrder;

        // Create a new bundle
        Bundle__c newBundle = new Bundle__c(
            Order__c = ord.Id,
            WorkOrder__c = workOrder.Id,
            Picked_Up__c = false
        );

        test.startTest();
            insert newBundle;
            newBundle.Picked_Up__c = true;
            newBundle.File_Uploaded__c = true;
            update newBundle;
        test.stopTest();
    }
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

        bli.Quantity__c = 60;
        update bli;

        orderLi = [SELECT Id, Quantity_Manufactured__c From Order_Line_Item__c Where Id =: oli.Id];
        System.assertEquals(60, orderLi.Quantity_Manufactured__c);

        bli.Order_Line_Item__c = oli2.Id;
        update bli;
        
        bundle.Picked_Up__c = true;
        update bundle;

        orderLi = [SELECT Id, Quantity_Manufactured__c From Order_Line_Item__c Where Id =: oli.Id];
        System.assertEquals(0, orderLi.Quantity_Manufactured__c);
        Order_Line_Item__c orderLi2 = [SELECT Id, Quantity_Manufactured__c From Order_Line_Item__c Where Id =: oli2.Id];
        System.assertEquals(60, orderLi2.Quantity_Manufactured__c);

        delete bli;
        orderLi2 = [SELECT Id, Quantity_Manufactured__c From Order_Line_Item__c Where Id =: oli2.Id];
        System.assertEquals(0, orderLi2.Quantity_Manufactured__c);


        Test.stopTest();
    }
}