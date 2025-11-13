@isTest
public class OperatorsWorkOrderDetailsTest {
    
    @isTest
    public static void Test1() {
        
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
        insert material;
        
        Material__c material2 = new Material__c();
        material2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        material2.Name = 'test2';
        material2.Product_Catalog_Name__c = prod.Id;
        insert material2;
        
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
        
        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.id;
        
        insert testWo1;
        // Run the code
        

        Order_Line_Item__c oli = new Order_Line_Item__c();
        oli.Order__c = order.Id;
        oli.ProductID__c = prod.Id;
        oli.Work_Order_Number__c = testWo1.Id;
        oli.Sales_Price__c = 100;
        oli.Qty_Ordered__c = 5;
        oli.Num_Qty_of_Pieces__c = 5;
        oli.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli.Order_Line_WO_Status__c = 'Work Order Created';
        oli.Length_Inches__c = 100;
        Test.startTest();
        insert oli;
        
        OperatorsWorkOrderDetails ctrl = new OperatorsWorkOrderDetails(new ApexPages.StandardController(testWo1));
        ctrl.AddCoilUsage();
        //ctrl.usages[0].usage.Coil_ID__c = inv.Id;
        ctrl.CoilIdChanged();
        ctrl.usages[0].usage.Linear_Feet_Used__c = 0;
        ctrl.usages[0].usage.Employee_Name__c = Coil_Usage__c.Employee_Name__c.getDescribe().getPicklistValues()[0].getValue();
        ctrl.usages[0].usage.Date_of_Use__c = Date.today();
        ctrl.usages[0].usage.Linear_Feet_Used__c = 0;
        ctrl.usages[0].usage.Employee_Name__c = Coil_Usage__c.Employee_Name__c.getDescribe().getPicklistValues()[0].getValue();
        ctrl.usages[0].usage.Date_of_Use__c = Date.today();
        ApexPages.currentPage().getParameters().put('guid', ctrl.usages[0].guid);
        ctrl.RemoveCoilUsage();
        ctrl.SaveCoilUsages();
        //ctrl.GoToPrint();
        Test.stopTest();

    }

