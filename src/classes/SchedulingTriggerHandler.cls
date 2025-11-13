public class SchedulingTriggerHandler {
	public static void aDelete(Map<Id, Scheduling__c> oldMap) {
        Set<Id> workOrderIds = new Set<Id>();
        for(Scheduling__c sch :oldMap.values()){
            if(sch.WorkOrder__c != null){
                workOrderIds.add(sch.WorkOrder__c);
            }
        }
        if(workOrderIds.size() > 0){
            List<Scheduling__c> deleteScheduling = [SELECT id from Scheduling__c WHERE WorkOrder__c IN :workOrderIds];
            if(deleteScheduling.size() > 0){
                delete deleteScheduling;
            }
        }
    }
}