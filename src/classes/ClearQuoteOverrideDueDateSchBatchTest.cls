@isTest
public class ClearQuoteOverrideDueDateSchBatchTest {
    
    @isTest
    public static void Test_Batch() {
        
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
        qu.Order_Due_Date__c = Date.newInstance(2020, 1, 2);
        qu.Previous_Due_Date__c = Date.newInstance(2020, 1, 1);
        qu.Name = 'test Company Quote';
        qu.OpportunityId = opp.id;
        qu.Customer_Pickup_Will_Call__c = true;
        qu.Override_Due_Date__c = Date.newInstance(2020, 1, 2);
        qu.Override_Due_DateTime_Stamped__c = DateTime.now().addHours(-25);
        insert qu;
        
        // Run the code
        Test.startTest();

        (new ClearQuoteOverrideDueDateScheduledBatch()).execute(null);
        
        Test.stopTest();
        
        // Verify Results
        qu = [SELECT Id, Order_Due_Date__c, Previous_Due_Date__c, Override_Due_Date__c, Override_Due_DateTime_Stamped__c FROM Quote WHERE Id = :qu.Id];
        System.assertEquals(Date.newInstance(2020, 1, 1), qu.Order_Due_Date__c);
        System.assertEquals(null, qu.Previous_Due_Date__c);
        System.assertEquals(null, qu.Override_Due_Date__c);
        System.assertEquals(null, qu.Override_Due_DateTime_Stamped__c);
    }
}