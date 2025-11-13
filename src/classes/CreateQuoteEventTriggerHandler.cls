public without sharing class CreateQuoteEventTriggerHandler {
    
    public static void quoteTriggerCreate(List<CreateQuote__e> newList) {
        Map<Id,ID> quoteIds = new Map<Id,ID>();
        ID accountids;
        for(CreateQuote__e quo : newList){
            quoteIds.put(quo.Quote_Id__c,quo.Account_Id__c);
        }
        if(quoteIds.size()>0)
            SaveQuoteOntoAccount(quoteIds);
    }
    @future(callout=true)
    public static void SaveQuoteOntoAccount(Map<Id,ID> quoteIds) {
        for (Id quoteId : quoteIds.keySet()) {
            PageReference pdfPage = new PageReference('/quote/quoteTemplateDataViewer.apexp?id='+quoteId+'&&headerHeight=211&footerHeight=160&summlid=0EH46000000WwEC');
            Blob body;
            try {
                body = pdfPage.getContentAsPDF();  
            } catch (VisualforceException e) {
                body = Blob.valueOf('The file was not properly generated!');
            }
            if(body != null){
                ContentVersion cv = new ContentVersion();
                cv.Title = quoteId;
                cv.PathOnClient = quoteId+'.pdf';
                cv.VersionData = body;
                cv.IsMajorVersion = true;
                insert cv;
                
                //Get Content Document Id
                Id conDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cv.Id].ContentDocumentId;
                
                //Create ContentDocumentLink 
                ContentDocumentLink cdl = New ContentDocumentLink();
                cdl.LinkedEntityId = quoteIds.get(quoteId);
                cdl.ContentDocumentId = conDocId;
                cdl.shareType = 'V';
                cdl.Visibility = 'AllUsers';                       
                insert cdl;
                ContentDistribution cd = new ContentDistribution();
                cd.Name = 'Quote PDF - '+quoteId;
                cd.ContentVersionId = cv.id;
                cd.PreferencesAllowViewInBrowser= true;
                cd.PreferencesLinkLatestVersion=true;
                cd.PreferencesNotifyOnVisit=false;
                cd.PreferencesPasswordRequired=false;
                cd.PreferencesAllowOriginalDownload= true;
                insert cd;
                cd = [SELECT id, DistributionPublicUrl   FROM ContentDistribution WHERE id = :cd.id];
                quote quo = new quote();
                quo.id = quoteId;
                quo.Quote_Print_URL__c = cd.DistributionPublicUrl;
				update quo;
            }
        }
        
    }

}