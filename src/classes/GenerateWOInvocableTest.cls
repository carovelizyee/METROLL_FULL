@isTest
public class GenerateWOInvocableTest {
    @isTest
    public static void withWorkOrderPanel() {
        
        // Data setup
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
        prod2.Family = 'SERVICES';
        prod2.Sub_Family_1__c = 'PACKAGING';
        prod2.Material_Record_Type__c = 'Not Applicable';
        prod2.QuantityUnitOfMeasure = 'Each';
        Product2 prod3 = new Product2();
        prod3.Name = 'Test983745';
        prod3.IsActive = true;
        prod3.Family = 'SERVICES';
        prod3.Sub_Family_1__c = 'FREIGHT';
        prod3.Material_Record_Type__c = 'Not Applicable';
        prod3.QuantityUnitOfMeasure = 'Each';
        Product2 prod4 = new Product2();
        prod4.Name = 'Test983743';
        prod4.IsActive = true;
        prod4.Family = 'SUBSTRUCTURAL';
        prod4.Sub_Family_1__c = 'OTHER';
        prod4.Material_Record_Type__c = 'MANUFACTURED';
        prod4.QuantityUnitOfMeasure = 'Each';
        prod4.Raw_Material_Assigned__c = mat.id;
        insert new List<product2> { prod1, prod2, prod3, prod4 };
        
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
        
        Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat1.Product_Catalog_Name__c = prod1.Id;
        mat1.Product_is_Active__c = true;
        Material__c mat2 = new Material__c();
        mat2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat2.Product_Catalog_Name__c = prod4.Id;
        mat2.Product_is_Active__c = true;
        insert new List<Material__c> { mat1,mat2 };        
        
        WorkOrder__c wo = new WorkOrder__c();
        wo.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        wo.Order_No_SF__c = ord.Id;
        wo.Product_to_Manufacture__c = mat1.Id;
        wo.Status__c = 'New';
        wo.Customer_Account__c = acc.Id;
        wo.Priority__c = 'Medium';
        insert wo;        
        
        Order_Line_Item__c oli1 = new Order_Line_Item__c();
        oli1.Order__c = ord.Id;
        oli1.ProductID__c = prod1.Id;    
        oli1.Sales_Price__c = 100;
        oli1.Qty_Ordered__c = 5;
        oli1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli1.Order_Line_WO_Status__c = 'Pending Work Order';
        oli1.valMaterialID__c = mat1.id;
        Order_Line_Item__c oli2 = new Order_Line_Item__c();
        oli2.Order__c = ord.Id;
        oli2.ProductID__c = prod2.Id;       
        oli2.Sales_Price__c = 100;
        oli2.Qty_Ordered__c = 5;
        oli2.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli2.Order_Line_WO_Status__c = 'Pending Work Order';
        Order_Line_Item__c oli3 = new Order_Line_Item__c();
        oli3.Order__c = ord.Id;
        oli3.ProductID__c = prod3.Id;    
        oli3.Sales_Price__c = 100;
        oli3.Qty_Ordered__c = 5;
        oli3.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli3.Order_Line_WO_Status__c = 'Pending Work Order';
        Order_Line_Item__c oli4 = new Order_Line_Item__c();
        oli4.Order__c = ord.Id;
        oli4.ProductID__c = prod4.Id;    
        oli4.Sales_Price__c = 100;
        oli4.Qty_Ordered__c = 5;
        oli4.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli4.Order_Line_WO_Status__c = 'Pending Work Order';
        oli4.valMaterialID__c = mat2.id;
        // Run the code
        Test.startTest();
        insert new List<Order_Line_Item__c> { oli1, oli2, oli3, oli4 };
        
        GenerateWOInvocable.createWorkOrderRequest newRequest = new GenerateWOInvocable.createWorkOrderRequest();
        newRequest.OLIPanel = new List<Order_Line_Item__c>{oli1};
        newRequest.OLISubstructural = new List<Order_Line_Item__c>{oli4};
        newRequest.oOrder = ord;
        newRequest.WOManufacturerRecordID = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        newRequest.WorkOrderDueDate = System.today();
        List<GenerateWOInvocable.createWorkOrderRequest> newRequestList = new List<GenerateWOInvocable.createWorkOrderRequest>();
        newRequestList.add(newRequest);
        List<GenerateWOInvocable.createWorkOrderResult> newResult = GenerateWOInvocable.createOrAddtoWorkOrders(newRequestList);
        
        Test.stopTest();
    }
    @isTest
    public static void withoutWorkOrderPanel() {
        
        // Data setup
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
        prod2.Family = 'SERVICES';
        prod2.Sub_Family_1__c = 'PACKAGING';
        prod2.Material_Record_Type__c = 'Not Applicable';
        prod2.QuantityUnitOfMeasure = 'Each';
        Product2 prod3 = new Product2();
        prod3.Name = 'Test983745';
        prod3.IsActive = true;
        prod3.Family = 'SERVICES';
        prod3.Sub_Family_1__c = 'FREIGHT';
        prod3.Material_Record_Type__c = 'Not Applicable';
        prod3.QuantityUnitOfMeasure = 'Each';
        Product2 prod4 = new Product2();
        prod4.Name = 'Test983743';
        prod4.IsActive = true;
        prod4.Family = 'SUBSTRUCTURAL';
        prod4.Sub_Family_1__c = 'OTHER';
        prod4.Material_Record_Type__c = 'MANUFACTURED';
        prod4.QuantityUnitOfMeasure = 'Each';
        prod4.Raw_Material_Assigned__c = mat.id;
        insert new List<product2> { prod1, prod2, prod3, prod4 };
        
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
        
        Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat1.Product_Catalog_Name__c = prod1.Id;
        mat1.Product_is_Active__c = true;
        Material__c mat2 = new Material__c();
        mat2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat2.Product_Catalog_Name__c = prod4.Id;
        mat2.Product_is_Active__c = true;
        insert new List<Material__c> { mat1,mat2 };       
        
        WorkOrder__c wo = new WorkOrder__c();
        wo.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        wo.Order_No_SF__c = ord.Id;
        wo.Product_to_Manufacture__c = mat1.Id;
        wo.Status__c = 'New';
        wo.Customer_Account__c = acc.Id;
        wo.Priority__c = 'Medium';
        //insert wo;        
        
        Order_Line_Item__c oli1 = new Order_Line_Item__c();
        oli1.Order__c = ord.Id;
        oli1.ProductID__c = prod1.Id;    
        oli1.Sales_Price__c = 100;
        oli1.Qty_Ordered__c = 5;
        oli1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli1.Order_Line_WO_Status__c = 'Pending Work Order';
        oli1.valMaterialID__c = mat1.id;
        Order_Line_Item__c oli2 = new Order_Line_Item__c();
        oli2.Order__c = ord.Id;
        oli2.ProductID__c = prod2.Id;       
        oli2.Sales_Price__c = 100;
        oli2.Qty_Ordered__c = 5;
        oli2.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli2.Order_Line_WO_Status__c = 'Pending Work Order';
        Order_Line_Item__c oli3 = new Order_Line_Item__c();
        oli3.Order__c = ord.Id;
        oli3.ProductID__c = prod3.Id;    
        oli3.Sales_Price__c = 100;
        oli3.Qty_Ordered__c = 5;
        oli3.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli3.Order_Line_WO_Status__c = 'Pending Work Order';
        Order_Line_Item__c oli4 = new Order_Line_Item__c();
        oli4.Order__c = ord.Id;
        oli4.ProductID__c = prod4.Id;    
        oli4.Sales_Price__c = 100;
        oli4.Qty_Ordered__c = 5;
        oli4.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli4.Order_Line_WO_Status__c = 'Pending Work Order';
        oli4.valMaterialID__c = mat2.id;
        // Run the code
        Test.startTest();
        insert new List<Order_Line_Item__c> { oli1, oli2, oli3, oli4 };
        
        GenerateWOInvocable.createWorkOrderRequest newRequest = new GenerateWOInvocable.createWorkOrderRequest();
        newRequest.OLIPanel = new List<Order_Line_Item__c>{oli1};
        newRequest.OLIFlatsheet = new List<Order_Line_Item__c>{oli4};
        newRequest.oOrder = ord;
        newRequest.WOManufacturerRecordID = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        newRequest.WorkOrderDueDate = System.today();
        List<GenerateWOInvocable.createWorkOrderRequest> newRequestList = new List<GenerateWOInvocable.createWorkOrderRequest>();
        newRequestList.add(newRequest);
        List<GenerateWOInvocable.createWorkOrderResult> newResult = GenerateWOInvocable.createOrAddtoWorkOrders(newRequestList);
        
        Test.stopTest();
    }
    @isTest
    public static void withWorkOrderTrim() {
        
        // Data setup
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
        Product2 prod1 = new Product2();
        prod1.Name = 'Test983743';
        prod1.IsActive = true;
        prod1.Family = 'TRIM/FLASHING';
        prod1.Sub_Family_1__c = 'OTHER';
        prod1.Material_Record_Type__c = 'MANUFACTURED';
        prod1.QuantityUnitOfMeasure = 'Each';
        prod1.Raw_Material_Assigned__c = mat.id;
        Product2 prod2 = new Product2();
        prod2.Name = 'Test983744';
        prod2.IsActive = true;
        prod2.Family = 'SERVICES';
        prod2.Sub_Family_1__c = 'PACKAGING';
        prod2.Material_Record_Type__c = 'Not Applicable';
        prod2.QuantityUnitOfMeasure = 'Each';
        Product2 prod3 = new Product2();
        prod3.Name = 'Test983745';
        prod3.IsActive = true;
        prod3.Family = 'SERVICES';
        prod3.Sub_Family_1__c = 'FREIGHT';
        prod3.Material_Record_Type__c = 'Not Applicable';
        prod3.QuantityUnitOfMeasure = 'Each';
        insert new List<product2> { prod1, prod2, prod3 };
        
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
        
        Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat1.Product_Catalog_Name__c = prod1.Id;
        mat1.Product_is_Active__c = true;
        mat1.Name = 'TRIM-WORKORDER';
        insert new List<Material__c> { mat1 };        
        
        WorkOrder__c wo = new WorkOrder__c();
        wo.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        wo.Order_No_SF__c = ord.Id;
        wo.Product_to_Manufacture__c = mat1.Id;
        wo.Status__c = 'New';
        wo.Customer_Account__c = acc.Id;
        wo.Priority__c = 'Medium';
        insert wo;        
        
        Order_Line_Item__c oli1 = new Order_Line_Item__c();
        oli1.Order__c = ord.Id;
        oli1.ProductID__c = prod1.Id;    
        oli1.Sales_Price__c = 100;
        oli1.Qty_Ordered__c = 5;
        oli1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli1.Order_Line_WO_Status__c = 'Pending Work Order';
        oli1.valMaterialID__c = mat1.id;
        Order_Line_Item__c oli2 = new Order_Line_Item__c();
        oli2.Order__c = ord.Id;
        oli2.ProductID__c = prod2.Id;       
        oli2.Sales_Price__c = 100;
        oli2.Qty_Ordered__c = 5;
        oli2.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli2.Order_Line_WO_Status__c = 'Pending Work Order';
        Order_Line_Item__c oli3 = new Order_Line_Item__c();
        oli3.Order__c = ord.Id;
        oli3.ProductID__c = prod3.Id;    
        oli3.Sales_Price__c = 100;
        oli3.Qty_Ordered__c = 5;
        oli3.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli3.Order_Line_WO_Status__c = 'Pending Work Order';
        // Run the code
        Test.startTest();
        insert new List<Order_Line_Item__c> { oli1, oli2, oli3 };
        
        GenerateWOInvocable.createWorkOrderRequest newRequest = new GenerateWOInvocable.createWorkOrderRequest();
        newRequest.OLITrim = new List<Order_Line_Item__c>{oli1};
        newRequest.oOrder = ord;
        newRequest.WOManufacturerRecordID = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        newRequest.WorkOrderDueDate = System.today();
        List<GenerateWOInvocable.createWorkOrderRequest> newRequestList = new List<GenerateWOInvocable.createWorkOrderRequest>();
        newRequestList.add(newRequest);
        List<GenerateWOInvocable.createWorkOrderResult> newResult = GenerateWOInvocable.createOrAddtoWorkOrders(newRequestList);
        
        Test.stopTest();
    }
    @isTest
    public static void withoutWorkOrderTrim() {
        
        // Data setup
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
        Product2 prod1 = new Product2();
        prod1.Name = 'Test983743';
        prod1.IsActive = true;
        prod1.Family = 'TRIM/FLASHING';
        prod1.Sub_Family_1__c = 'OTHER';
        prod1.Material_Record_Type__c = 'MANUFACTURED';
        prod1.QuantityUnitOfMeasure = 'Each';
        prod1.Raw_Material_Assigned__c = mat.id;
        Product2 prod2 = new Product2();
        prod2.Name = 'Test983744';
        prod2.IsActive = true;
        prod2.Family = 'SERVICES';
        prod2.Sub_Family_1__c = 'PACKAGING';
        prod2.Material_Record_Type__c = 'Not Applicable';
        prod2.QuantityUnitOfMeasure = 'Each';
        Product2 prod3 = new Product2();
        prod3.Name = 'Test983745';
        prod3.IsActive = true;
        prod3.Family = 'SERVICES';
        prod3.Sub_Family_1__c = 'FREIGHT';
        prod3.Material_Record_Type__c = 'Not Applicable';
        prod3.QuantityUnitOfMeasure = 'Each';
        insert new List<product2> { prod1, prod2, prod3 };
        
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
        
        Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat1.Product_Catalog_Name__c = prod1.Id;
        mat1.Product_is_Active__c = true;
        mat1.Name = 'TRIM-WORKORDER';
        insert new List<Material__c> { mat1 };        
        
        WorkOrder__c wo = new WorkOrder__c();
        wo.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        wo.Order_No_SF__c = ord.Id;
        wo.Product_to_Manufacture__c = mat1.Id;
        wo.Status__c = 'New';
        wo.Customer_Account__c = acc.Id;
        wo.Priority__c = 'Medium';
        //insert wo;        
        
        Order_Line_Item__c oli1 = new Order_Line_Item__c();
        oli1.Order__c = ord.Id;
        oli1.ProductID__c = prod1.Id;    
        oli1.Sales_Price__c = 100;
        oli1.Qty_Ordered__c = 5;
        oli1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli1.Order_Line_WO_Status__c = 'Pending Work Order';
        oli1.valMaterialID__c = mat1.id;
        Order_Line_Item__c oli2 = new Order_Line_Item__c();
        oli2.Order__c = ord.Id;
        oli2.ProductID__c = prod2.Id;       
        oli2.Sales_Price__c = 100;
        oli2.Qty_Ordered__c = 5;
        oli2.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli2.Order_Line_WO_Status__c = 'Pending Work Order';
        Order_Line_Item__c oli3 = new Order_Line_Item__c();
        oli3.Order__c = ord.Id;
        oli3.ProductID__c = prod3.Id;    
        oli3.Sales_Price__c = 100;
        oli3.Qty_Ordered__c = 5;
        oli3.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli3.Order_Line_WO_Status__c = 'Pending Work Order';
        // Run the code
        Test.startTest();
        insert new List<Order_Line_Item__c> { oli1, oli2, oli3 };
        
        GenerateWOInvocable.createWorkOrderRequest newRequest = new GenerateWOInvocable.createWorkOrderRequest();
        newRequest.OLITrim = new List<Order_Line_Item__c>{oli1};
        newRequest.oOrder = ord;
        newRequest.WOManufacturerRecordID = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        newRequest.WorkOrderDueDate = System.today();
        List<GenerateWOInvocable.createWorkOrderRequest> newRequestList = new List<GenerateWOInvocable.createWorkOrderRequest>();
        newRequestList.add(newRequest);
        List<GenerateWOInvocable.createWorkOrderResult> newResult = GenerateWOInvocable.createOrAddtoWorkOrders(newRequestList);
        
        Test.stopTest();
    }
    @isTest
    public static void clearanceCoils() {
        
        // Data setup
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
        Product2 prod1 = new Product2();
        prod1.Name = 'Test983743';
        prod1.IsActive = true;
        prod1.Family = 'TRIM/FLASHING';
        prod1.Sub_Family_1__c = 'OTHER';
        prod1.Material_Record_Type__c = 'MANUFACTURED';
        prod1.QuantityUnitOfMeasure = 'Each';
        prod1.Raw_Material_Assigned__c = mat.id;
        Product2 prod2 = new Product2();
        prod2.Name = 'Test983744';
        prod2.IsActive = true;
        prod2.Family = 'SERVICES';
        prod2.Sub_Family_1__c = 'PACKAGING';
        prod2.Material_Record_Type__c = 'Not Applicable';
        prod2.QuantityUnitOfMeasure = 'Each';
        Product2 prod3 = new Product2();
        prod3.Name = 'Test983745';
        prod3.IsActive = true;
        prod3.Family = 'SERVICES';
        prod3.Sub_Family_1__c = 'FREIGHT';
        prod3.Material_Record_Type__c = 'Not Applicable';
        prod3.QuantityUnitOfMeasure = 'Each';
        insert new List<product2> { prod1, prod2, prod3 };
        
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
        
        Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat1.Product_Catalog_Name__c = prod1.Id;
        mat1.Product_is_Active__c = true;
        mat1.Name = 'TRIM-WORKORDER';
        insert new List<Material__c> { mat1 };        
        
        WorkOrder__c wo = new WorkOrder__c();
        wo.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        wo.Order_No_SF__c = ord.Id;
        wo.Product_to_Manufacture__c = mat1.Id;
        wo.Status__c = 'New';
        wo.Customer_Account__c = acc.Id;
        wo.Priority__c = 'Medium';
        //insert wo;        
        
        Order_Line_Item__c oli1 = new Order_Line_Item__c();
        oli1.Order__c = ord.Id;
        oli1.ProductID__c = prod1.Id;    
        oli1.Sales_Price__c = 100;
        oli1.Qty_Ordered__c = 5;
        oli1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli1.Order_Line_WO_Status__c = 'Pending Work Order';
        oli1.valMaterialID__c = mat1.id;
        oli1.Order_Line_Description__c = 'Test some PBR';
        Order_Line_Item__c oli2 = new Order_Line_Item__c();
        oli2.Order__c = ord.Id;
        oli2.ProductID__c = prod2.Id;       
        oli2.Sales_Price__c = 100;
        oli2.Qty_Ordered__c = 5;
        oli2.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli2.Order_Line_WO_Status__c = 'Pending Work Order';
        oli2.valMaterialID__c = mat1.id;
        oli2.Order_Line_Description__c = 'Test some PBR';
        Order_Line_Item__c oli3 = new Order_Line_Item__c();
        oli3.Order__c = ord.Id;
        oli3.ProductID__c = prod3.Id;    
        oli3.Sales_Price__c = 100;
        oli3.Qty_Ordered__c = 5;
        oli3.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli3.Order_Line_WO_Status__c = 'Pending Work Order';
        oli3.Order_Line_Description__c = 'Test some PBR';
        // Run the code
        Test.startTest();
        insert new List<Order_Line_Item__c> { oli1, oli2, oli3 };
        
        GenerateWOInvocable.createWorkOrderRequest newRequest = new GenerateWOInvocable.createWorkOrderRequest();
        newRequest.OLIClearanceCoil = new List<Order_Line_Item__c>{ oli1, oli2 };
        newRequest.oOrder = ord;
        newRequest.WOManufacturerRecordID = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        newRequest.WorkOrderDueDate = System.today();
        List<GenerateWOInvocable.createWorkOrderRequest> newRequestList = new List<GenerateWOInvocable.createWorkOrderRequest>();
        newRequestList.add(newRequest);
        List<GenerateWOInvocable.createWorkOrderResult> newResult = GenerateWOInvocable.createOrAddtoWorkOrders(newRequestList);
        
        Test.stopTest();

        //System.assertEquals(1, [SELECT COUNT() FROM WorkOrder__c]);
    }
}