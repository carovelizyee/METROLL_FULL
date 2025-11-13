trigger OrderTrigger on Order (before insert, after insert, after undelete, after delete, before update, after update) {

    if (trigger.isBefore && !Boolean.valueOf(label.ShutDownTriggers)) {
        if (Trigger.isInsert) {
            System.debug('Order before insert');
            OrderTriggerHandler.bInsert(trigger.new);
        }
        if (Trigger.isUpdate) {
            System.debug('Order before update');
            OrderTriggerHandler.bUpdate(trigger.new, trigger.oldMap);
        }
        
    }
    if (Trigger.isDelete) {
        OrderTriggerHandler.RollUps(trigger.old,null);
    }

    if (trigger.isAfter && !Boolean.valueOf(label.ShutDownTriggers)) {
        if (Trigger.isUpdate) {
            System.debug('order after update');
            OrderTriggerHandler.RollUps(trigger.new,trigger.oldMap);
            OrderTriggerHandler.aUpdate(trigger.new, trigger.oldMap);
        }
        if (Trigger.isInsert) {
            OrderTriggerHandler.CreateApprovalRecords(trigger.new,null);
            OrderTriggerHandler.RollUps(trigger.new,null);
            //OrderTriggerHandler.orderTotalAmountUpdate(trigger.newMap, null);
            //OrderTriggerHandler.SendOrderAcknowledgementEmailOnInsert(trigger.new);
        }
        if (Trigger.isUndelete) {
            OrderTriggerHandler.RollUps(trigger.new,null);
        }
    }
    if (trigger.isBefore && !Boolean.valueOf(label.ShutDownTriggers)) {
        if (Trigger.isUpdate) {
            OrderTriggerHandler.bUpdateSetStatus(trigger.new, trigger.oldMap);
        }
        
    }
    
}