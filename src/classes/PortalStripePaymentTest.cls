@isTest
public class PortalStripePaymentTest {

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
    public static void Test_Success_NewCard() {
        
        // Data setup

        Test.setMock(HttpCalloutMock.class, new StripeTests.MockClass());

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
        
        Invoice__c inv = new Invoice__c();
        inv.Account_ID__c = acc.id;
        inv.Date_Invoiced__c = System.Today();
        inv.Customer_Order_ID__c = or2.id;
        insert inv;

        ApexPages.currentPage().getParameters().put('invoiceId', inv.Id);
        ApexPages.currentPage().getParameters().put('paymentMethod', 'card');
        ApexPages.currentPage().getParameters().put('amount', '100');
        
        // Run the code
        Test.startTest();

        PortalStripePayment ctrl = new PortalStripePayment();
        ctrl.NewCard();
        ctrl.NewCardSave();
        
        Test.stopTest();
    }

    @isTest
    public static void Test_Success_OldCard() {
        
        // Data setup

        Test.setMock(HttpCalloutMock.class, new StripeTests.MockClass());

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
        
        Invoice__c inv = new Invoice__c();
        inv.Account_ID__c = acc.id;
        inv.Date_Invoiced__c = System.Today();
        inv.Customer_Order_ID__c = or2.id;
        insert inv;

        ApexPages.currentPage().getParameters().put('invoiceId', inv.Id);
        ApexPages.currentPage().getParameters().put('paymentMethod', 'card');
        ApexPages.currentPage().getParameters().put('amount', '100');
        
        // Run the code
        Test.startTest();

        PortalStripePayment ctrl = new PortalStripePayment();
        ApexPages.currentPage().getParameters().put('cardId', 'pm_12345');
        ctrl.ExistingCard();
        
        Test.stopTest();
    }

    @isTest
    public static void Test_Success_RemoveCard() {
        
        // Data setup

        Test.setMock(HttpCalloutMock.class, new StripeTests.MockClass());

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
        
        Invoice__c inv = new Invoice__c();
        inv.Account_ID__c = acc.id;
        inv.Date_Invoiced__c = System.Today();
        inv.Customer_Order_ID__c = or2.id;
        insert inv;

        ApexPages.currentPage().getParameters().put('invoiceId', inv.Id);
        ApexPages.currentPage().getParameters().put('paymentMethod', 'card');
        ApexPages.currentPage().getParameters().put('amount', '100');
        
        // Run the code
        Test.startTest();

        PortalStripePayment ctrl = new PortalStripePayment();
        ApexPages.currentPage().getParameters().put('cardId', 'pm_12345');
        ctrl.RemoveCard();
        
        Test.stopTest();
    }

    @isTest
    public static void Test_Success_Zip() {
        
        // Data setup

        Test.setMock(HttpCalloutMock.class, new StripeTests.MockClass());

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
        
        Invoice__c inv = new Invoice__c();
        inv.Account_ID__c = acc.id;
        inv.Date_Invoiced__c = System.Today();
        inv.Customer_Order_ID__c = or2.id;
        insert inv;

        ApexPages.currentPage().getParameters().put('invoiceId', inv.Id);
        ApexPages.currentPage().getParameters().put('paymentMethod', 'card');
        ApexPages.currentPage().getParameters().put('amount', '100');
        
        // Run the code
        Test.startTest();

        StripeHelper.CardWrapper cw = new StripeHelper.CardWrapper();
        cw.id = 'pm_12345';
        cw.zip = '00000';

        PortalStripePayment ctrl = new PortalStripePayment();
        ctrl.cards.add(cw);
        ctrl.selectedCard = 'pm_12345';
        ctrl.selectedCardZip = '00000';
        ctrl.ExistingCardConfirm();
        
        Test.stopTest();
    }

    @isTest
    public static void Test_Success_Init() {
        
        // Data setup
        Test.setMock(HttpCalloutMock.class, new StripeTests.MockClass());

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
        acc.Stripe_Customer_Id__c = 'cus_12345';
        insert acc;
        
        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.valCustomerPickupWillCall__c = true;
        insert or2;
        
        Invoice__c inv = new Invoice__c();
        inv.Account_ID__c = acc.id;
        inv.Date_Invoiced__c = System.Today();
        inv.Customer_Order_ID__c = or2.id;
        insert inv;

        ApexPages.currentPage().getParameters().put('invoiceId', inv.Id);
        ApexPages.currentPage().getParameters().put('paymentMethod', 'card');
        ApexPages.currentPage().getParameters().put('amount', '100');
        
        // Run the code
        Test.startTest();

        PortalStripePayment ctrl = new PortalStripePayment();
        ctrl.InitializePayment();
        
        Test.stopTest();
    }
}