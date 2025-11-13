trigger OrderToLoadingTrigger on Order_to_Loading_Event__c (after insert,after update,after delete, after undelete) {
    if(trigger.isAfter){
        if(trigger.isUpdate){
            OrderToLoadingTriggerHandler.rollUpTimeStamps(trigger.new,trigger.oldMap);
        }
        if(trigger.isInsert){
            OrderToLoadingTriggerHandler.rollUpTimeStamps(trigger.new,null);
            OrderToLoadingTriggerHandler.addBundles(trigger.new);
        }
        if(trigger.isdelete){
            OrderToLoadingTriggerHandler.rollUpTimeStamps(trigger.old,null);
        }
        if(trigger.isUndelete){
            OrderToLoadingTriggerHandler.rollUpTimeStamps(trigger.new,null);
        }
    }
}