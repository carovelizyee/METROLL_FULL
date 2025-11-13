@isTest
public class QueryHelperTest {

    @isTest(SeeAllData=true)
    static void testGetOrgWideEmailAddressByEmail() {
        Test.startTest();
        // Call the static method to retrieve OrgWideEmailAddress by email
        OrgWideEmailAddress retrievedOWA = QueryHelper.getOrgWideEmailAddressByEmail('accounting@fontana.metroll.com');
        Test.stopTest();

        // Assert that the retrieved OrgWideEmailAddress is not null
        System.assertNotEquals(null, retrievedOWA, 'OrgWideEmailAddress not retrieved');

        // Assert that the retrieved OrgWideEmailAddress matches the inserted test data
        System.assertEquals('accounting@fontana.metroll.com', retrievedOWA.Address, 'Incorrect OrgWideEmailAddress Address');
    }

    @isTest(SeeAllData=true)
    static void getEmailTemplateByName_Null() {
        Test.startTest();
        // Call the static method with an email address that doesn't exist
        OrgWideEmailAddress retrievedOWA = QueryHelper.getOrgWideEmailAddressByEmail('nonexistent@example.com');
        Test.stopTest();

        // Assert that the retrieved OrgWideEmailAddress is null
        System.assertEquals(null, retrievedOWA, 'OrgWideEmailAddress should be null');
    }    
    
    @isTest
    static void testGetEmailTemplateByName() {
        // Create test data: EmailTemplate
        EmailTemplate testEmailTemplate = new EmailTemplate(
            Name = 'Test Template',
            Subject = 'Test Subject',
            Body = 'Test Body',
            FolderId = UserInfo.getUserId(), // Store in user's folder for testing
            DeveloperName = 'Test_Template',
            IsActive = true,
            TemplateType = 'text'
        );
        insert testEmailTemplate;

        Test.startTest();
        // Call the static method to retrieve EmailTemplate by name
        EmailTemplate retrievedEmailTemplate = QueryHelper.getEmailTemplateByName('Test Template');
        Test.stopTest();

        // Assert that the retrieved EmailTemplate is not null
        System.assertNotEquals(null, retrievedEmailTemplate, 'EmailTemplate not retrieved');

        // Assert that the retrieved EmailTemplate matches the inserted test data
        System.assertEquals('Test Template', retrievedEmailTemplate.Name, 'Incorrect EmailTemplate Name');
    }

    @isTest
    static void testGetEmailTemplateByName_Null() {
        Test.startTest();
        // Call the static method with a template name that doesn't exist
        EmailTemplate retrievedEmailTemplate = QueryHelper.getEmailTemplateByName('Nonexistent Template');
        Test.stopTest();

        // Assert that the retrieved EmailTemplate is null
        System.assertEquals(null, retrievedEmailTemplate, 'EmailTemplate should be null');
    }    
    
    @isTest
    static void testGetProfileById() {
        Profile testProfile = [SELECT Id, Name FROM Profile WHERE Name ='System Administrator' LIMIT 1];
        Test.startTest();
        // Call the static method to retrieve Profile by Id
        Profile retrievedProfile = QueryHelper.getProfileById(testProfile.Id);
        Test.stopTest();

        // Assert that the retrieved Profile is not null
        System.assertNotEquals(null, retrievedProfile, 'Profile not retrieved');

        // Assert that the retrieved Profile matches the inserted test data
        System.assertEquals('System Administrator', retrievedProfile.Name, 'Incorrect Profile Name');
    }

    @isTest
    static void testGetProfileById_Null() {
        Test.startTest();
        // Call the static method with a profile Id that doesn't exist
        Profile retrievedProfile = QueryHelper.getProfileById('01pVC000000FzuT');
        Test.stopTest();

        // Assert that the retrieved Profile is null
        System.assertEquals(null, retrievedProfile, 'Profile should be null');
    }    
    
}