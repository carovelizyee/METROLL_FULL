@isTest
public class SendPortalUserInviteToAccountOwnerHTest {
    @isTest
    public static void testCreateUser(){
        
        Contact contactRecord = new Contact();
        contactRecord.LastName = 'Test897233';
        contactRecord.Email = 'test@test.com';
        INSERT contactRecord;
        
        Account accountRecord = new Account();
        accountRecord.Name = 'Test982632';
        accountRecord.Email__c = 'test873682@test.com';
        accountRecord.ShippingCity = 'San Diego';
        accountRecord.ShippingStreet = '123 Street Test';
        accountRecord.ShippingStateCode = 'CA';
        accountRecord.ShippingPostalCode = '92020';
        accountRecord.BillingCity = 'San Diego';
        accountRecord.BillingStreet = '123 Street Test';
        accountRecord.BillingStateCode = 'CA';
        accountRecord.BillingPostalCode = '92020';
        accountRecord.Default_Bill_to_Contact__c = contactRecord.Id;
        INSERT accountRecord;
        
        Test.startTest();
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        system.runAs(thisUser){
            Profile profileRec  = [SELECT Id FROM Profile WHERE Name = 'System Administrator' limit 1]; 
            User UserRecord = new User(LastName = 'Test Code1',
                                       Email = 'test@testttt.com',
                                       Alias = 'Tcode',
                                       Username = 'test1234444@tes1ttt.com',
                                       CommunityNickname = 'test146345734672',
                                       LocaleSidKey = 'en_US',
                                       TimeZoneSidKey = 'GMT',
                                       ProfileId = profileRec.Id,
                                       LanguageLocaleKey = 'en_US',
                                       EmailEncodingKey = 'UTF-8');
                  
            INSERT UserRecord; 
        }
        Test.stopTest();
    }
        @isTest
    public static void testCommunityUser(){

        Test.startTest();
        List<User> testUser = [SELECT Id FROM User WHERE Contact.Account.Owner.Email != null LIMIT 1];
        SendPortalUserInviteToAccountOwnerHand.checkUser(testUser);
        Test.stopTest();
    }
}