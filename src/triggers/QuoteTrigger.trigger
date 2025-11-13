trigger QuoteTrigger on Quote (before insert, before update, after insert, after update) {
    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            QuoteTriggerHandler.quoteTriggerBeforeInsert(Trigger.new);
        }
        if (Trigger.isUpdate) {
            QuoteTriggerHandler.quoteTriggerBeforeUpdate(Trigger.new, Trigger.oldMap);
            QuoteTriggerHandler.SetOverrideDueDate(Trigger.new,Trigger.oldMap);
        }
    }

    if (Trigger.isAfter) {
        if(Trigger.isInsert)
            QuoteTriggerHandler.quoteTriggerUpdate(Trigger.new,null);
        if(Trigger.isUpdate)
            QuoteTriggerHandler.quoteTriggerUpdate(Trigger.new,Trigger.oldMap);
    }
}