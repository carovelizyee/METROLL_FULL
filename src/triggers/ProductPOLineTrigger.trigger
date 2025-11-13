trigger ProductPOLineTrigger on Product_PO_Line__c (after insert, after update, after delete, after undelete) {
    if(trigger.isAfter){
        if(trigger.isInsert){
            ProductPOLineTriggerHandler.Rollups(trigger.new);
        }
        if(trigger.isUpdate){
            ProductPOLineTriggerHandler.Rollups(trigger.new);
            ProductPOLineTriggerHandler.updateWorkOrderStatus(Trigger.newMap, Trigger.oldMap);
        }
    }
    if(trigger.isDelete){
        ProductPOLineTriggerHandler.Rollups(trigger.old);
    }
    if(trigger.isUndelete){
        ProductPOLineTriggerHandler.Rollups(trigger.new);
    }
}