public with sharing class CreateUnavailabilityPageController {
    public Id recordId { get;set; }
    public String recordType { get;set; }

    public CreateUnavailabilityPageController(ApexPages.StandardController controller) {
        recordId  = (Id) ApexPages.CurrentPage().getparameters().get('id');
        recordType = recordId.getSObjectType().getDescribe().getLabel();
    }
}