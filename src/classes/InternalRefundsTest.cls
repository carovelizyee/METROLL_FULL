@isTest
public class InternalRefundsTest {
    
    @isTest
    public static void Test_Success() {
        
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

        Stripe_Payment__c paym = new Stripe_Payment__c();
        paym.Invoice__c = inv.Id;
        paym.Amount__c = 100;
        paym.Status__c = 'succeeded';
        paym.Refunded__c = false;
        paym.Stripe_Payment_Intent_Id__c = 'pi_12345';
        insert paym;
        
        // Run the code
        Test.startTest();

        InternalRefunds.getPayment(paym.Id);
        InternalRefunds.startRefund(paym.Id);
        try {
            InternalRefunds.getPayment(null);
        } catch(Exception ex) {}
        
        Test.stopTest();
        
        // Verify Results
        paym = [SELECT Refunded__c FROM Stripe_Payment__c WHERE Id = :paym.Id];
        System.assertEquals(true, paym.Refunded__c);
    }
}