@isTest
public class OrderTriggerTest {

    public static testMethod void TestSendOrderEmail() {

        // Data setup
        Product2 p1 = new Product2();
        p1.Name = 'Test983731';
        p1.IsActive = true;
        insert p1;

        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = acc.id;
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
        acc.Overdue_Invoices__c = true;
        acc.Default_Bill_to_Contact__c = cnt.Id;
        insert acc;

        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.valCustomerPickupWillCall__c = true;
        insert or2;

        Order_Line_Item__c or1 = new Order_Line_Item__c();
        or1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        or1.Order__c = or2.Id;
        or1.Order_Line_WO_Status__c = 'Pending Work Order';
        or1.Order_Line_Description__c = '';
        or1.Qty_Ordered__c = 12;
        or1.ProductID__c = p1.Id;
        or1.Length_Feet__c = 20;
        Test.startTest();
        insert or1;
        Schedule_Loading_Event__c newSLE = new Schedule_Loading_Event__c();
        newSLE.Account__c = acc.id;
        insert newSLE;
        Order_to_Loading_Event__c newOTL = new Order_to_Loading_Event__c();
        newOTL.Schedule_Loading_Event__c = newSLE.Id;
        newOTL.Order__c = or2.id;
        insert newOTL;
        or2.Status = 'Completed';
        update or2;
        //OrderTriggerHandler.SaveAndSendOrderConfirmation(new Set<Id> {or2.Id});
        Test.stopTest();

        // Verify Results
        or2 = [SELECT Completed_Email_Sent__c FROM Order WHERE Id = :or2.Id];
        //System.assertEquals(true, or2.Completed_Email_Sent__c, 'Email is sent and the Completed_Email_Sent__c is set');

    }

    public static testMethod void TestOverrideDueDate() {
        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = acc.id;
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

        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'In Creation';
        or2.valCustomerPickupWillCall__c = true;
        insert or2;

        Product2 p1 = new Product2();
        p1.Name = 'Test983731';
        p1.IsActive = true;
        insert p1;
        test.startTest();
        Material__c mat= new Material__c();
        mat.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat.Product_is_Active__c = true;
        insert mat ;

        WorkOrder__c wo =  new WorkOrder__c();
        wo.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        wo.Status__c = 'Ready to Review';
        wo.Order_No_SF__c = or2.id;
        wo.Product_Name__c = p1.id;
        wo.Product_to_Manufacture__c = mat.id;
        insert wo;
        test.stopTest();
        Set<Id> orids = new Set<Id>();
        orids.add(or2.id);
        // OrderTriggerHandler.SaveAndSendOrderConfirmation(orids);

        // or2.Order_Due_Date__c = System.today()+3;
        // update or2;
    }

    @testSetup
    public static void dataSetUp() {
        // Data setup
        Product2 p1 = new Product2();
        p1.Name = 'Test983737';
        p1.IsActive = true;
        insert p1;

        Contact cnt = new Contact();
        cnt.LastName = 'Test897263';
        cnt.Email = 'test@te1st.com';
        //cnt.AccountId = acc.id;
        insert cnt;

        Account acc = new Account();
        acc.Name = 'Test985632';
        acc.Email__c = 'test873682@te1st.com';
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

        Order or1 = new Order();
        or1.AccountId = acc.Id;
        or1.ShipToContactId = cnt.Id;
        or1.EffectiveDate = Date.today();
        or1.Status = 'Created';
        or1.Ship_or_Pick_Up_Date__c = Date.newInstance(2022, 07, 05);
        or1.Pick_Up_Time__c = Time.newInstance(8, 10, 00, 00);
        or1.valCustomerPickupWillCall__c = true;
        insert or1;

        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.Order_in_Override_Credit__c = true;
        or2.Ship_or_Pick_Up_Date__c = Date.newInstance(2022, 07, 03);
        or2.Pick_Up_Time__c = Time.newInstance(8, 10, 00, 00);
        or2.valCustomerPickupWillCall__c = true;
        insert or2;

        Order_Line_Item__c oLItem = new Order_Line_Item__c();
        oLItem.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oLItem.Order__c = or2.Id;
        oLItem.Order_Line_WO_Status__c = 'Pending Work Order';
        oLItem.Order_Line_Description__c = '';
        oLItem.Qty_Ordered__c = 12;
        oLItem.ProductID__c = p1.Id;
        oLItem.Length_Feet__c = 20;
        Test.startTest();
        insert oLItem;
        Schedule_Loading_Event__c newSLE = new Schedule_Loading_Event__c();
        newSLE.Account__c = acc.id;
        insert newSLE;
        Order_to_Loading_Event__c newOTL = new Order_to_Loading_Event__c();
        newOTL.Schedule_Loading_Event__c = newSLE.Id;
        newOTL.Order__c = or2.id;
        insert newOTL;
        or2.Status = 'Credit Hold';
        update or2;
        //OrderTriggerHandler.SaveAndSendOrderConfirmation(new Set<Id> {or2.Id});
        Test.stopTest();

        or2.Order_Due_Date__c = System.today()+5;
        or2.Ship_or_Pick_Up_Date__c = Date.newInstance(2022, 07, 05);
        or2.Pick_Up_Time__c = Time.newInstance(9, 40, 00, 00);
        update or2;
    }

