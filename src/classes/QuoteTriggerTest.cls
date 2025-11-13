@isTest
public class QuoteTriggerTest {
    
    @isTest
    public static void Test_SetOverrideDueDate() {
        
        // Data setup
        Contact con = new Contact();
        con.LastName = 'Test con';
        insert con;
        Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        account.Default_Bill_to_Contact__c = con.id;
        insert account;
        
        Opportunity opp = new Opportunity();
        opp.AccountId = account.id;
        opp.Name = 'test company opportunity';
        opp.CloseDate = date.today();
        opp.StageName = 'Proposal';
        opp.Pricebook2Id = '01s46000003EqJI';
        opp.Order_Generated__c = false;
        insert opp;
        
        Quote qu = new Quote();
        qu.Lookup__c = account.Id;
        qu.Order_Due_Date__c = Date.newInstance(2020, 1, 1);
        qu.Name = 'test Company Quote';
        qu.OpportunityId = opp.id;
        qu.Customer_Pickup_Will_Call__c = true;
        qu.ContactId = con.id;
        insert qu;
        
        // Run the code
        Test.startTest();

        qu.Override_Due_Date__c = Date.newInstance(2020, 1, 2);
        update qu;
        
        Test.stopTest();
        
        // Verify Results
        qu = [SELECT Id, Order_Due_Date__c, Previous_Due_Date__c, Override_Due_DateTime_Stamped__c FROM Quote WHERE Id = :qu.Id];
        System.assertEquals(Date.newInstance(2020, 1, 2), qu.Order_Due_Date__c);
        System.assertEquals(Date.newInstance(2020, 1, 1), qu.Previous_Due_Date__c);
        System.assert(qu.Override_Due_DateTime_Stamped__c != null);
    }

    @isTest
    public static void Test_setWillCallAddress() {
        // Data setup
        Contact con = new Contact();
        con.LastName = 'Test con';
        insert con;
        Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        account.Default_Bill_to_Contact__c = con.id;
        insert account;
        
        Opportunity opp = new Opportunity();
        opp.AccountId = account.id;
        opp.Name = 'test company opportunity';
        opp.CloseDate = date.today();
        opp.StageName = 'Proposal';
        opp.Pricebook2Id = '01s46000003EqJI';
        opp.Order_Generated__c = false;
        insert opp;
        
        Quote qu = new Quote();
        qu.Lookup__c = account.Id;
        qu.Order_Due_Date__c = Date.newInstance(2020, 1, 1);
        qu.Name = 'test Company Quote';
        qu.OpportunityId = opp.id;
        qu.Customer_Pickup_Will_Call__c = true;
        qu.ContactId = con.id;

        Test.startTest();

        // test insert
        insert qu;

        qu = [SELECT Id, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode FROM Quote WHERE Id = :qu.Id];
        List<Will_Call_Address__mdt> address = Will_Call_Address__mdt.getAll().values();

        System.assertEquals(address[0].Street__c, qu.ShippingStreet);
        System.assertEquals(address[0].City__c, qu.ShippingCity);
        System.assertEquals(address[0].State__c, qu.ShippingState);
        System.assertEquals(address[0].Zip_Code__c, qu.ShippingPostalCode);

        // test update
        qu.Customer_Pickup_Will_Call__c = false;
        qu.ShippingStreet = null;
        qu.ShippingCity = null;
        qu.ShippingState = null;
        qu.ShippingPostalCode = null;
        update qu;

        qu.Customer_Pickup_Will_Call__c = true;
        update qu;

        qu = [SELECT Id, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode FROM Quote WHERE Id = :qu.Id];
        System.assertEquals(address[0].Street__c, qu.ShippingStreet);
        System.assertEquals(address[0].City__c, qu.ShippingCity);
        System.assertEquals(address[0].State__c, qu.ShippingState);
        System.assertEquals(address[0].Zip_Code__c, qu.ShippingPostalCode);

        Test.stopTest();
    }

    @isTest
    public static void test_throwErrorForAddress() {
        // Data setup
        Contact con = new Contact();
        con.LastName = 'Test con';
        insert con;
        Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        account.Default_Bill_to_Contact__c = con.id;
        insert account;
        
        Opportunity opp = new Opportunity();
        opp.AccountId = account.id;
        opp.Name = 'test company opportunity';
        opp.CloseDate = date.today();
        opp.StageName = 'Proposal';
        opp.Pricebook2Id = '01s46000003EqJI';
        opp.Order_Generated__c = false;
        insert opp;
        
        Quote qu = new Quote();
        qu.Lookup__c = account.Id;
        qu.Order_Due_Date__c = Date.newInstance(2020, 1, 1);
        qu.Name = 'test Company Quote';
        qu.OpportunityId = opp.id;
        qu.Customer_Pickup_Will_Call__c = true;
        qu.ContactId = con.id;
        
        Test.startTest();
        insert qu;

        // Attempt to change address
        qu.ShippingStreet = 'New Street';
        qu.ShippingCity = 'New City';
        qu.ShippingState = 'New State';
        qu.ShippingPostalCode = '12345';
        try {
            update qu;
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('Address cannot be changed if the quote is Will-Call.'));
        }   
         Test.stopTest();    
    }
}