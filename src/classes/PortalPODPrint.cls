public without sharing class PortalPODPrint {

    public Packing_Slip__c slip { get; set; }

    public boolean hasAttachments {
        get {
            return slip != null && slip.Attachments != null && slip.Attachments.size() > 0;
        }
    }
    
    public PortalPODPrint(ApexPages.StandardController ctrl) {

        slip = [SELECT Id, 
                        (SELECT Id FROM Attachments WHERE ContentType = 'application/pdf' LIMIT 1) 
                    FROM Packing_Slip__c WHERE Id = :ctrl.getId()];
    }
}