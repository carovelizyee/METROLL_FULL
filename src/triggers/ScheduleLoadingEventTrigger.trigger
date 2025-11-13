trigger ScheduleLoadingEventTrigger on Schedule_Loading_Event__c (after insert, after update) {
    if(trigger.isAfter){
        if(trigger.isinsert){
            ScheduleLoadingEventTriggerHandler.emailCustomersLoadingEventFinished(trigger.new,null);
            ScheduleLoadingEventTriggerHandler.addBundles(trigger.new);
        }
        if(trigger.isUpdate){
            ScheduleLoadingEventTriggerHandler.emailCustomersLoadingEventFinished(trigger.new,trigger.oldmap);
        }
    }

}