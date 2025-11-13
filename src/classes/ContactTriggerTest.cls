@isTest(SeeAllData=true)
public class ContactTriggerTest {
    @isTest
    public static void addContact() {   
        Test.startTest();
        
        /*Campaign campaign = new Campaign();
        CampaignCustomSetting__c campCustomSetting = CampaignCustomSetting__c.getOrgDefaults();
        system.debug('campCustomSetting.Name__c'+campCustomSetting.Name__c);
        
        if (!String.isBlank(campCustomSetting.Name__c)){
            campaign = [SELECT ID, Name FROM Campaign WHERE Name = :campCustomSetting.Name__c];
        }*/
        
        Contact portalCnt = new Contact();
        portalCnt.LastName = 'Test978323';
        insert portalCnt;
        
        List<Contact> campaignContactList = new  List<Contact>();
		campaignContactList = [SELECT Id, Name FROM Contact WHERE Id IN (SELECT ContactId FROM CampaignMember WHERE CampaignId ='7018F000000IWhCQAW' AND ContactId != null)];
        Set<Id> capiagnContactIds = new Set<Id>();
        for(Contact cntRecord : campaignContactList){            
            capiagnContactIds.add(cntRecord.Id);
        }
        
        system.assert(!capiagnContactIds.contains(portalCnt.Id));
        //Test.stopTest();
        
        //Test.startTest();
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
        
        portalCnt.Title = 'Test01';
        update portalCnt;
        
        List<Contact> campaignContactList1 = new  List<Contact>();
		campaignContactList1 = [SELECT Id, Name FROM Contact WHERE Id IN (SELECT ContactId FROM CampaignMember WHERE CampaignId ='7018F000000IWhCQAW' AND ContactId != null)];
        Set<Id> capiagnContactIds1 = new Set<Id>();
        for(Contact cntRecord : campaignContactList1){            
            capiagnContactIds1.add(cntRecord.Id);
        }
        Test.stopTest();
    }
}