trigger UnavailabilityTrigger on Unavailability__c (before update,before insert,after update,after insert,after undelete, after delete) {
    if (Trigger.isAfter && !Boolean.valueOf(label.ShutDownTriggers)) {
        if (Trigger.isInsert) {
            UnavailabilityTriggerHandler.processReshedulingAfterInsert(Trigger.new);
        }
    }
}