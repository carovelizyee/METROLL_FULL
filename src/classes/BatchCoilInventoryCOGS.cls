global class BatchCoilInventoryCOGS implements Database.Batchable<sObject>, Schedulable{
    global void execute (SchedulableContext SC){
        BatchCoilInventoryCOGS b1 = new BatchCoilInventoryCOGS(); ID batchprocessid = Database.executeBatch(b1,10);  
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT id, Trigger_Update__c FROM Coil_Usage__c  ';    
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Coil_Usage__c> scopeList) {
        for(Coil_Usage__c cu : scopeList){
            if(cu.Trigger_Update__c){ cu.Trigger_Update__c = false;
            } else {
                cu.Trigger_Update__c = true;
            }
        }
        Database.update(scopeList, false) ;
        
    }     
    
    
    global void finish(Database.BatchableContext BC) { 
        
    }
    
    
}