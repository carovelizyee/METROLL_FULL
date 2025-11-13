trigger InvoiceTrigger on Invoice__c (after insert, after update, after delete, after undelete, before update) {
    if(trigger.isAfter){
        if(trigger.isInsert){
            InvoiceTriggerHandler.RollUps(trigger.new);
        }
        if(trigger.isUpdate){
            InvoiceTriggerHandler.RollUps(trigger.new);
        }
        if(trigger.isDelete){
            InvoiceTriggerHandler.RollUps(trigger.old);
        }
        if(trigger.isUndelete){
            InvoiceTriggerHandler.RollUps(trigger.new);
        }
    }
    if (Trigger.isBefore) {
        if (Trigger.isUpdate) {
            InvoiceTriggerHandler.SetStatusPaid(Trigger.new);
        }
    }
    if (Trigger.isAfter) {
        if (Trigger.isUpdate) {
            InvoiceTriggerHandler.SetStatusPaidonOrder(Trigger.new);
        }
    }
}