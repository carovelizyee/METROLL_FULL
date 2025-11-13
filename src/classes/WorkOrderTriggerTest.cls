@isTest
public class WorkOrderTriggerTest {

    @isTest
	public static void TestGenerateInvoice() {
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
        wo.Order_No_SF__c = ord.Id;
        wo.Product_to_Manufacture__c = mat1.Id;
        wo.Status__c = 'New';
        wo.Customer_Account__c = acc.Id;
        wo.Priority__c = 'Medium';
        wo.Delivery_Area__c = 'Bakersfield';
        wo.sk_Qty_to_Make__c = 1;
        wo.Work_Order_Due_Date__c = Date.today().addDays(7);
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
      
		Test.startTest();
        insert new List<Order_Line_Item__c> { oli1, oli2, oli3 };
              
		
		
		
        wo.Date_Order_Released__c = Date.today();  
        update wo;
        
		Test.stopTest();
        Map<Id, WorkOrder__c> newList = new Map<Id, WorkOrder__c>();
        newList.put(wo.id,wo);
        
        WorkOrderTriggerHandler.runOnce = false;
	}
    
    @isTest
	public static void TestUpdateAccountOverdueInvoice() {
		Material__c mat = new Material__c();
        mat.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        mat.Product_is_Active__c = true;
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
        insert new List<product2> { prod1, prod2, prod3 };
        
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
        insert ord;  
        
        Invoice__c Inv = new Invoice__c();
        Inv.Account_ID__c = acc.id;
        Inv.Date_Invoiced__c = Date.today().addDays(-40);
        Inv.Customer_Order_ID__c = ord.id;
        Inv.Invoice_Status__c = 'Sent';
        Inv.Payment_Terms__c = 'Net 30 Days';
        Inv.Invoice_Due_Date__c = Date.today().addDays(-30);
        insert Inv;
        
        Invoice_Line_Item__c ILI= new Invoice_Line_Item__c();
        ILI.Invoice__c = Inv.Id;
        ILI.Product__c = prod1.Id;
        ILI.Qty__c = 30;
        ILI.Price__c = 5.44;
        insert ILI; 
        Inv.Date_Invoiced__c= Date.today().addDays(-41);
        update Inv;
        List<Invoice_Line_Item__c> ILIAfter = [SELECT  Line_Item_Number__c,Item__c,Line_Item_Total__c,Order_Line_Status__c,Special_Packaging_Instructions__c FROM Invoice_Line_Item__c];
        List<Invoice__c> invAfter = [SELECT Total_Taxable_Amount__c,Total_Non_Taxable_Amount__c,Invoice_Total__c,Toll_Processing_Total__c,Tax_Amount__c,Sales_Rep__c,Packaging_Total__c,Order_Number__c, Order_Reference_Number__c,	Packaging_Instructions__c,Non_Manufactured_Item_Total__c,Misc_Services_Total__c,Manufactured_Item_Total__c,Logo__c,Line_Item_Summary_Variance__c,Current__c,Aging__c,Line_Item_Total__c,Credits_Discount_Amount__c,Customer_Pickup_Will_Call__c,Footer__c,Invoice_Amount_Due__c,Invoice_Balance_Remaining__c,Invoice_Contact_Emails__c FROM Invoice__C];
        Decimal deci = [SELECT Line_Item_Total__c, qty__c,Price__c, Discount_Amount__c FROM Invoice_Line_Item__c Where id =: ILI.id LIMIT 1].Line_Item_Total__c;
        System.debug('Line item total in Invoice Line Item -- '+ deci);
        Decimal currentAmount = [Select Invoice_Amount_Due__c,Line_Item_Total__c, Tax_Amount__c,Payment_Discount__c,Credit_Card_Fee__c,Total_Taxable_Amount__c,Invoice_Balance_Remaining__c,Aging__c from Invoice__C].Invoice_Amount_Due__c;
        System.debug('Invoice amount '+currentAmount + ' Aging is '+ [SELECT aging__C FROM Invoice__c].aging__c);
        System.debug('Invoice balance remaining '+inv.Invoice_Balance_Remaining__c);
       

		
		
	}

