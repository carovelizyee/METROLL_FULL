@isTest
public class PortalControllerTest {

    @TestSetup
    public static void addUser() {

        Contact portalCnt = new Contact();
        portalCnt.LastName = 'Test978323';
        insert portalCnt;

        Account parentAcc = new Account();
        parentAcc.Name = 'Test';
        parentAcc.Email__c = 'test@test.com';
        parentAcc.Default_Bill_to_Contact__c = portalCnt.Id;
        insert parentAcc;

        Account portalAcc = new Account();
        portalAcc.Name = 'Test893672';
        portalAcc.Email__c = 'test893672@test.com';
        portalAcc.Default_Bill_to_Contact__c = portalCnt.Id;
        portalAcc.ParentId = parentAcc.Id;
        insert portalAcc;

        portalCnt.AccountId = portalAcc.Id;
        update portalCnt;

/*        Profile profile1 = [SELECT Id FROM Profile WHERE Name = :Label.Portal_Profile];
        UserRole ur = [SELECT Id FROM UserRole LIMIT 1];
        User portalUser1 = new User(
                ProfileId = profile1.Id,
                ContactId = portalCnt.Id,
                Username = System.now().millisecond() + 'test224523@test.com',
                Alias = 't224523',
                Email = 'test224523@test.com',
                EmailEncodingKey = 'UTF-8',
                Firstname = 'Test',
                Lastname = 'Test224523',
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                TimeZoneSidKey = 'America/Chicago',
                UserRoleId = ur.Id
        );
        insert portalUser1;*/

        User portalUser1 = [select id, name,  IsActive, profile.name , LastLoginDate
                            from user
                            where id = :Label.Test_User_Portal_community
                            limit 1];


        Clearance_Product__c ClearanceProduct = new Clearance_Product__c();
        Schema.SObjectType.Clearance_Product__c.getRecordTypeInfosByName().get('Finished Product').getRecordTypeId();
        ClearanceProduct.Approved_for_Portal__c = true;
        ClearanceProduct.Coil_Color__c = 'BM Brown';
        ClearanceProduct.Coil_Gauge__c = '12 GA';
        ClearanceProduct.Coil_Grade__c = '50 GR';
        ClearanceProduct.Coil_Paint_System__c ='PVDF';
        INSERT ClearanceProduct;

        Clearance_Coil_to_Products__c ClearanceCoiltoProducts = new Clearance_Coil_to_Products__c();
        ClearanceCoiltoProducts.Clearance_Product__c = ClearanceProduct.Id;
        ClearanceCoiltoProducts.Name = 'test product';
        INSERT ClearanceCoiltoProducts;
    }


    /*@isTest
    public static void TestOrders1() {

        // Data setup
        Product2 prod2 = new Product2();
        prod2.Name = 'Test_PBR';
        prod2.IsActive = true;
        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
        insert prod2;

        // Run the code
        try{
            Test.startTest();

            PortalController.ItemWrapper iw = new PortalController.ItemWrapper();
            iw.Feet = 1;
            iw.Inches = 0;
            iw.Fraction = '0';
            iw.Quantity = 1;
            iw.ProductId = prod2.Id;

            PortalController.GenericResponse x1 = PortalController.addToOrder(null, new List<PortalController.ItemWrapper> { iw }, false, false, false, null);

            Id orderId = x1.recordId;

            PortalController.OrderDetailsWrapper x2 = PortalController.getOrderDetails(orderId);
            x2.refNo = 'testkdgfh';

            PortalController.saveAddressOnOrder(x2);
            PortalController.placeOrder(x2);
            Test.stopTest();
        }catch(Exception e){
            System.debug('Exception' + e);
        }
        // Verify Results
        System.assertEquals(1, [SELECT COUNT() FROM Order]);
    }*/

