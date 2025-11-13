@isTest
public class ScheduleUserBatchesTest {
    @TestSetup
    static void makeData(){
        UserRole portalRole = [Select Id From UserRole Where PortalType = 'None' Limit 1];
        system.debug('portalRole is ' + portalRole);

        Profile profile1 = [Select Id from Profile where name = 'System Administrator'];
        User portalAccountOwner1 = new User(
        UserRoleId = portalRole.Id,
        ProfileId = profile1.Id,
        Username = System.now().millisecond() + 'test22314@test.com',
        Alias = 'batman',
        Email='bruce.wayne@wayneenterprises.com',
        EmailEncodingKey='UTF-8',
        Firstname='Bruce',
        Lastname='Wayne',
        LanguageLocaleKey='en_US',
        LocaleSidKey='en_US',
        TimeZoneSidKey='America/Chicago'
        );
        Database.insert(portalAccountOwner1);

        //User u1 = [Select ID From User Where Id =: portalAccountOwner1.Id];

        

        System.runAs ( portalAccountOwner1 ) {

        //Create contact
        Contact contact1 = new Contact(
        FirstName = 'Test',
        Lastname = 'McTesty',
        Email = System.now().millisecond() + 'test@test.com'
        );
        Database.insert(contact1);

        //Create account
        Account portalAccount1 = new Account(
        Name = 'TestAccount',
        OwnerId = portalAccountOwner1.Id,
        Email__c = 'test@test.com',
        Default_Bill_to_Contact__c = contact1.Id
        );
        Database.insert(portalAccount1);
        contact1.AccountId = portalAccount1.Id;
        update contact1;
        

        //Create user
        Profile portalProfile = [SELECT Id FROM Profile WHERE Name =: 'Portal'];
        User user1 = new User(
            Username = System.now().millisecond() + 'test123456@test.com',
            ContactId = contact1.Id,
            ProfileId = portalProfile.Id,
            Alias = 'test123',
            Email = 'test12345@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty',
            CommunityNickname = 'test12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US'
            );
        Database.insert(user1);
        }
    }
    @isTest
    public static void runBatches(){
        test.startTest();
            SchedulableContext sc = null;
            ScheduleUserBatches tsc = new ScheduleUserBatches();
            tsc.execute(sc);
        test.stopTest();
    }
}