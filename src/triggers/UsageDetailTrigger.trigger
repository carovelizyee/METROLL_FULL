/**
 * Created by cveli on 8/3/2023.
 */

trigger UsageDetailTrigger on Usage_Detail__c (after insert, after update ) {

    if(Trigger.isAfter) {
        UsageDetailTriggerHandler.calculateRollups(Trigger.new, Trigger.oldMap);
    }
}