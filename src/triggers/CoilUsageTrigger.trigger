trigger CoilUsageTrigger on Coil_Usage__c (after insert, after update, after delete, after undelete) {
    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            CoilUsageTriggerHandler.Rollups(Trigger.new, null);
        }
        if (Trigger.isUpdate) {
            CoilUsageTriggerHandler.Rollups(Trigger.new, Trigger.oldMap);
        }
    }
    if (Trigger.isDelete) {
        CoilUsageTriggerHandler.Rollups(Trigger.old, null);
    }
    if (Trigger.isUndelete) {
        CoilUsageTriggerHandler.Rollups(Trigger.new, null);
    }
}