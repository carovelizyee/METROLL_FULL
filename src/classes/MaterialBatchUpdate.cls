Global class MaterialBatchUpdate implements Database.Batchable<sObject> {
    global Database.QueryLocator start(Database.BatchableContext BC)
    {
        String query = 'SELECT id,Work_Order_Qty_Reserved__c,valWorkOrderOnHold__c, '+
            '(SELECT Work_Order_Total_Linear_Ft__c,Net_Qty_Remaining__c,Status__c,Date_Created__c ' +
            'FROM WorkOrders1__r) '+
            'FROM Material__c';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext info, List<Material__c> scope){
           
            for(Material__c mat : scope){
                Decimal qty = 0; Decimal LF = 0;
                List<WorkOrder__c> materialWOs = [SELECT Work_Order_Total_Linear_Ft__c,Net_Qty_Remaining__c,Status__c,Date_Created__c FROM WorkOrder__c WHERE Needed_Coil_Name__c = : mat.Id];
                for(WorkOrder__c wo : materialWOs){
                    System.debug(wo.Status__c + ' ' + wo.Net_Qty_Remaining__c);
                    if((wo.Status__c == 'In Progress' || wo.Status__c == 'New') && wo.Net_Qty_Remaining__c != null)
                        qty = qty + wo.Net_Qty_Remaining__c;
                    if((wo.Status__c == 'Inventory Hold' || wo.Status__c == 'On Hold' || wo.Status__c == 'Credit Hold' || wo.Status__c == 'Production Hold' || wo.Status__c == 'Approval Hold')
                       && wo.Net_Qty_Remaining__c != null){
                        LF = LF + wo.Net_Qty_Remaining__c;
                    }
                }
                mat.Work_Order_Qty_Reserved__c = qty;
                mat.valWorkOrderOnHold__c = LF;
            }
            
            if(scope.size()>0) update scope;
    }  
    global void finish(Database.BatchableContext BC){
    }
    
    

}