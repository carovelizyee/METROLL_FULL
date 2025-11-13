public without sharing class PortalQuotePrintController {
    public Id RecordId {get;set;}
    public String pdfId {get;set;}
    public PortalQuotePrintController() {
        RecordId = apexpages.currentpage().getparameters().get('id');
        if(RecordId != null){
            Quote quo = [SELECT Id, Quote_Print_URL__c FROM Quote WHERE id =: RecordId ];
            pdfId = quo.Quote_Print_URL__c;
        }
    }

}