/**
 * Created by cveli on 5/15/2023.
 */

@IsTest
private class accountLogoPlacementTest {
    @IsTest
    static void testBehavior() {

        Contact cnt = new Contact();
        cnt.LastName = 'Test873682';
        cnt.Email = 'test873682@test.com';
        insert cnt;

        Account acc = new Account();
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        acc.Name = 'Test928633';
        acc.Email__c = 'test873682@test.com';
        acc.Default_Bill_to_Contact__c=cnt.Id;
        insert acc;

        ContentVersion contentVersion = new ContentVersion(
                Title          = 'a picture',
                PathOnClient   = 'Pic.jpg',
                VersionData    = Blob.valueOf('Test Content'),
                IsMajorVersion = true);
        insert contentVersion;

        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];

    //create ContentDocumentLink  record
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = acc.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.ShareType = 'V';
        cdl.Visibility = 'AllUsers';
        insert cdl;

        accountLogoPlacement.updateLogo(new list<id>{acc.Id});

        acc = [SELECT id, name, Label_Logo_Id__c from Account where id = : acc.Id];
        System.assertnotEquals(acc, null);
        System.assertnotEquals(acc.Label_Logo_Id__c, null);
        System.assertEquals(acc.Label_Logo_Id__c, contentVersion.id);
    }
}