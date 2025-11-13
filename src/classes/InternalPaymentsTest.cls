@isTest
public class InternalPaymentsTest {
    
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
        
        // Run the code
        Test.startTest();

        InternalPayments.getInvoiceFieldSet();
        InternalPayments.getPayableInvoices(acc.Id);
        InternalPayments.InvoiceToPay itp = new InternalPayments.InvoiceToPay();
        itp.invoiceId = inv.Id;
        itp.amount = 100;
        InternalPayments.initiatePayment(acc.Id, 'card', new List<InternalPayments.InvoiceToPay> { itp },null);

        InternalPayments ctrl = new InternalPayments();
        String auxStr = ctrl.publicKey;
        auxStr = ctrl.redirectUrl;
        
        Test.stopTest();
        
        // Verify Results
        System.assertEquals(1, [SELECT COUNT() FROM Stripe_Payment__c]);
    }
}