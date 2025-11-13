public with sharing class UploadQCFormModalController {
    
     @AuraEnabled
    public static List<Id> uploadFile(FileWrapper file, Id recordId) {
        System.debug('uploadFile');
        System.debug(file);
        System.debug(file.base64);
        System.debug(recordId);
        if(String.isBlank(recordId) || recordId == null) { throw new AuraHandledException('Invalid Work Order Id'); }

        List<WorkOrder__c> workOrders = [SELECT Id, Name FROM WorkOrder__c WHERE Id = :recordId LIMIT 1];
        if(workOrders.isEmpty()) { throw new AuraHandledException('Work Order not found');}

        List<Id> cdlIds = new List<Id>();

        ContentVersion cv = createContentVersion(file.base64, workOrders[0].Name + '_QC_Form.pdf');
        ContentDocumentLink cdl = createContentLink(cv.Id, recordId);
        cdlIds.add(cdl.Id);
        if (cv == null || cdl == null) {
            return null;
        }
        else{
            if(String.isNotBlank(recordId)) {
                WorkOrder__c workOrder = new WorkOrder__c();
                workOrder.Id = recordId;
                workOrder.QC_Form_Uploaded__c = true;
                update workOrder;
            }
        }


        return cdlIds;
    }
  
    private static ContentVersion createContentVersion(String base64, String filename) {
        ContentVersion cv = new ContentVersion();
        cv.VersionData = EncodingUtil.base64Decode(base64);
        cv.Title = filename;
        cv.PathOnClient = filename;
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