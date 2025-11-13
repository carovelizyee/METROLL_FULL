public with sharing class UnavailabilityTriggerHandler {
    public static Boolean isExecutable = true;
    public static void processReshedulingAfterInsert(List<Unavailability__c> triggerNew) {
        if (!isExecutable) {
            return;
        }
        
        Set<Id> uaIds = new Set<Id>();

        for (Unavailability__c ua : triggerNew) {
            if (Date.newinstance(ua.StartTime__c.year(), ua.StartTime__c.month(), ua.StartTime__c.day()) == Date.today()) {
                uaIds.add(ua.Id);
            }
        }

        if (!uaIds.isEmpty()) {
            WorkOrdersWeekScheduleBatch b = new WorkOrdersWeekScheduleBatch(true, null);
            Database.executeBatch(b, 1);
        }
    } 
}