    /*@isTest
    public static void TestOrders2() {

        // Data setup
        Product2 prod2 = new Product2();
        prod2.Name = 'Test_PBR';
        prod2.IsActive = true;
        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
        insert prod2;

        // Run the code
        try{
            Test.startTest();

            PortalController.ItemWrapper iw = new PortalController.ItemWrapper();
            iw.Feet = 1;
            iw.Inches = 0;
            iw.Fraction = '0';
            iw.Quantity = 1;
            iw.ProductId = prod2.Id;

            PortalController.GenericResponse x1 = PortalController.addToOrder(null, new List<PortalController.ItemWrapper> { iw }, false, false, false, null);

            Id orderId = x1.recordId;

            PortalController.OrderDetailsWrapper x2 = PortalController.getOrderDetails(orderId);

            PortalController.ItemWrapper x3 = PortalController.getLineItem(x2.lines[0].id);
            PortalController.saveLineItem(x3);
            PortalController.removeOrderLineItem(x2.lines[0].id);
            PortalController.ItemWrapper itemWrapperRecord = new PortalController.ItemWrapper(new Order_Line_Item__c());

            PortalController.getBusinessHours(String.valueOf(System.Date.today()),String.valueOf(orderId));
            Test.stopTest();
        }catch(Exception e){
            System.debug('Exception' + e);
        }
        // Verify Results
        System.assertEquals(1, [SELECT COUNT() FROM Order]);
    }*/

//    @isTest
//    public static void TestQuotes() {
//
//        // Data setup
//        Product2 prod2 = new Product2();
//        prod2.Name = 'Test_PBR';
//        prod2.IsActive = true;
//        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
//        insert prod2;
//
//
//        PortalController.ItemWrapper iw = new PortalController.ItemWrapper();
//        iw.Feet = 1;
//        iw.Inches = 0;
//        iw.Fraction = '0';
//        iw.Quantity = 1;
//        iw.ProductId = prod2.Id;
//
//        PortalController.GenericResponse x1 = PortalController.addToQuote(null, new List<PortalController.ItemWrapper> { iw }, false, false, false);
//
//        Id quoteId = x1.recordId;
//        system.debug('quoteId'+quoteId);
//
//        PortalController.getLineItems(quoteId);
//
//        PortalController.QuoteDetailsWrapper x2 = PortalController.getQuoteDetails(quoteId);
//
//        PortalController.saveAddressOnQuote(x2);
//        PortalController.placeQuote(x2);
//        PortalController.ItemWrapper x3 = PortalController.getLineItem(x2.lines[0].id);
//        Test.startTest();
//        PortalController.saveLineItem(x3);
//
//        PortalController.convertToOrder(quoteId, 'testing of the portal');
//        PortalController.quoteLineEstimateUpdatePrice(quoteId);
//        PortalController.QuoteLineItemResponseWrapper qliw = new PortalController.QuoteLineItemResponseWrapper(true, new List<Quote_Line_Estimate__c>());
//        PortalController.doCheckQuoteLIRoofPitch(quoteId);
//
//        String JsonString = '[{"value":"test", "key": "a0V8F000001KUoGUAW"}]';
//        PortalController.saveRoofPitchForQuoteLineItem(JsonString);
//        //user usr = [SELECT ContactId,Id,IsActive,IsPortalEnabled,contact.accountid FROM User WHERE  Email='test224523@test.com' LIMIT 1];
//
//        // system.runAs(usr){
//        PortalController.doCheckAttachment(quoteId);
//        // }
//
//        PortalController.removeQuoteLineItem(x2.lines[0].id);
//
//        Test.stopTest();
//
//        // Verify Results
//        System.assertEquals(1, [SELECT COUNT() FROM Quote]);
//    }

