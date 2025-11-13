trigger BundleTrigger on Bundle__c (before insert, after insert, after update) {
    BundleTriggerHandler handler = new BundleTriggerHandler();
    if (Trigger.isBefore && Trigger.isInsert) {
        handler.handleBeforeInsert(Trigger.new);
    }
    if (Trigger.isafter && Trigger.isInsert) {
        handler.handleAfterInsert(Trigger.new);
    }
    if (Trigger.isafter && Trigger.isUpdate) {
        handler.handleAfterUpdate(Trigger.new, trigger.oldmap);
    }
}