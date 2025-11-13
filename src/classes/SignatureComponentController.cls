global class SignatureComponentController {
    
    public id objParentId{get;set;}
	public String getJSStart() { return '<script>document.write('; } 
    public String getJSEnd() { return ')</script>'; }   
    public Boolean signatureAccepted {get;set;}
    
    
    
    @RemoteAction
    public static String uploadSignature(String b64SignData, String id){
        returnData ret = new returnData();
        ret.success = true;
        ret.message = 'Signature uploaded successfully';
        try{
            Blob signature = EncodingUtil.base64Decode(b64SignData);
            Attachment att = new Attachment();
            att.body = signature;
            att.ContentType = 'image/png';
            att.name = 'eSignature_dtd_' + Datetime.now().format('MM_dd_yyyy_HH_MM_ss');
            att.IsPrivate = false;
            att.ParentId = id;
            insert att;
            ID objParentId = (ID) id;
            Schema.SObjectType sobjectType = objParentId.getSObjectType();
            String sobjectName = sobjectType.getDescribe().getName();
            sObject s = Schema.getGlobalDescribe().get(sobjectName).newSObject() ;
            s.put('Id',objParentId);
            s.put('Most_Recent_Signature__c', att.Id);
            s.put('Signature_Date__c',date.today());
            update s;
        }catch(Exception e){
            ret.success = false;
            ret.message = e.getMessage();
        }    
 
        return JSON.serialize(ret);
    }
 
     private class returnData{
        Boolean success {get;set;}
        String message {get;set;}
    }
    
    @RemoteAction
    global static boolean saveSignature(String signatureBody, id parentId){
        try{
            system.debug('Record== ' + parentId);
            system.debug(signatureBody);
            Attachment a = new Attachment();
            a.ParentId =parentId;
            a.Body = EncodingUtil.base64Decode(signatureBody);
            a.ContentType = 'image/png';
            a.Name = 'Signature Capture.png';
            insert a;
            
            Schema.SObjectType sobjectType = parentId.getSObjectType();
            String sobjectName = sobjectType.getDescribe().getName();
            sObject s = Schema.getGlobalDescribe().get(sobjectName).newSObject() ;
            s.put('Id',parentId);
            s.put('Most_Recent_Signature__c', a.Id);
            s.put('Signature_Date__c',date.today());
            update s;
            return true;
        }catch(Exception e){
            system.debug(e);
            return false;
        }
        
    }
}