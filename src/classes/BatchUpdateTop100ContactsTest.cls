@isTest
public class BatchUpdateTop100ContactsTest {
    @isTest
    public static void testBatch(){
         // Data setup
         Contact con = new Contact();
         con.LastName = 'Test con';
         con.Total_Amount__c = 1000;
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
 
         test.startTest();
            SchedulableContext sc = null;
            BatchUpdateTop100Contacts tsc = new BatchUpdateTop100Contacts();
            tsc.execute(sc);
         test.stopTest();
    }
}