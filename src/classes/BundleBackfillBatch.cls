public class BundleBackfillBatch implements Database.Batchable<SObject>, Database.Stateful {

    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([
            SELECT Id 
            FROM Bundle__c 
            WHERE CreatedDate > 2023-01-01T00:00:00Z
        ]);
    }

    public void execute(Database.BatchableContext BC, List<SObject> scope) {
        Set<Id> bundleIds = new Set<Id>();
        for (SObject sObj : scope) {
            bundleIds.add((Id)sObj.get('Id'));
        }

        List<Bundle__c> bundleWithAllBLIS = new List<Bundle__c>([SELECT Id, Machine__c, Pre_Step_Machine__c, Total_Linear_Ft_Used__c,
                                                                    (SELECT Id, Quantity__c, Bundle__c, Order_Line_Item__c, Order_Line_Item__r.Total_Length_in_Inches__c, 
                                                                        Order_Line_Item__r.Work_Order_Number__c, Order_Line_Item__r.Work_Order_Number__r.Machine__c, 
                                                                        Order_Line_Item__r.Work_Order_Number__r.Pre_Step_Machine__c
                                                                    FROM Bundle_Line_Items__r WHERE isDeleted = False) 
                                                                    FROM Bundle__c WHERE Id IN :bundleIds]);
        if(bundleWithAllBLIS.isEmpty() || bundleWithAllBLIS.size() == 0){return;}

        for(Bundle__c bundle : bundleWithAllBLIS){
            bundle.Total_Linear_Ft_Used__c = 0;
            if(bundle.Bundle_Line_Items__r.isEmpty() || bundle.Bundle_Line_Items__r.size() == 0){ continue; }
            for(Bundle_Line_Item__c bli : bundle.Bundle_Line_Items__r){
                
                if(bli.Bundle__c == null || bli.Order_Line_Item__c == null){ continue; }
                bundle.Machine__c = bli.Order_Line_Item__r.Work_Order_Number__r.Machine__c;
                bundle.Pre_Step_Machine__c = bli.Order_Line_Item__r.Work_Order_Number__r.Pre_Step_Machine__c;
                
                if(bli.Order_Line_Item__c == null || bli.Order_Line_Item__r.Total_Length_in_Inches__c == null || bli.Quantity__c == null){ continue; }
                decimal totalLinearFtUsed = (bli.Quantity__c * bli.Order_Line_Item__r.Total_Length_in_Inches__c);
                bundle.Total_Linear_Ft_Used__c += totalLinearFtUsed;
            } 
        }

        //Divide by 12 to convert inches to feet
        for(Bundle__c bundle : bundleWithAllBLIS){
            if(bundle.Total_Linear_Ft_Used__c != null){
                bundle.Total_Linear_Ft_Used__c = bundle.Total_Linear_Ft_Used__c / 12;
            }
        }

        if(!bundleWithAllBLIS.isEmpty()){
            update bundleWithAllBLIS;
        }
    }

    public void finish(Database.BatchableContext BC) {
    }
}