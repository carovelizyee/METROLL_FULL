@isTest
public class StripeTests {
    
    public class MockClass implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            if (req.getEndpoint().contains('/v1/customers')) {
                if (req.getEndpoint().contains('/payment_methods')) {
                    res.setBody('{"data":[{"id":"pm_12345","card":{"last4":"4242"}}]}');
                } else {
                    res.setBody('{ "id" : "cus_12345" }');
                }
            } else if (req.getEndpoint().contains('/v1/payment_intents')) {
                res.setBody('{ "id" : "pi_12345", "client_secret" : "secret", "status" : "succeeded" }');
            } else if (req.getEndpoint().contains('/v1/refunds')) {
                res.setBody('{ "id" : "ref_12345", "status" : "succeeded" }');
            } else if (req.getEndpoint().contains('/v1/payment_methods/')) {
                res.setBody('{ "id" : "pm_12345" }');
            } else {
                res.setBody('{ "Success" : true }');
            }
            res.setStatusCode(200);
            return res;
        }
    }
    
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
    public static void Test_InitiatePaymentProcess_1() {
        
        // Data setup
        Test.setMock(HttpCalloutMock.class, new MockClass());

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
        
        // Run the code
        Test.startTest();

        StripeHelper.InitiatePaymentProcess(inv.Id, 'card', 100, null, true);
        
        Test.stopTest();
        
        // Verify Results
        System.assertEquals(1, [SELECT COUNT() FROM Stripe_Payment__c]);
    }

    @isTest
    public static void Test_InitiatePaymentProcess_2() {
        
        // Data setup
        Test.setMock(HttpCalloutMock.class, new MockClass());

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
        
        // Run the code
        Test.startTest();

        StripeHelper.InitiatePaymentProcess(acc.Id, 'card', new Map<Id, Decimal> { inv.Id => 100 } , null);
        
        Test.stopTest();
        
        // Verify Results
        System.assertEquals(1, [SELECT COUNT() FROM Stripe_Payment__c]);
    }

    @isTest
    public static void Test_InitiateRefund() {
        
        // Data setup
        Test.setMock(HttpCalloutMock.class, new MockClass());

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

        Stripe_Payment__c paym = new Stripe_Payment__c();
        paym.Invoice__c = inv.Id;
        paym.Amount__c = 100;
        paym.Status__c = 'succeeded';
        paym.Refunded__c = false;
        paym.Stripe_Payment_Intent_Id__c = 'pi_12345';
        insert paym;
        
        // Run the code
        Test.startTest();

        StripeHelper.InitiateRefund(paym.Id);
        
        Test.stopTest();
        
        // Verify Results
        paym = [SELECT Refunded__c FROM Stripe_Payment__c WHERE Id = :paym.Id];
        System.assertEquals(true, paym.Refunded__c);
    }

    @isTest
    public static void Test_HandlePaymentChange_Webhook() {
        
        // Data setup
        Test.setMock(HttpCalloutMock.class, new MockClass());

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

        Stripe_Payment__c paym = new Stripe_Payment__c();
        paym.Invoice__c = inv.Id;
        paym.Amount__c = 100;
        paym.Status__c = 'waiting';
        paym.Refunded__c = false;
        paym.Stripe_Payment_Intent_Id__c = 'pi_12345';
        insert paym;
        
        // Run the code
        Test.startTest();

        RestContext.request = new RestRequest();
        RestContext.request.requestBody = Blob.valueOf('{"type":"payment_intent.succeeded","data":{"object":{"id":"pi_12345","status":"succeeded"}}}');
        Restcontext.response = new RestResponse();

        StripeWebhook.HandlePOST();
        
        Test.stopTest();
        
        // Verify Results
        paym = [SELECT Status__c FROM Stripe_Payment__c WHERE Id = :paym.Id];
        System.assertEquals('succeeded', paym.Status__c);
    }

    @isTest
    public static void Test_HandlePaymentChange_WebhookFail() {
        
        // Run the code
        Test.startTest();

        RestContext.request = new RestRequest();
        RestContext.request.requestBody = Blob.valueOf('INVALID JSON');
        Restcontext.response = new RestResponse();

        StripeWebhook.HandlePOST();
        
        Test.stopTest();
        
        // Verify Results
        System.assertEquals(400, RestContext.response.statusCode);
    }


    @isTest
    public static void Test_Misc() {

        Test.startTest();

        StripeAPI.DetachPaymentMethodResponse r1 = new StripeAPI.DetachPaymentMethodResponse(false, 'test');
        StripeAPI.InitiateRefundResponse r2 = new StripeAPI.InitiateRefundResponse(false, 'test');
        StripeAPI.GetPaymentMethodsResponse r3 = new StripeAPI.GetPaymentMethodsResponse(false, 'test');
        StripeAPI.CreatePaymentIntentResponse r4 = new StripeAPI.CreatePaymentIntentResponse(false, 'test');
        StripeAPI.CreateCustomerResponse r5 = new StripeAPI.CreateCustomerResponse(false, 'test');

        Test.stopTest();

    }
}