    @isTest
    public static void TestMisc() {

        // Data setup
        Product2 prod2 = new Product2();
        prod2.Name = 'Test_PBR';
        prod2.IsActive = true;
        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
        prod2.Pricing_Terms__c = 'Accessories';
        prod2.defaultUnitPriceTier0__c = 12.22;
        insert prod2;

        Profile profile1 = [SELECT Id, Name FROM Profile WHERE Name = :Label.Portal_Profile];
        List<String> productGroups = new List<String>{'COVERSHEET:MFG','COVERSHEET:MFG'};
        List<String> profiles = new List<String>{profile1.Name};
        List<String> gauges = new List<String>{'Test'};
        List<String> subProfile1 = new List<String>{'Test'};
        List<String> subProfile2 = new List<String>{'Test'};
        List<String> subProfile3  = new List<String>{'Test'};
        List<String> colors = new List<String>{'Test'};


        // Run the code
        Test.startTest();

        List<Portal_Navigation__mdt> x1 = PortalController.getMenuItems();
        List<Portal_Youtube_Resource__mdt> x2 = PortalController.getYoutubeResources();
        List<Portal_Product__mdt> x3 = PortalController.getProducts(false);
        List<Portal_Product__mdt> x3b = PortalController.getProducts(true);

        PortalController.FilterResponseWrapper x4 = PortalController.getFilteredProducts(false, false, productGroups, profiles, gauges, subProfile1, subProfile2, subProfile3, colors, 1, 10, 'Price');
        List<PortalController.SelOption> x5 = PortalController.getPicklistValues('Account', 'Industry');
        x5 = PortalController.getUSStates();
        PortalController.FiltersWrapper x7 = PortalController.getPicklistValuesWithFilters(false, new List<String>(), new List<String>(), new List<String>(), 
                                                                                new List<String>(), new List<String>(), new List<String>(), new List<String>());
        PortalController.FiltersWrapper x7b = PortalController.getPicklistValuesWithFilters(true, new List<String>(), new List<String>(), new List<String>(), 
                                                                                new List<String>(), new List<String>(), new List<String>(), new List<String>());
        PortalController.FilteredProduct x6 = PortalController.getProductDetails(prod2.Id, null, false);
        decimal decAux = x6.price;
        PortalController.accountLists(10, 'Alphabetical', 1, 1, 1, 1, 1, 1, 1, 1);
        PortalController.search('test');
        PortalController.hasAccountSpecificProducts();
        PortalController.searchProducts('test', 1, 1, 'Alphabetical');
        PortalController.getProductsURL('7.2 Longspan');

        PortalController.CalculateReqTimeSpan(2);

        Test.stopTest();

        // Verify Results
        System.assert(x1.size() > 0);
    }

    /*@isTest
    public static void TestSaveFileInContentDocument(){
        Test.startTest();
        User usr = [SELECT ContactId,Id,IsActive,IsPortalEnabled,contact.accountid FROM User WHERE  id = :Label.Test_User_Portal_community LIMIT 1];

        system.runAs(usr){
            String JsonString='[{"value":[{"name":"download 3.png","documentId":"0698F000000EKK5QAO"}],"key":"a0V8F000001KSWcUAO"},{"value":[{"name":"download 2.png","documentId":"0698F000000EKJwQAO"}],"key":"a0V8F000001KT2SUAW"}]';
            PortalController.saveFileInContentDocument(JsonString);
        }

        String currentMonth=String.valueOf(Date.Today().Month());
        PortalController.getContactForUser();
        PortalController.updateContactForPardotFormSync(usr.ContactId,currentMonth);

        Test.stopTest();
    }*/

    @isTest
    public static void testgetContactForUser(){
        PortalController.getContactForUser();
        PortalController.updateContactForPardotFormSync(Label.Test_User_Portal_community, '1');

    }
    @isTest
    public static void testAddQuote(){
        // Data setup
        Product2 prod2 = new Product2();
        prod2.Name = 'COVERSHEET:MFG';
        prod2.IsActive = true;
        prod2.Family='COIL';
        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
        insert prod2;

        PortalController.ItemWrapper iw = new PortalController.ItemWrapper();
        iw.Feet = 1;
        iw.Inches = 0;
        iw.Fraction = '0';
        iw.Quantity = 1;
        iw.ProductId = prod2.Id;

        Account acc = [select Id from Account where Name = 'Test893672'];
        Opportunity oppo = new Opportunity(Name = 'Test', AccountId= acc.Id, StageName='Final Stage', CloseDate=Date.newInstance(2022, 12, 31));
        insert oppo;
        Quote quoterecord = new Quote(Name = 'test', OpportunityId=oppo.id);
        insert quoterecord;
        System.debug('quoterecord.Id: '+quoterecord.Id);

        PortalController.GenericResponse x1 = PortalController.addToQuote(quoterecord.Id, new List<PortalController.ItemWrapper> { iw }, true, true, true);
        PortalController.CheckAllowQuoteConversion(quoterecord.Id);
    }