    @isTest 
    public static void Test2() {
          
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
        
        OrderTriggerHandler.runOnceTrigger = true; // avoid some of the logic in triggers
        Order order = new Order();
        order.AccountId = account.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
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
        insert material;
        
        Material__c material2 = new Material__c();
        material2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        material2.Name = 'test2';
        material2.Product_Catalog_Name__c = prod.Id;
        insert material2;
        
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
        
        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.id;
        insert testWo1;

        Coil_Usage__c coUs = new Coil_Usage__c(
            Work_Order_No__c = testWo1.Id,
            Coil_Id__c = inv.Id,
            Date_of_Use__c = Date.today(),
            Employee_Name__c = 'Navarro, Manuel',
            Linear_Feet_Used__c = 1,
            Linear_Feet_Scrapped__c = 1,
            Scrap_Type__c = 'Normal',
            Scrap_Usability__c = 'Usable'
        );
        insert coUs;
        
        Order_Line_Item__c oli = new Order_Line_Item__c();
        oli.Order__c = order.Id;
        oli.ProductID__c = prod.Id;
        oli.Work_Order_Number__c = testWo1.Id;
        oli.Sales_Price__c = 100;
        oli.Qty_Ordered__c = 5;
        oli.Quantity_Manufactured__c = 5;
        oli.Num_Qty_of_Pieces__c = 5;
        oli.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli.Order_Line_WO_Status__c = 'Work Order Created';
        oli.Length_Inches__c = 100;
         
        
        // Run the code
        Test.startTest();
		OrderTriggerHandler.runOnceTrigger = true; // avoid some of the logic in triggers
        insert oli;

        Bundle__c newBundle = new Bundle__c();
        newBundle.WorkOrder__c = testWo1.Id;
        newBundle.Bundle_QA_Code_Size__c = '100x100';
        newBundle.Order__c = testWo1.Order_No_SF__c;
        insert newBundle;

        Bundle_Line_Item__c newBLI = new Bundle_Line_Item__c();
        newBLI.Bundle__c = newBundle.Id;
        newBLI.Order_Line_Item__c = oli.Id;
        newBLI.Quantity__c = oli.Quantity_Manufactured__c;
        insert newBLI;

        List<OperatorsWorkOrderDetails.UsageItem> usageLst = new List<OperatorsWorkOrderDetails.UsageItem>();
        OperatorsWorkOrderDetails ctrl = new OperatorsWorkOrderDetails(new ApexPages.StandardController(testWo1));
        OperatorsWorkOrderDetails.OrderLineItem olid = new OperatorsWorkOrderDetails.OrderLineItem();
        //ctrl.CheckCompletedButtomAvailability();
        //OperatorsWorkOrderDetails.saveWorkOrderDetails(oliLst, usageLst, 'A-2', testWo1.Id, coUs.Id);
        //OperatorsWorkOrderDetails.getRelatedOrderLineItemsByWOId(testWo1.Id);
        Test.stopTest();

    }
    @isTest 
    public static void Test3() {
          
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
        insert material;
        
        Material__c material2 = new Material__c();
        material2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        material2.Name = 'test2';
        material2.Product_Catalog_Name__c = prod.Id;
        insert material2;
        
       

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
        
        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.id;
        insert testWo1;

        Coil_Usage__c coUs = new Coil_Usage__c(
            Work_Order_No__c = testWo1.Id,
            Coil_Id__c = inv.Id,
            Date_of_Use__c = Date.today(),
            Employee_Name__c = 'Navarro, Manuel',
            Linear_Feet_Used__c = 1,
            Linear_Feet_Scrapped__c = 1,
            Scrap_Type__c = 'Normal',
            Scrap_Usability__c = 'Usable'
        );
        insert coUs;


        
        // Run the code
        Test.startTest();
        Order_Line_Item__c oli = new Order_Line_Item__c();
        oli.Order__c = order.Id;
        oli.ProductID__c = prod.Id;
        oli.Work_Order_Number__c = testWo1.Id;
        oli.Sales_Price__c = 100;
        oli.Qty_Ordered__c = 5;
        oli.Num_Qty_of_Pieces__c = 5;
        oli.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli.Order_Line_WO_Status__c = 'Work Order Created';
        oli.Length_Inches__c = 100;
        insert oli;

        OperatorsWorkOrderDetails ctrl = new OperatorsWorkOrderDetails(new ApexPages.StandardController(testWo1));
        OperatorsWorkOrderDetails.OrderLineItem olid = new OperatorsWorkOrderDetails.OrderLineItem();
        ctrl.CheckCompletedButtomAvailability();
        //OperatorsWorkOrderDetails.saveWorkOrderDetails(oliLst, 'A-2', testWo1.Id, coUs.Id);
        OperatorsWorkOrderDetails.getRelatedOrderLineItemsByWOId(testWo1.Id);
        OperatorsWorkOrderDetails.getRelatedUsageItemsByWOId(testWo1.Id);
        OperatorsWorkOrderDetails.getPackagingInstructions(testWo1.Id);
        Test.stopTest();

    }
    @isTest
    public static void Test4() {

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
        insert material;

        Material__c material2 = new Material__c();
        material2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        material2.Name = 'test2';
        material2.Product_Catalog_Name__c = prod.Id;
        insert material2;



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

        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.id;
        testWo1.WorkOrder_Packaging_Instructions__c = 'the instructions';
        insert testWo1;

        Coil_Usage__c coUs = new Coil_Usage__c(
            Work_Order_No__c = testWo1.Id,
            Coil_Id__c = inv.Id,
            Date_of_Use__c = Date.today(),
            Employee_Name__c = 'Navarro, Manuel',
            Linear_Feet_Used__c = 1,
            Linear_Feet_Scrapped__c = 1,
            Scrap_Type__c = 'Normal',
            Scrap_Usability__c = 'Usable',
            Memo_re_Usage__c = 'the notes'
        );




        insert coUs;
        // Run the code
        Test.startTest();
        system.debug('coUs');
        system.debug(coUs);
        Order_Line_Item__c oli = new Order_Line_Item__c();
        oli.Order__c = order.Id;
        oli.ProductID__c = prod.Id;
        oli.Work_Order_Number__c = testWo1.Id;
        oli.Sales_Price__c = 100;
        oli.Qty_Ordered__c = 5;
        oli.Num_Qty_of_Pieces__c = 10;
        oli.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli.Order_Line_WO_Status__c = 'Work Order Created';
        oli.Length_Inches__c = 100;
        insert oli;

        OperatorsWorkOrderDetails.UsageItem usageCoild = new OperatorsWorkOrderDetails.UsageItem(
                cous.Coil_ID_Name__c,
                cous.id,  cous.Coil_ID__r.Name + ' - ' + cous.Coil_Material_Description__c,
                1,
                1.4,
                1,
                cous.Linear_Feet_Scrapped__c,
                cous.Memo_re_Usage__c,
                true,
                true,
                null,
                new List<OperatorsWorkOrderDetails.OrderLineItem>());
        OperatorsWorkOrderDetails.OrderLineItem oliWrapper = new OperatorsWorkOrderDetails.OrderLineItem(
                oli.Id,
                oli.Line_Item_Number__c,
                oli.Order_Line_Description__c == null ? '' : oli.Order_Line_Description__c,
                oli.Special_Notes__c == null ? '' : oli.Special_Notes__c,
                oli.Qty_Ordered__c,
                '',
                1,
                oli.Quantity_Remaining__c,
                oli.Total_Length_in_Inches__c,
                oli.Weight_per_UM__c,
                null);
        oliWrapper.manufactured =false;
        usageCoild.olis.add(oliWrapper);

        string coilUsageJson = json.serializePretty(usageCoild) ;
        system.debug(coilUsageJson);

        OperatorsWorkOrderDetails.getPicklistValues('WorkOrder__c','Finished_Material_Location__c' );
        OperatorsWorkOrderDetails.getRelatedOrderLineItemsByWOId(testWo1.Id);
        OperatorsWorkOrderDetails.getRelatedUsageItemsByWOId(testWo1.Id);
        OperatorsWorkOrderDetails.getWOInfo(testWo1.Id);
        OperatorsWorkOrderDetails.getPackagingInstructions(testWo1.Id);
        OperatorsWorkOrderDetails.saveCoilUsageScrapAndMemo('[' + coilUsageJson + ']','Navarro, Manuel', testWo1.Id);
        OperatorsWorkOrderDetails.saveCoilUsageLinearFeet(coilUsageJson, testWo1.id,'Navarro, Manuel',null);
        OperatorsWorkOrderDetails.saveWorkOrderDetails('[' +coilUsageJson+']','A-1',testWo1.Id,false,false,false,null);
        //OperatorsWorkOrderDetails.UpdateWorkOrderStatus(testWo1.Id);
        OperatorsWorkOrderDetails.SaveWorkOrderResponseWrapper sw = new OperatorsWorkOrderDetails.SaveWorkOrderResponseWrapper(true,'');
        Test.stopTest();

    }
    @isTest
    public static void Test5() {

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
        insert material;

        Material__c material2 = new Material__c();
        material2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        material2.Name = 'test2';
        material2.Product_Catalog_Name__c = prod.Id;
        insert material2;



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

        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.id;
        insert testWo1;

        Coil_Usage__c coUs = new Coil_Usage__c(
                Work_Order_No__c = testWo1.Id,
                Coil_Id__c = inv.Id,
                Date_of_Use__c = Date.today(),
                Employee_Name__c = 'Navarro, Manuel',
                Linear_Feet_Used__c = 1,
                Linear_Feet_Scrapped__c = 1,
                Scrap_Type__c = 'Normal',
                Scrap_Usability__c = 'Usable',
                Memo_re_Usage__c = 'the notes'
        );




        insert coUs;
        // Run the code
        Test.startTest();
        system.debug('coUs');
        system.debug(coUs);
        Order_Line_Item__c oli = new Order_Line_Item__c();
        oli.Order__c = order.Id;
        oli.ProductID__c = prod.Id;
        oli.Work_Order_Number__c = testWo1.Id;
        oli.Sales_Price__c = 100;
        oli.Qty_Ordered__c = 5;
        oli.Num_Qty_of_Pieces__c = 10;
        oli.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli.Order_Line_WO_Status__c = 'Work Order Created';
        oli.Length_Inches__c = 100;
        insert oli;

        OperatorsWorkOrderDetails.UsageItem usageCoild = new OperatorsWorkOrderDetails.UsageItem(
                cous.Coil_ID_Name__c,
                cous.id,  cous.Coil_ID__r.Name + ' - ' + cous.Coil_Material_Description__c,
                1,
                1.4,
                1,
                cous.Linear_Feet_Scrapped__c,
                cous.Memo_re_Usage__c,
                true,
                true,
                null,
                new List<OperatorsWorkOrderDetails.OrderLineItem>());
        OperatorsWorkOrderDetails.OrderLineItem oliWrapper = new OperatorsWorkOrderDetails.OrderLineItem(
                oli.Id,
                oli.Line_Item_Number__c,
                oli.Order_Line_Description__c == null ? '' : oli.Order_Line_Description__c,
                oli.Special_Notes__c == null ? '' : oli.Special_Notes__c,
                oli.Qty_Ordered__c,
                '',
                1.4,
                oli.Quantity_Remaining__c,
                oli.Total_Length_in_Inches__c,
                oli.Weight_per_UM__c,
                null);
        oliWrapper.manufactured =false;
        usageCoild.olis.add(oliWrapper);

        Bundle__c newBundle = new Bundle__c();
        insert newBundle;

        string coilUsageJson = json.serializePretty(usageCoild) ;
        system.debug(coilUsageJson);

        OperatorsWorkOrderDetails.getPicklistValues('WorkOrder__c','Finished_Material_Location__c' );
        OperatorsWorkOrderDetails.getRelatedOrderLineItemsByWOId(testWo1.Id);
        OperatorsWorkOrderDetails.getRelatedUsageItemsByWOId(testWo1.Id);
        OperatorsWorkOrderDetails.getWOInfo(testWo1.Id);
        OperatorsWorkOrderDetails.getPackagingInstructions(testWo1.Id);
        OperatorsWorkOrderDetails.saveCoilUsageScrapAndMemo('[' + coilUsageJson + ']','Navarro, Manuel', testWo1.Id);
        OperatorsWorkOrderDetails.saveCoilUsageLinearFeet(coilUsageJson, testWo1.id,'Navarro, Manuel',null);
        OperatorsWorkOrderDetails.saveWorkOrderDetails('[' +coilUsageJson+']','A-1',testWo1.Id,false,false,false,newBundle.Id);
        OperatorsWorkOrderDetails.updatePreSchedule(testWo1.Id);
        OperatorsWorkOrderDetails.updatePreSchedule(null);
        //OperatorsWorkOrderDetails.UpdateWorkOrderStatus(testWo1.Id);
        Test.stopTest();

        system.debug([SELECT id, name, Linear_Feet_Used__c from Coil_Usage__c]);

    }

    @isTest
    public static void TestFailedScenarios() {

        OperatorsWorkOrderDetails.saveWorkOrderDetails('','','',false,false,false,null);
        OperatorsWorkOrderDetails.SaveWorkOrderResponseWrapper s1 = new OperatorsWorkOrderDetails.SaveWorkOrderResponseWrapper( true, null, false, null, false);
        OperatorsWorkOrderDetails.SaveWorkOrderResponseWrapper s2 = new OperatorsWorkOrderDetails.SaveWorkOrderResponseWrapper( true, null, false, null, 0);
        OperatorsWorkOrderDetails.SaveWorkOrderResponseWrapper s3 = new OperatorsWorkOrderDetails.SaveWorkOrderResponseWrapper( true, null, false, null, '');
        OperatorsWorkOrderDetails.SaveWorkOrderResponseWrapper s4 = new OperatorsWorkOrderDetails.SaveWorkOrderResponseWrapper( false);



    }


}