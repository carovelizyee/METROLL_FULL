@isTest
public class PortalProductFinder2Test {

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

        Profile profile1 = [SELECT Id FROM Profile WHERE Name = :Label.Portal_Profile];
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
                TimeZoneSidKey = 'America/Chicago'

        );
        insert portalUser1;
    }
    
    @isTest
    public static void Test_Products() {
        
        // Data setup
        Product2 prod1 = new Product2();
        prod1.Name = 'Test_PBR';
        prod1.IsActive = true;
        prod1.Allowed_to_Purchase_on_the_Portal__c = true;
        prod1.Pricing_Terms__c = 'Accessories';
        prod1.defaultUnitPriceTier0__c = 12.22;
        insert prod1;
        
        User usr = [SELECT ContactId,Id,IsActive,IsPortalEnabled,contact.accountid FROM User WHERE  Email='test224523@test.com' LIMIT 1];

        // Run the code
        Test.startTest();

        PortalProductFinder2.ResponseWrapper rw;
        system.runAs(usr){
            rw = PortalProductFinder2.getProducts(false);

            decimal decAux = rw.products[0].price;
            string strAux = rw.products[0].color;
            strAux = rw.products[0].gauge;
            Boolean strBool = rw.products[0].isClearance;

            PortalProductFinder2.getProductsPage(rw.products);

            PortalProductFinder2.searchProducts('test');
        }
        
        Test.stopTest();
        
        // Verify Results
        // System.assertEquals(, );
    }

    @isTest
    public static void Test_Clearance() {
        
        // Data setup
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
        ClearanceProduct.Purchased__c = false;
        ClearanceProduct.Active__c = true;
        ClearanceProduct.Coil_Color__c = 'BM Brown';
        ClearanceProduct.Coil_Gauge__c = '12 GA';
        ClearanceProduct.Coil_Grade__c = '50 GR';
        ClearanceProduct.Coil_Paint_System__c ='PVDF';
        ClearanceProduct.ProductID__c = prod2.Id;
        ClearanceProduct.Estimated_Value_in_Coil_Inventory__c = 100;
        INSERT ClearanceProduct;

        Clearance_Coil_to_Products__c ClearanceCoiltoProducts = new Clearance_Coil_to_Products__c();
        ClearanceCoiltoProducts.Clearance_Product__c = ClearanceProduct.Id;
        ClearanceCoiltoProducts.Name = 'test product';
        ClearanceCoiltoProducts.Product__c = prod2.Id;
        INSERT ClearanceCoiltoProducts;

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
        
        User usr = [SELECT ContactId,Id,IsActive,IsPortalEnabled,contact.accountid FROM User WHERE  Email='test224523@test.com' LIMIT 1];

        // Run the code
        Test.startTest();

        system.runAs(usr) {
            PortalProductFinder2.ResponseWrapper rw = PortalProductFinder2.getProducts(true);

            decimal decAux = rw.products[0].price;
            string strAux = rw.products[0].color;
            strAux = rw.products[0].gauge;
            Boolean strBool = rw.products[0].isClearance;

            List<PortalProductFinder2.FilteredProduct> rw2 = PortalProductFinder2.getProductsPage(rw.products);

            decAux = rw2[0].price;
            decAux = rw2[0].leadTime;

            PortalProductFinder2.searchProducts('test');
        }
        
        Test.stopTest();
        
        // Verify Results
        // System.assertEquals(, );
    }
}