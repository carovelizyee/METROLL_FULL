@IsTest
public with sharing class FileUploaderControllerTest {
    @TestSetup static void initTestData() {
        TestDataFactory.initTestData();
    }

    @IsTest
    public static void uploadFileTest() {
        //String base64 = EncodingUtil.base64Encode('Unit Test Attachment Body');
        Test.startTest();
        List<Id> resultId = new List<Id>();
        FileUploaderController.FileWrapper fileList = new FileUploaderController.FileWrapper(
            'UnitTestAttachmentBody',
            'test name'
        );
        List<WorkOrder__c> woLst = [
            SELECT Id, (SELECT Id FROM Bundles__r)
            FROM WorkOrder__c
        ];
        if(!woLst.isEmpty() && !woLst[0].Bundles__r.isEmpty()) {
            resultId = FileUploaderController.uploadFile(fileList, woLst[0].Bundles__r[0].Id, 'testTracking');

            System.assertEquals(true, FileUploaderController.filesUploaded('testTracking'));
        }
        Test.stopTest();
        System.assert(!resultId.isEmpty());
    }
}