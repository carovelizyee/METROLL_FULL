@isTest
public class CreateQuoteEventTriggerHandlerTest {
    @isTest
    public static void Test_CreateEvent() {
        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        insert cnt;
        Account a = new Account();
        a.Name = 'Test982632';
        a.Email__c = 'test873682@test.com';
        a.Default_Bill_to_Contact__c = cnt.Id;
        insert a;
        Opportunity opp = new Opportunity();
        opp.AccountId = a.id;
        opp.Name = 'test company opportunity';
        opp.CloseDate = date.today();
        opp.StageName = 'Proposal';
        opp.Pricebook2Id = '01s46000003EqJI';
        opp.Order_Generated__c = false;
        insert opp;

        Quote o = new Quote();
        o.Lookup__c = a.Id;
        o.Order_Due_Date__c = date.today();
        o.Name = 'test Company Quote';
        o.OpportunityId = opp.id;
        o.Customer_Pickup_Will_Call__c = true;
        insert o;
        
        List<CreateQuote__e> createquoteevents = new List<CreateQuote__e>();
        createquoteevents.add(new CreateQuote__e(Quote_Id__c = o.id, Account_Id__c = a.id));
        Test.startTest();
        List<Database.SaveResult> results = EventBus.publish(createquoteevents);
        Test.stopTest();
        
    }
    
}