    @isTest
	public static void TestGenerateInvoiceWithSpecParams() {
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
        
        WorkOrder__c wo1 = new WorkOrder__c();
        wo1.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Stock Keeping').getRecordTypeId();
        wo1.Order_No_SF__c = ord.Id;
        wo1.Product_to_Manufacture__c = mat1.Id;
        wo1.Status__c = 'New';
        wo1.valAdjustInventoryFlag__c = true;
        wo1.Customer_Account__c = acc.Id;
        wo1.Priority__c = 'Medium';
        wo1.Delivery_Area__c = 'Bakersfield';
        wo1.sk_Qty_to_Make__c = 1;
        insert wo1;  

        Order_Line_Item__c oli4 = new Order_Line_Item__c();
        oli4.Order__c = ord.Id;
        oli4.ProductID__c = prod3.Id;
        oli4.Work_Order_Number__c = wo1.Id;        
        oli4.Sales_Price__c = 100;
        oli4.Qty_Ordered__c = 5;
        oli4.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli4.Order_Line_WO_Status__c = 'Pending Work Order';


		Test.startTest();

        insert new List<Order_Line_Item__c> { oli4 };
        wo1.Status__c = 'Completed'; 
        wo1.Date_Order_Released__c = Date.today();  
        upsert wo1;

		Test.stopTest();
		

        Map<Id, WorkOrder__c> newList = new Map<Id, WorkOrder__c>();
        newList.put(wo1.id,wo1);
        
        WorkOrderTriggerHandler.runOnce = false;

	}


    @isTest
	public static void TestDeleteWorkOrderRecord() {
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
        
        WorkOrder__c wo1 = new WorkOrder__c();
        wo1.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Non-Manufactured').getRecordTypeId();
        wo1.Order_No_SF__c = ord.Id;
        wo1.Product_to_Manufacture__c = mat1.Id;
        wo1.Status__c = 'New';
        wo1.valAdjustInventoryFlag__c = true;
        wo1.Customer_Account__c = acc.Id;
        wo1.Priority__c = 'Medium';
        wo1.Delivery_Area__c = 'Bakersfield';
        wo1.sk_Qty_to_Make__c = 1;
        wo1.Machine__c = 'Purlin Mill';
        wo1.Work_Order_Due_Date__c = Date.today().addDays(7);
        insert wo1;

		Test.startTest();
        delete wo1;
		Test.stopTest();
		
	}

    @isTest
	public static void TestGenerateInvoiceWithProgressStatus() {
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
        
        WorkOrder__c wo1 = new WorkOrder__c();
        wo1.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Stock Keeping').getRecordTypeId();
        wo1.Order_No_SF__c = ord.Id;
        wo1.Product_to_Manufacture__c = mat1.Id;
        wo1.Status__c = 'New';
        wo1.valAdjustInventoryFlag__c = true;
        wo1.Customer_Account__c = acc.Id;
        wo1.Priority__c = 'Medium';
        wo1.Delivery_Area__c = 'Bakersfield';
        wo1.sk_Qty_to_Make__c = 1;
        insert wo1;  

        Order_Line_Item__c oli4 = new Order_Line_Item__c();
        oli4.Order__c = ord.Id;
        oli4.ProductID__c = prod3.Id;
        oli4.Work_Order_Number__c = wo1.Id;        
        oli4.Sales_Price__c = 100;
        oli4.Qty_Ordered__c = 5;
        oli4.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli4.Order_Line_WO_Status__c = 'Pending Work Order';
        insert oli4;

		Test.startTest();

        wo1.Date_Order_Released__c = Date.today(); 
        wo1.Status__c = 'In Progress';  
        upsert wo1;

		Test.stopTest();
		

        Map<Id, WorkOrder__c> newList = new Map<Id, WorkOrder__c>();
        newList.put(wo1.id,wo1);
        
        WorkOrderTriggerHandler.runOnce = false;

	}

