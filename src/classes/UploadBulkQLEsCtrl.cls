public class UploadBulkQLEsCtrl {
    public Id recordId {get;set;}
    public Order ord {get;set;}
    public Attachment attachmentObj {get;set;}
    public String AttachmentName {get;set;}
    public Blob file {get;set;}
    public Boolean fileUploaded {get;set;}
    public UploadBulkQLEsCtrl(ApexPages.StandardController controller){
        recordId = apexpages.currentpage().getparameters().get('id');
        System.debug('Record ID' + recordId);
        
    }
    
    public void uploadCSV(){
        attachmentObj = new Attachment();
        attachmentObj.parentId = recordId;
        String namingConvention = 'Bulk QLE';
        if(AttachmentName == null || AttachmentName == '' || AttachmentName == namingConvention){
            AttachmentName = 'Bulk QLE';
        }
        attachmentObj.Name = AttachmentName +'.csv';
        attachmentObj.body = file;
        insert attachmentObj;
        Attachment attach = [SELECT Id, OwnerId, Name, Body, ContentType, ParentId From Attachment WHERE id = :attachmentObj.id];
            
        ContentVersion cVersion = new ContentVersion();
        cVersion.ContentLocation = 'S'; 
        cVersion.PathOnClient = attach.Name;
        cVersion.Origin = 'C';
        cVersion.OwnerId = attach.OwnerId;
        cVersion.Title = attach.Name;
        cVersion.VersionData = attach.Body;
        Insert cVersion;
        Id conDocument = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cVersion.Id].ContentDocumentId;
        ContentDocumentLink cDocLink = new ContentDocumentLink();
        cDocLink.ContentDocumentId = conDocument;
        cDocLink.LinkedEntityId = attach.ParentId;
        cDocLink.ShareType = 'I';
        cDocLink.Visibility = 'AllUsers';
        Insert cDocLink;
        
        file = null;
        fileUploaded = true;
        Id docId = attachmentObj.id;
        System.debug(docId);
        attachmentObj = new Attachment();
        ContentVersion cv = [SELECT VersionData, ContentDocumentId FROM ContentVersion WHERE id = :cVersion.id LIMIT 1];
        
        List<String> lines = BulkOLIsCSVParser.ExtractAllCSVLines(cv.VersionData.toString());
        String headersLine = lines.remove(0);
        
        Database.executeBatch(new BulkQLEsCSVBatch(headersLine, lines, recordId), 20);
        
    }
    public PageReference returntoquote() {
        return new PageReference('/'+ recordId);
    }

}