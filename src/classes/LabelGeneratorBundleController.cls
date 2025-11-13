public without sharing class LabelGeneratorBundleController {
    
    public Id recordId { get; set; }
    public Bundle__c record { get; set; }
    public Integer numPages { get; set; }
    public Boolean smallerFont { get; set; }
    public List<Integer> pages { get; set; }
    public Boolean specialLabel { get; set; }
    public String iccLabel { get; set; }

    public List<List<Bundle_Line_Item__c>> batchedItems {
        get {
            List<List<Bundle_Line_Item__c>> toReturn = new List<List<Bundle_Line_Item__c>>();
            List<Bundle_Line_Item__c> cBatch = new List<Bundle_Line_Item__c>();
            for (Bundle_Line_Item__c item : record.Bundle_Line_Items__r) {
                cBatch.add(item);
                if (cBatch.size() >= 4) {
                    toReturn.add(cBatch);
                    cBatch = new List<Bundle_Line_Item__c>();
                }
            }
            if (cBatch.size() > 0) {
                toReturn.add(cBatch);
                cBatch = new List<Bundle_Line_Item__c>();
            }
            return toReturn;
        }
    }

    public LabelGeneratorBundleController() {
        recordId = apexpages.currentpage().getparameters().get('id');
        record = getRecord(recordId);
        numPages = 2;
        try {
            numPages = Integer.valueOf(apexpages.currentpage().getparameters().get('numPages'));
        } catch (Exception ex) {}
        
        pages = new List<Integer>();
        for (Integer i = 1; i <= numPages; i++) {
            pages.add(i);
        }
    }

    public Bundle__c getRecord(Id id) {
        smallerFont = false;
        specialLabel = false;

        Bundle__c bun = [SELECT Id, Weight__c, WorkOrder__r.Order_No_SF__r.OrderNumber, WorkOrder__r.Order_No_SF__r.OrderReferenceNumber, WorkOrder__r.Order_No_SF__r.Account.Name, name,
                         WorkOrder__r.Order_No_SF__r.Account.Label_Logo__c,WorkOrder__r.Order_No_SF__r.Account.Label_Logo_Id__c,
                         WorkOrder__r.Record_Type_Dev_Name__c,
                        (SELECT Id, Quantity__c, Order_Line_Item__r.Line_Item_Number__c,
                                Order_Line_Item__r.Num_Qty_of_Pieces__c, Order_Line_Item__r.Order_Line_Description__c,
                                Order_Line_Item__r.ProductID__r.Sub_Family_1__c,
                                Order_Line_Item__r.ProductID__r.Sub_Family_2__c,
                                Order_Line_Item__r.ProductID__r.Profile__c,
                                Order_Line_Item__r.ProductID__r.Material_Record_Type__c
                        FROM Bundle_Line_Items__r)
                    FROM Bundle__c WHERE Id = :id LIMIT 1];
        if(bun != null && bun.WorkOrder__r != null && bun.WorkOrder__r.Order_No_SF__r != null && bun.WorkOrder__r.Order_No_SF__r.OrderReferenceNumber != null && bun.WorkOrder__r.Order_No_SF__r.OrderReferenceNumber.length() > 20){
            smallerFont = true;
        }
        if(bun != null && bun.WorkOrder__r != null && bun.WorkOrder__r.Order_No_SF__r != null && bun.WorkOrder__r.Order_No_SF__r.Account != null && bun.WorkOrder__r.Order_No_SF__r.Account.Label_Logo_Id__c != null){
            specialLabel = true;
        }


        if(bun.Bundle_Line_Items__r.size()>0){
            Boolean addIccLabel = false;

            for(Bundle_Line_Item__c bli : bun.Bundle_Line_Items__r) {
                if (bli.Order_Line_Item__c != null && bli.Order_Line_Item__r.ProductID__c != null) {
                    String description = bli.Order_Line_Item__r.Order_Line_Description__c;
                    String subFam1 = bli.Order_Line_Item__r.ProductID__r.Sub_Family_1__c;
                    String profile = bli.Order_Line_Item__r.ProductID__r.Profile__c;
                    String matRecType = bli.Order_Line_Item__r.ProductID__r.Material_Record_Type__c;

                    if (String.isNotBlank(matRecType) && matRecType == 'MANUFACTURED') {
                        if ((String.isNotBlank(description) && description.contains('B-DECK')) ||
                                (String.isNotBlank(subFam1) && subFam1.contains('B-DECK')) ||
                                (String.isNotBlank(profile) && profile.contains('B-DECK'))) {
                            addIccLabel = true;
                            break;
                        }
                    }
                }
            }
            if(addIccLabel) {
                iccLabel = Label.ICC_number;
            }
        }



        return bun;
    }
}