    @isTest
    public static void TestWOStatus(){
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

        WorkOrder__c wo1 = new WorkOrder__c();
        wo1.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Stock Keeping').getRecordTypeId();
        wo1.Order_No_SF__c = ord.Id;
        wo1.Product_to_Manufacture__c = mat1.Id;
        wo1.Status__c = 'New';
        wo1.valAdjustInventoryFlag__c = true;
        wo1.Customer_Account__c = acc.Id;
        wo1.Priority__c = 'Medium';
        wo1.Delivery_Area__c = 'Bakersfield';
        wo1.sk_Qty_to_Make__c = 1;
        insert wo1;

        Order_Line_Item__c oli4 = new Order_Line_Item__c();
        oli4.Order__c = ord.Id;
        oli4.ProductID__c = prod3.Id;
        oli4.Work_Order_Number__c = wo1.Id;
        oli4.Sales_Price__c = 100;
        oli4.Qty_Ordered__c = 5;
        oli4.Num_Qty_of_Pieces__c = 5;
        oli4.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli4.Order_Line_WO_Status__c = 'Pending Work Order';
        insert oli4;

        Bundle__c bundle = new Bundle__c();
        bundle.WorkOrder__c = wo1.Id;
        insert bundle;

        Bundle_Line_Item__c bli = new Bundle_Line_Item__c();
        bli.Bundle__c = bundle.Id;
        bli.Quantity__c = oli4.Qty_Ordered__c;
        bli.Order_Line_Item__c = oli4.Id;

        Test.startTest();

        insert bli;

        wo1.Bundles_without_Uploaded_File__c = 0;
        update wo1;


        WorkOrderTriggerHandler.UpdateWorkOrderStatusOutsourced_NonManufactured(new List<String>{wo1.Id});
        WorkOrderTriggerHandler.WOAreCompleted(new List<WorkOrder__c>{wo1});

        Test.stopTest();





    }

    @isTest
    public static void TestWOStatusCompletedPurlinPunchedWO(){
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
        prod1.Punched__c = true;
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

        WorkOrder__c wo1 = new WorkOrder__c();
        wo1.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Stock Keeping').getRecordTypeId();
        wo1.Order_No_SF__c = ord.Id;
        wo1.Product_to_Manufacture__c = mat1.Id;
        wo1.Status__c = 'New';
        wo1.valAdjustInventoryFlag__c = true;
        wo1.Customer_Account__c = acc.Id;
        wo1.Priority__c = 'Medium';
        wo1.Delivery_Area__c = 'Bakersfield';
        wo1.sk_Qty_to_Make__c = 1;
        wo1.Product_Name__c = prod1.Id;
        wo1.Machine__c = 'Purlin Mill';
        insert wo1;

        Order_Line_Item__c oli4 = new Order_Line_Item__c();
        oli4.Order__c = ord.Id;
        oli4.ProductID__c = prod3.Id;
        oli4.Work_Order_Number__c = wo1.Id;
        oli4.Sales_Price__c = 100;
        oli4.Qty_Ordered__c = 5;
        oli4.Num_Qty_of_Pieces__c = 5;
        oli4.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli4.Order_Line_WO_Status__c = 'Pending Work Order';
        insert oli4;

        Bundle__c bundle = new Bundle__c();
        bundle.WorkOrder__c = wo1.Id;
        insert bundle;

        Bundle_Line_Item__c bli = new Bundle_Line_Item__c();
        bli.Bundle__c = bundle.Id;
        bli.Quantity__c = oli4.Qty_Ordered__c;
        bli.Order_Line_Item__c = oli4.Id;

        Test.startTest();

        insert bli;

        wo1.Bundles_without_Uploaded_File__c = 0;
        wo1.QC_Form_Uploaded__c = true;
        update wo1;


        WorkOrderTriggerHandler.UpdateWorkOrderStatusOutsourced_NonManufactured(new List<String>{wo1.Id});
        WorkOrderTriggerHandler.WOAreCompleted(new List<WorkOrder__c>{wo1});

        Test.stopTest();

        // Verify the work order status
        wo1 = [SELECT Id, Status__c FROM WorkOrder__c WHERE Id = :wo1.Id];
        System.assertEquals('Completed', wo1.Status__c);

    }


}