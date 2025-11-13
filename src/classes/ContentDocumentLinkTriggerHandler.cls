/**
 * Created by cveli on 9/6/2024.
 */

public with sharing class ContentDocumentLinkTriggerHandler {
    public static void beforeInsert(List<ContentDocumentLink> contentDocumentLinks) {
        for(ContentDocumentLink cdl : contentDocumentLinks) {
            cdl.Visibility='AllUsers';

            if(cdl.LinkedEntityId != null && cdl.LinkedEntityId.getSobjectType() == Bundle__c.SObjectType) {

                Bundle__c bundle = new Bundle__c();
                bundle.Id = cdl.LinkedEntityId;
                bundle.File_Uploaded__c = true;
                update bundle;
            }
        }
    }


}