    public static testMethod void testbUpdate() {

        // Data setup
        Product2 p1 = new Product2();
        p1.Name = 'Test983731';
        p1.IsActive = true;
        insert p1;

        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = acc.id;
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

        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.valCustomerPickupWillCall__c = true;
        or2.Release_Order_into_Production__c = false;
        or2.Portal_Order__c = true;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 12);
        insert or2;

        Order_Line_Item__c or1 = new Order_Line_Item__c();
        or1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        or1.Order__c = or2.Id;
        or1.Order_Line_WO_Status__c = 'Pending Work Order';
        or1.Order_Line_Description__c = '';
        or1.Qty_Ordered__c = 12;
        or1.ProductID__c = p1.Id;
        or1.Length_Feet__c = 20;
        Test.startTest();

        or2.Status = 'Completed';
        or2.Release_Order_into_Production__c = true;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 13);
        update or2;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 14);
        update or2;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 15);
        update or2;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 16);
        update or2;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 17);
        update or2;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 18);
        update or2;

        Test.stopTest();

        or2 = [SELECT Completed_Email_Sent__c FROM Order WHERE Id = :or2.Id];
    }

    public static testMethod void testbUpdateFalse() {

        // Data setup
        Product2 p1 = new Product2();
        p1.Name = 'Test983731';
        p1.IsActive = true;
        insert p1;

        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = acc.id;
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

        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.valCustomerPickupWillCall__c = true;
        or2.Release_Order_into_Production__c = false;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 12);
        insert or2;

        Order_Line_Item__c or1 = new Order_Line_Item__c();
        or1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        or1.Order__c = or2.Id;
        or1.Order_Line_WO_Status__c = 'Pending Work Order';
        or1.Order_Line_Description__c = '';
        or1.Qty_Ordered__c = 12;
        or1.ProductID__c = p1.Id;
        or1.Length_Feet__c = 20;
        Test.startTest();

        or2.Status = 'Completed';
        or2.Release_Order_into_Production__c = true;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 13);
        update or2;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 14);
        update or2;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 15);
        update or2;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 16);
        update or2;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 17);
        update or2;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 18);
        update or2;
        delete or2;
        Test.stopTest();
    }

    public static testMethod void testCreateApprovalRecord() {

        // Data setup
        Product2 p1 = new Product2();
        p1.Name = 'Test983731';
        p1.IsActive = true;
        insert p1;

        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = acc.id;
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

        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.valCustomerPickupWillCall__c = true;
        or2.Release_Order_into_Production__c = false;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 12);
        or2.Order_Approved__c = true;
        or2.Portal_Accepted__c = true;
        or2.Override_Due_Date__c = Date.newInstance(2022, 9, 13);

        Test.startTest();
        insert or2;
        Test.stopTest();
    }

    public static testMethod void testReminderEmail() {

        // Data setup
        Product2 p1 = new Product2();
        p1.Name = 'Test983731';
        p1.IsActive = true;
        insert p1;

        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = acc.id;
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

        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.valCustomerPickupWillCall__c = true;
        or2.Release_Order_into_Production__c = false;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 12);
        or2.Order_Approved__c = true;
        or2.Portal_Accepted__c = true;
        or2.Override_Due_Date__c = Date.newInstance(2022, 9, 13);
        insert or2;
        Test.startTest();
        or2.Ship_or_Pick_Up_Date__c = Date.newInstance(2022, 9, 12);
        or2.Order_Schedule__c = true;
        update or2;
        Test.stopTest();
    }

    public static testMethod void ExpeditedFeesAfterUpdate() {

        Product2 p1 = new Product2();
        p1.Name = 'EXPEDITE FEE';
        p1.IsActive = true;
        insert p1;

        Material__c material2 = new Material__c();
	    material2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        material2.Name = 'EXPEDITE FEE';
        insert material2;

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
        oli.ProductID__c = p1.Id;
        oli.Sales_Price__c = 100;
        oli.Qty_Ordered__c = 5;
        oli.Num_Qty_of_Pieces__c = 5;
        oli.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli.Order_Line_WO_Status__c = 'Work Order Created';
        oli.Length_Inches__c = 100;
        insert oli;

            order.Override_Due_Date__c = Date.today() - 4;
            order.Order_Approved__c = true;
            order.Order_Approve_Date__c = date.today().addDays(1);
            update order;
        Test.stopTest();
    }

    public static testMethod void summaryContactTotalTest() {

        Product2 p1 = new Product2();
        p1.Name = 'EXPEDITE FEE';
        p1.IsActive = true;
        insert p1;

        Material__c material2 = new Material__c();
	    material2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        material2.Name = 'EXPEDITE FEE';
        insert material2;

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
        order.Status = 'Picked Up / Delivered';
        order.Order_Contact__c = cnt.Id;
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
        order.Order_Projected_Due_Date__c = Date.today();
        order.Order_Due_Date__c = Date.today() - 1;
        insert order;

        Invoice__c inv = new Invoice__c();
        inv.Account_ID__c = account.id;
        inv.Date_Invoiced__c = System.Today();
        inv.Customer_Order_ID__c = order.id;
        insert inv;

        
        Invoice_Line_Item__c tmpinv = new Invoice_Line_Item__c();
        tmpinv.Invoice__c = inv.id;
        tmpinv.Qty__c = 2;
        tmpinv.Price__c = 3; 
        insert tmpinv;
        Test.stopTest();

        Contact testContact = [SELECT Id, Total_Amount__c  FROM Contact WHERE Id =: cnt.Id];

        System.assertEquals(6, testContact.Total_Amount__c);

        
    }

    @isTest
    public static void cancelOrder(){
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
        Test.startTest();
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

        
        o.Status = 'Cancelled';
        update o;

        // Refresh the records after the execution
        o = [SELECT Id, Status, Invoice_Status__c FROM Order WHERE Id = :o.Id LIMIT 1];
        oli11 = [SELECT Id, Order_Line_WO_Status__c FROM Order_Line_Item__c WHERE Id = : oli11.Id LIMIT 1];
        wo = [SELECT Id, Status__c FROM WorkOrder__c WHERE Order_No_SF__c = :o.Id LIMIT 1];
        
        // Asserts for the positive test case
        System.assertEquals('Cancelled', o.Status);
        System.assertEquals('CANCELLED', oli11.Order_Line_WO_Status__c);
        System.assertEquals('Cancelled', wo.Status__c);
        
        Test.stopTest();
        
    }
    @isTest    
    public static void test_setWillCallAddress() {

        Product2 p1 = new Product2();
        p1.Name = 'EXPEDITE FEE';
        p1.IsActive = true;
        insert p1;

        Material__c material2 = new Material__c();
	    material2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        material2.Name = 'EXPEDITE FEE';
        insert material2;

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
        order.Status = 'Picked Up / Delivered';
        order.Order_Contact__c = cnt.Id;
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
        order.Order_Projected_Due_Date__c = Date.today();
        order.Order_Due_Date__c = Date.today() - 1;
        order.Delivery_Area__c = 'Will-Call';
        
        // test insert
        insert order;

        order = [SELECT Id, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode FROM Order WHERE Id = :order.Id];
        List<Will_Call_Address__mdt> address = Will_Call_Address__mdt.getAll().values();

        System.assertEquals(address[0].Street__c, order.ShippingStreet);
        System.assertEquals(address[0].City__c, order.ShippingCity);
        System.assertEquals(address[0].State__c, order.ShippingState);
        System.assertEquals(address[0].Zip_Code__c, order.ShippingPostalCode);

        // test update
        order.valCustomerPickupWillCall__c = false;
        order.ShippingStreet = null;
        order.ShippingCity = null;
        order.ShippingState = null;
        order.ShippingPostalCode = null;
        update order;

        order.valCustomerPickupWillCall__c = true;
        update order;

        order = [SELECT Id, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode FROM Order WHERE Id = :order.Id];
        System.assertEquals(address[0].Street__c, order.ShippingStreet);
        System.assertEquals(address[0].City__c, order.ShippingCity);
        System.assertEquals(address[0].State__c, order.ShippingState);
        System.assertEquals(address[0].Zip_Code__c, order.ShippingPostalCode);

        Test.stopTest();
        
    }

    @isTest
    public static void test_throwErrorForAddress() {
        Product2 p1 = new Product2();
        p1.Name = 'EXPEDITE FEE';
        p1.IsActive = true;
        insert p1;

        Material__c material2 = new Material__c();
	    material2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        material2.Name = 'EXPEDITE FEE';
        insert material2;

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
        order.Status = 'Picked Up / Delivered';
        order.Order_Contact__c = cnt.Id;
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
        order.Order_Projected_Due_Date__c = Date.today();
        order.Order_Due_Date__c = Date.today() - 1;
        
        // test insert
        insert order;
        order = [SELECT Id, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode FROM Order WHERE Id = :order.Id];
        // Attempt to change address
        order.ShippingStreet = 'New Street';
        order.ShippingCity = 'New City';
        order.ShippingState = 'New Mexico';
        Order.ShippingPostalCode = '12345';
        try {
            update order;
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('Address cannot be changed if the order is Will-Call.'));
        }   
         Test.stopTest();    
    }
}