    @isTest
    public static void testAddOrder(){
        // Data setup
        Product2 prod2 = new Product2();
        prod2.Name = 'COVERSHEET:MFG';
        prod2.IsActive = true;
        prod2.Family='COIL';
        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
        insert prod2;

        PortalController.ItemWrapper iw = new PortalController.ItemWrapper();
        iw.Feet = 1;
        iw.Inches = 0;
        iw.Fraction = '0';
        iw.Quantity = 1;
        iw.ProductId = prod2.Id;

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
        or1.ProductID__c = prod2.Id;
        or1.Length_Feet__c = 20;
        Test.startTest();
        insert or1;

        PortalController.GenericResponse x1 = PortalController.addToOrder(or1.Id, new List<PortalController.ItemWrapper> { iw }, true, true, true, null);
    }



    @isTest
    public static void closeQuote(){

        // Data setup
        Product2 prod2 = new Product2();
        prod2.Name = 'COVERSHEET:MFG';
        prod2.IsActive = true;
        prod2.Family='COIL';
        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
        insert prod2;

        PortalController.ItemWrapper iw = new PortalController.ItemWrapper();
        iw.Feet = 1;
        iw.Inches = 0;
        iw.Fraction = '0';
        iw.Quantity = 1;
        iw.ProductId = prod2.Id;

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
        or1.ProductID__c = prod2.Id;
        or1.Length_Feet__c = 20;

        insert or1;



        Clearance_Product__c ClearanceProduct = new Clearance_Product__c();
        Schema.SObjectType.Clearance_Product__c.getRecordTypeInfosByName().get('Finished Product').getRecordTypeId();
        ClearanceProduct.Approved_for_Portal__c = true;
        ClearanceProduct.Coil_Color__c = 'BM Brown';
        ClearanceProduct.Coil_Gauge__c = '12 GA';
        ClearanceProduct.Coil_Grade__c = '50 GR';
        ClearanceProduct.Coil_Paint_System__c ='PVDF';
        INSERT ClearanceProduct;

        Clearance_Coil_to_Products__c ClearanceCoiltoProducts = new Clearance_Coil_to_Products__c();
        ClearanceCoiltoProducts.Clearance_Product__c = ClearanceProduct.Id;
        ClearanceCoiltoProducts.Name = 'test product';
        INSERT ClearanceCoiltoProducts;


        Contact portalCnt = new Contact();
        portalCnt.LastName = 'Test978353';
        insert portalCnt;

        Account parentAcc = new Account();
        parentAcc.Name = 'Test1';
        parentAcc.Email__c = 'test@test.com';
        parentAcc.Default_Bill_to_Contact__c = portalCnt.Id;
        insert parentAcc;

        Account portalAcc = new Account();
        portalAcc.Name = 'Test893675';
        portalAcc.Email__c = 'test493672@test.com';
        portalAcc.Default_Bill_to_Contact__c = portalCnt.Id;
        portalAcc.ParentId = parentAcc.Id;
        insert portalAcc;

        Opportunity oppoRecord = new Opportunity();
        oppoRecord.Name ='OP16244-Test982632-2022';
        oppoRecord.AccountId = parentAcc.id;
        oppoRecord.CloseDate = System.today();
        oppoRecord.StageName = 'Final Stage';
        INSERT oppoRecord;

        Test.startTest();

        Quote quoteRecord = new Quote();
        quoteRecord.ContactId = portalCnt.id;
        quoteRecord.Name = '116233-Test849664';
        quoteRecord.OpportunityId = oppoRecord.id;
        INSERT quoteRecord;
        quoteRecord.Reason__c = 'Other';
        quoteRecord.Other__c = 'xyz';
        UPDATE quoteRecord;

        PortalController.GetBulkDiscountDetails(quoteRecord.Id, prod2.Id);

        Order o = new Order();
        o.Name = 'Test Order ';
        o.Status = 'Draft';
        o.EffectiveDate = system.today();
        o.EndDate = system.today() + 4;
        o.AccountId = portalAcc.id;

        Quote_Settings__c QuoteSettings = new Quote_Settings__c();
        QuoteSettings.Recipient_Email__c = 'test@test.com , test@test.com';
        INSERT QuoteSettings;


        PortalController.closeQuote(quoteRecord.id,quoteRecord.Reason__c,quoteRecord.Other__c);
        PortalController.quoteLineEstimateUpdatePrice(quoteRecord.Id);
        PortalController.FilteredProduct x6 = PortalController.getProductDetails(prod2.Id, ClearanceProduct.id, false);


        //  PortalController.GenericResponse x1 = PortalController.addToOrder(null, new List<PortalController.ItemWrapper> { iw }, false, false, false, ClearanceCoiltoProducts.id);
        PortalController.GenericResponse x_1 = PortalController.addToOrder(null, new List<PortalController.ItemWrapper> { iw }, true, true, true, ClearanceCoiltoProducts.id);
        PortalController.GenericResponse x_2 = PortalController.addToOrder(null, new List<PortalController.ItemWrapper> { iw }, false, false, false, ClearanceProduct.id);
        //
        //Clearance_Coil_to_Products__c
        PortalController.FilteredProduct filterProductObj = new PortalController.FilteredProduct(ClearanceCoiltoProducts);
        filterProductObj.compareTo(filterProductObj);
    }
    @isTest
    public static void scheduleOrderPickup(){

        Product2 prod2 = new Product2();
        prod2.Name = 'COVERSHEET:MFG';
        prod2.IsActive = true;
        prod2.Family='COIL';
        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
        insert prod2;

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

        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.valCustomerPickupWillCall__c = true;
        or2.valCustomerPickupWillCall__c = true;
        or2.Order_Due_Date__c = date.today();
        insert or2;

        Order_Line_Item__c oitem1 = new Order_Line_Item__c();
        oitem1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oitem1.Order__c = or2.Id;
        oitem1.Order_Line_WO_Status__c = 'Pending Work Order';
        oitem1.Order_Line_Description__c = '';
        oitem1.Qty_Ordered__c = 12;
        oitem1.ProductID__c = prod2.Id;
        oitem1.Length_Feet__c = 12;
        insert oitem1;
        PortalController.getLineItems(or2.Id);
        PortalController.getHolidayDates();
        Test.startTest();
        PortalController.getOrderReadyDate(or2.Id);

        PortalController.updateOrderPickupDateTime(or2.Id,'07/07/2022','08:10');
        Test.stopTest();
    }

