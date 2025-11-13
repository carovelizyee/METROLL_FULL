global class BatchCoilClearanceLF implements Database.Batchable<sObject>, Schedulable {
    
    global static void schedule() {
        System.schedule('Hourly Clearance Coil Rollups 00', '0 0 * * * ?', new BatchCoilClearanceLF());
        System.schedule('Hourly Clearance Coil Rollups 15', '0 15 * * * ?', new BatchCoilClearanceLF());
        System.schedule('Hourly Clearance Coil Rollups 30', '0 30 * * * ?', new BatchCoilClearanceLF());
        System.schedule('Hourly Clearance Coil Rollups 45', '0 45 * * * ?', new BatchCoilClearanceLF());
    }
    
    global void execute(SchedulableContext SC) {
        Database.executeBatch(new BatchCoilClearanceLF(),10);
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT id, Coil_PO_Line_Item__c, Purchased__c, Active__c, Approved_for_Portal__c, Estimated_Value_in_Coil_Inventory__c '+
            'FROM Clearance_Product__c WHERE Coil_PO_Line_Item__c != null AND Purchased__c = false';        
        
        return Database.getQueryLocator(query);
        
    }
    global void execute(Database.BatchableContext BC, List<Clearance_Product__c> cps) {
        SET<ID> CIids = new set<Id>();
        for(Clearance_Product__c cp : cps){
            CIids.add(cp.Coil_PO_Line_Item__c);
        }
        List<Coil_Inventory__c> ciList = [SELECT id, PO_Line_No__c, Estimated_Linear_Ft__c,Total_Linear_Ft_Remaining__c, Coil_Used_Completely__c 
                                          FROM Coil_Inventory__c WHERE PO_Line_No__c IN :CIids];
        Map<id,Coil_Inventory__c> ciMap = new Map<Id,Coil_Inventory__c>();
        for(Coil_Inventory__c ci : ciList){
            ciMap.put(ci.PO_Line_No__c,ci);
        }
        List<Clearance_Product__c> cpsToUpdate = new List<Clearance_Product__c>();
        for(Clearance_Product__c cp : cps){
            if(ciMap.get(cp.Coil_PO_Line_Item__c) != null){
                Coil_Inventory__c ci = ciMap.get(cp.Coil_PO_Line_Item__c);
                if(ci.Estimated_Linear_Ft__c != null){
                    cp.Estimated_Value_in_Coil_Inventory__c = ci.Total_Linear_Ft_Remaining__c;
                }
                if(ci.Total_Linear_Ft_Remaining__c != null){
                    cp.Est_LF_Remaining__c = ci.Estimated_Linear_Ft__c;
                }
                if(ci.Coil_Used_Completely__c){
                    cp.Purchased__c = true;
                }
                cpsToUpdate.add(cp);
            }
        }
        if(cpsToUpdate.size() >0 )
            update cpsToUpdate;     
    }
    
    global void finish(Database.BatchableContext BC) { 
    }
}