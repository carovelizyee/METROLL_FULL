public with sharing class FileUploaderController {

    @AuraEnabled
    public static boolean filesUploaded(string trackingToken) {
        System.debug('filesUploaded');
        List<ContentVersion> cvs = [SELECT id,Tracking_Token__c from ContentVersion where Tracking_Token__c = :trackingToken];
        System.debug(trackingToken);
        System.debug(cvs);
        return cvs.size()>0;
    }
    @AuraEnabled
    public static List<Id> uploadFile(FileWrapper file, Id recordId, String trackingToken) {
        System.debug('uploadFile');


        //FileWrapper file = (FileWrapper) JSON.deserialize(filedata,FileWrapper.class);
        system.debug(file);
        system.debug(file.filename);
        //system.debug(files[0]);
        //system.debug(files[1]);

        System.debug(recordId);
        System.debug(trackingToken);
        /*Bundle__c bundle = [SELECT Id, Name FROM Bundle__c WHERE WorkOrder__c = :recordId];

        Id parentId = bundle != null ? bundle.Id : recordId;*/

        List<Id> cdlIds = new List<Id>();

        ContentVersion cv = createContentVersion(file.base64, file.filename,trackingToken);
        ContentDocumentLink cdl = createContentLink(cv.Id, recordId);
        cdlIds.add(cdl.Id);
        if (cv == null || cdl == null) {
            return null;
        }
        else{
            if(String.isNotBlank(recordId) &&  (recordId.getSobjectType().toString() == 'Bundle__c')) {
                Bundle__c bundle = new Bundle__c();
                bundle.Id = recordId;
                bundle.File_Uploaded__c = true;
                update bundle;
            }
        }


        return cdlIds;
    }
  
    private static ContentVersion createContentVersion(String base64, String filename, string trackingToken) {
        ContentVersion cv = new ContentVersion();
        cv.VersionData = EncodingUtil.base64Decode(base64);
        cv.Title = filename;
        cv.PathOnClient = filename;
        cv.Tracking_Token__c = trackingToken;
        try {
            insert cv;
            return cv;
        } catch(DMLException e) {
            System.debug(e);
            return null;
        }
    }


    private static ContentDocumentLink createContentLink(String contentVersionId, String recordId) {
        if (contentVersionId == null || recordId == null) { return null; }
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = [
            SELECT ContentDocumentId 
            FROM ContentVersion 
            WHERE Id =: contentVersionId
        ].ContentDocumentId;
        cdl.LinkedEntityId = recordId;
        // ShareType is either 'V', 'C', or 'I'
        // V = Viewer, C = Collaborator, I = Inferred
        cdl.ShareType = 'V';
        cdl.Visibility = 'AllUsers';
        try {
            insert cdl;
            return cdl;
        } catch(DMLException e) {
            System.debug(e);
        return null;
        }
    }


    public class FileWrapper {
        @AuraEnabled public String base64 {get;set;}
        @AuraEnabled public String filename {get;set;}

        public FileWrapper() {
            this.base64 = null;
            this.filename = null;
        }

        public FileWrapper(
            String base64,
            String filename
        ) {
            this();
            this.base64 = base64;
            this.filename = filename;
        }
    }
}