    /*@isTest
    public static void testContactForUser(){
        Contact portalCnt = new Contact();
        portalCnt.LastName = 'Test978323';
        insert portalCnt;

        Account parentAcc = new Account();
        parentAcc.Name = 'Test1';
        parentAcc.Email__c = 'test1@tes2t.com';
        parentAcc.Default_Bill_to_Contact__c = portalCnt.Id;
        insert parentAcc;

        Account portalAcc = new Account();
        portalAcc.Name = 'Test8913672';
        portalAcc.Email__c = 'test8936172@test.com';
        portalAcc.Default_Bill_to_Contact__c = portalCnt.Id;
        portalAcc.ParentId = parentAcc.Id;
        insert portalAcc;

        portalCnt.AccountId = portalAcc.Id;
        update portalCnt;

        Profile profile1 = [SELECT Id FROM Profile WHERE Name = :Label.Portal_Profile];
        User portalUser1 = new User(
                ProfileId = profile1.Id,
                ContactId = portalCnt.Id,
                Username = System.now().millisecond() + 'test2245123@test.com',
                Alias = 't224523',
                Email = 'test1224523@te2st.com',
                EmailEncodingKey = 'UTF-8',
                Firstname = 'Test',
                Lastname = 'Test121224523',
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                TimeZoneSidKey = 'America/Chicago'

        );
        insert portalUser1;

        test.startTest();
        System.runAs(portalUser1) {
            PortalController.getContactForUser();
        }
        PortalController.getContactForUser();
        test.stopTest();
    }*/

