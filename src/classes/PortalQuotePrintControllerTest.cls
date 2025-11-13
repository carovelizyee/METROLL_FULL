@isTest
public class PortalQuotePrintControllerTest {
    private static testMethod void test() {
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
        
        Quote o = new Quote();
        o.Lookup__c = account.Id;
        o.Order_Due_Date__c = date.today();
        o.Name = 'test Company Quote';
        o.OpportunityId = opp.id;
        o.Customer_Pickup_Will_Call__c = true;
        insert o;
        
        
        Test.startTest();
        Test.setCurrentPage(Page.PortalQuotePrint);
        
        apexpages.currentpage().getparameters().put('Id', o.Id);
        
        
        PortalQuotePrintController controller = new PortalQuotePrintController();
        
        Test.stopTest();
    }
    
}