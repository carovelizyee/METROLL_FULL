/**
 * Created by cveli on 7/18/2025.
 */

public class WorkOrderBatch implements Database.Batchable<SObject> {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id, Name
                                            FROM WorkOrder__c
                                            WHERE To_Be_Scheduled__c = TRUE
                                            AND (Work_Order_Due_Date__c <= :Date.today() OR Status__c = 'In Progress' OR Urgent__c = TRUE)
                                            AND Status__c != 'Completed'
                                            ORDER BY Urgent__c, Status__c DESC, Work_Order_Due_Date__c ASC]);
    }
    public void execute(Database.BatchableContext bc, List<WorkOrder__c> scope) {
        List<Id> ids = new List<Id>();
        for (WorkOrder__c wo : scope) ids.add(wo.Id);
        if (ids.size()>0) {
            System.enqueueJob(new SequentialWorkOrderQueue(ids, 0));
        }
    }
    public void finish(Database.BatchableContext bc) {}
}