   /* @isTest
    public static void testBusinessHours(){
        // Data setup
        Product2 prod2 = new Product2();
        prod2.Name = 'Test_PBR';
        prod2.IsActive = true;
        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
        insert prod2;

        // Run the code
        Test.startTest();

        PortalController.ItemWrapper iw = new PortalController.ItemWrapper();
        iw.Feet = 1;
        iw.Inches = 0;
        iw.Fraction = '0';
        iw.Quantity = 1;
        iw.ProductId = prod2.Id;

        PortalController.GenericResponse x1 = PortalController.addToOrder(null, new List<PortalController.ItemWrapper> { iw }, false, false, false, null);

        Id orderId = x1.recordId;
        String formattedDate = system.today().format();
        PortalController.getBusinessHours(formattedDate,String.valueOf(orderId));
        Test.stopTest();
    }*/

    @isTest
    public static void testInvoiceDetails(){
        Product2 prod2 = new Product2();
        prod2.Name = 'COVERSHEET:MFG';
        prod2.IsActive = true;
        prod2.Family='COIL';
        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
        insert prod2;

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

        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.valCustomerPickupWillCall__c = true;
        or2.valCustomerPickupWillCall__c = true;
        or2.Order_Due_Date__c = date.today();
        insert or2;

        Invoice__c tmpInvoice = new Invoice__c();
        tmpInvoice.Date_Invoiced__c = system.today();
        tmpInvoice.Customer_Order_ID__c = or2.id;
        insert tmpInvoice;
        Test.startTest();
        PortalController.getInvoiceDetails(tmpInvoice.id);
        Test.stopTest();
    }

    /*@isTest
    public static void testplaceOrder(){
        Product2 prod2 = new Product2();
        prod2.Name = 'Test_PBR';
        prod2.IsActive = true;
        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
        insert prod2;

        Test.startTest();

        PortalController.ItemWrapper iw = new PortalController.ItemWrapper();
        iw.Feet = 1;
        iw.Inches = 0;
        iw.Fraction = '0';
        iw.Quantity = 1;
        iw.ProductId = prod2.Id;

        PortalController.GenericResponse x1 = PortalController.addToOrder(null, new List<PortalController.ItemWrapper> { iw }, false, false, false, null);

        Id orderId = x1.recordId;

        PortalController.OrderDetailsWrapper x2 = PortalController.getOrderDetails(orderId);
        x2.refNo = 'testkdgfh';

        PortalController.placeOrder(x2);
        Test.stopTest();
    }*/

    @isTest
    public static void testplaceOrder2(){
        Product2 prod2 = new Product2();
        prod2.Name = 'Test_PBR';
        prod2.IsActive = true;
        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
        insert prod2;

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

        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.valCustomerPickupWillCall__c = true;
        or2.valCustomerPickupWillCall__c = true;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 12);
        insert or2;

        Clearance_Product__c ClearanceProduct = new Clearance_Product__c();
        Schema.SObjectType.Clearance_Product__c.getRecordTypeInfosByName().get('Finished Product').getRecordTypeId();
        ClearanceProduct.Approved_for_Portal__c = true;
        ClearanceProduct.Coil_Color__c = 'BM Brown';
        ClearanceProduct.Coil_Gauge__c = '12 GA';
        ClearanceProduct.Coil_Grade__c = '50 GR';
        ClearanceProduct.Coil_Paint_System__c ='PVDF';
        INSERT ClearanceProduct;

