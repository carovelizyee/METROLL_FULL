trigger SchedulingTrigger on Scheduling__c (after delete) {
    if(trigger.isDelete && trigger.isAfter){
        SchedulingTriggerHandler.aDelete(trigger.oldMap);
    }
}