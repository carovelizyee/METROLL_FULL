public without sharing class LabelGeneratorController {
    
    public Id recordId {get;set;}
    public Coil_Inventory__c record {get;set;}
    public Integer numPages {get;set;}
    public List<Integer> pages {get;set;}

    public LabelGeneratorController() {
        recordId = apexpages.currentpage().getparameters().get('id');
        record = getRecord(recordId);
        numPages = Integer.valueOf(apexpages.currentpage().getparameters().get('numPages'));
        pages = new List<Integer>();
        
        for(Integer i=1; i <= numPages; i++) {
            pages.add(i);
        }
    }

    public Coil_Inventory__c getRecord(Id id) {
        return [
            SELECT 
                Id,
                PO_Line_Description__c,
                Coil_Gauge__c,
                Coil_Weight__c,
                Coil_Vendor_Name__c,
                Coil_Width__c,
                Estimated_Linear_Ft__c,
                Reference_Vendor_Coil_ID__c,
                Name
            FROM
                Coil_Inventory__c
            WHERE 
                Id = :id
            LIMIT 1
        ];
    }
}