trigger MaterialTrigger on Material__c (after update) {
    if(trigger.isAfter && !Boolean.valueOf(label.ShutDownTriggers)){
        if(trigger.isUpdate){
            System.debug('Material after update');
            MaterialTriggerHandler.rollUps(Trigger.new, Trigger.oldMap);
        }
    }
}