@IsTest
public with sharing class UploadQCFormModalControllerTest {
   
    @TestSetup 
    static void initTestData() {
        TestDataFactory.initTestData();
    }

    @IsTest
    public static void uploadFileTest() {

        Test.startTest();
        List<Id> resultId = new List<Id>();
        UploadQCFormModalController.FileWrapper fileList = new UploadQCFormModalController.FileWrapper(
            'UnitTestAttachmentBody',
            'test name'
        );
        List<WorkOrder__c> woLst = [
            SELECT Id, Name
            FROM WorkOrder__c
        ];
        if(!woLst.isEmpty()) {
            resultId = UploadQCFormModalController.uploadFile(fileList, woLst[0].Id);

        }
        Test.stopTest();
        System.assert(!resultId.isEmpty());
    }

}