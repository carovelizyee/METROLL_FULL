/**
 * Created by cveli on 5/8/2025.
 */

@IsTest
private class quotesOrdersUnifiedViewTest {
    @IsTest
    static void testBehavior() {
    }

    @IsTest
    static void testGetActiveUsers() {

        Test.startTest();
        List<User> activeUsers = quotesOrdersUnifiedView.getActiveUsers();
        Test.stopTest();

        System.assertEquals(true, activeUsers.size() > 0, 'There should be at least one active user');
    }

    @IsTest
    static void testGetAccountSummary() {

        Contact con = new Contact();
        con.LastName = 'Test Contact';
        con.Email = 'test@contact.com';
        insert con;

        Account acc = new Account();
        acc.Name = 'Test Acme';
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        acc.OwnerId  = UserInfo.getUserId();
        acc.Email__c = 'test@acme.com';
        acc.Default_Bill_to_Contact__c = con.Id;
        insert acc;


        Order ord = new Order();
        ord.AccountId = acc.Id;
        ord.Payment_Terms__c = 'Net 30 Days';
        ord.EffectiveDate = Date.today().addDays(-1);
        ord.Status = 'Created';
        ord.Datetime_Order_Released__c = System.now();
        ord.valCustomerPickupWillCall__c = true;
        insert ord;

        Opportunity opp = new Opportunity();
        opp.AccountId = acc.Id;
        opp.Name = 'Test Acme Opportunity';
        opp.CloseDate = Date.today();
        opp.StageName = 'Proposal';
        opp.Pricebook2Id = Test.getStandardPricebookId();
        opp.Order_Generated__c = false;
        insert opp;

        Quote quote = new Quote();
        quote.Name = 'Test Quote';
        quote.DateIsPresented__c = System.today();
        quote.OpportunityId = opp.Id;
        insert quote;



        Test.startTest();
        quotesOrdersUnifiedView.accountSummaryWrapper accountSummary = quotesOrdersUnifiedView.getAccountSummary( Date.today().addDays(-30),
                                                                                                                  Date.today().addDays(30),
                                                                                                                  UserInfo.getUserId(),
                                                                                                                  'week');
        Test.stopTest();

        System.assertEquals(true, accountSummary != null, 'Account summary should not be null');
        System.assertEquals(1, accountSummary.accountSummaries.size(), 'There should be one account summary');
    }

}