        Order_Line_Item__c oitem1 = new Order_Line_Item__c();
        oitem1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oitem1.Order__c = or2.Id;
        oitem1.Order_Line_WO_Status__c = 'Pending Work Order';
        oitem1.Order_Line_Description__c = '';
        oitem1.Qty_Ordered__c = 12;
        oitem1.ProductID__c = prod2.Id;
        oitem1.Length_Feet__c = 12;
        oitem1.Clearance_Product__c = ClearanceProduct.id;
        insert oitem1;

        PortalController.OrderDetailsWrapper x2 = PortalController.getOrderDetails(or2.id);
        x2.LeadTime = 10;
        x2.refNo = 'testkdgfh';
        test.startTest();
        PortalController.placeOrder(x2);

        x2 = PortalController.getOrderDetails(or2.id);
        x2.LeadTime = 1;
        PortalController.placeOrder(x2);

        x2 = PortalController.getOrderDetails(or2.id);
        x2.LeadTime = 2;
        PortalController.placeOrder(x2);
        Test.stopTest();
    }

    @isTest
    public static void testcreateInvoiceToPay(){
        Product2 prod2 = new Product2();
        prod2.Name = 'Test_PBR';
        prod2.IsActive = true;
        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
        insert prod2;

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

        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.valCustomerPickupWillCall__c = true;
        or2.valCustomerPickupWillCall__c = true;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 12);
        insert or2;

        test.startTest();

        PortalController.createInvoiceToPay(or2.id);
        Invoice__c tmpInvoice = new Invoice__c();
        tmpInvoice.Date_Invoiced__c = system.today();
        tmpInvoice.Customer_Order_ID__c = or2.id;
        insert tmpInvoice;

        PortalController.createInvoiceToPay(or2.id);
        PortalController.createPayOnArrivalTask(or2.id);
        PortalController.QuoteLineItemResponseWrapper tmp = new PortalController.QuoteLineItemResponseWrapper();
        PortalController.QuoteLineEstimateWrapper tmp2 = new PortalController.QuoteLineEstimateWrapper();
        PortalController.ItemWrapperFile tmp3 = new PortalController.ItemWrapperFile();
        PortalController.ItemWrapperFile tmp4 = new PortalController.ItemWrapperFile('test');
        PortalController.OrderDetailsWrapper tmp5 = new PortalController.OrderDetailsWrapper();
        PortalController.QuoteDetailsWrapper tmp6 = new PortalController.QuoteDetailsWrapper();
        PortalController.QuoteLineItemWrapper tmp7 = new PortalController.QuoteLineItemWrapper();
        PortalController.InvoiceDetailsWrapper tmp8 = new PortalController.InvoiceDetailsWrapper();
        PortalController.InvoiceLineItemWrapper tmp9 = new PortalController.InvoiceLineItemWrapper();

        Invoice_Line_Item__c tmpinv = new Invoice_Line_Item__c();
        tmpinv.Invoice__c = tmpInvoice.id;
        insert tmpinv;
        PortalController.InvoiceLineItemWrapper tmp10 = new PortalController.InvoiceLineItemWrapper(tmpinv);
        Test.stopTest();
    }

    @isTest
    public static void testFileDataWrapper(){
        PortalController.FileDataWrapper tmpCtrl = new PortalController.FileDataWrapper();
        PortalController.FileDataWrapper tmpCtrl2 = new PortalController.FileDataWrapper(null,null);
        PortalController.InitPaymentWrapper tmpCtrl3 = new PortalController.InitPaymentWrapper();
        PortalController.BulkDiscountLevel tmpCtrl4 = new PortalController.BulkDiscountLevel(1,0);
        PortalController.BulkDiscountTerm tmpCtrl5 = new PortalController.BulkDiscountTerm();
    }

}