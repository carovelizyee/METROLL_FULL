trigger BundleLineItemTrigger on Bundle_Line_Item__c (before insert, after insert, before update, after update, after delete, after undelete) {

    if(Trigger.isAfter){
        if(Trigger.isInsert){
            BundleLineItemTriggerHandler.afterInsert(Trigger.new);
        }
        if(Trigger.isUpdate){
            BundleLineItemTriggerHandler.afterUpdate(Trigger.new, Trigger.oldMap);
        }
        if(Trigger.isDelete){
            BundleLineItemTriggerHandler.afterDelete(Trigger.oldMap);
        }
        if(Trigger.isUndelete){
            BundleLineItemTriggerHandler.afterUndelete(Trigger.new);
        }
    }
    if(Trigger.isBefore){
        if(Trigger.isInsert){
            BundleLineItemTriggerHandler.beforeInsert(Trigger.new);
        }
        if(Trigger.isUpdate){
            BundleLineItemTriggerHandler.beforeUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}