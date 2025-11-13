public class BatchTier1WillCallCadenceAssignment implements Database.Batchable<sObject> {
    @TestVisible
    private static List<ActionCadenceTracker> FAKE_SCOPE_TEST_ONLY;
    private String query;
    private Map<String, Object> bindMap;

    public BatchTier1WillCallCadenceAssignment(String query, Map<String, Object> bindMap) {
        this.query = query;
        this.bindMap = bindmap;
    }

    public List<ActionCadenceTracker> start(Database.BatchableContext bc) {
        // System.debug('>>>> start ' + query);
        if (Test.isRunningTest()) {
            return FAKE_SCOPE_TEST_ONLY;
        } else {
            return Database.queryWithBinds(query, bindMap, AccessLevel.SYSTEM_MODE);
        }
    } 

    // The batch job executes and operates on one batch of records
    public void execute(Database.BatchableContext bc, List<ActionCadenceTracker> scope){
            Set<Id> contactIds = new Set<Id>();
            for (ActionCadenceTracker tracker : scope) {
                if (tracker.TargetId.getSObjectType() != Schema.Contact.SObjectType) { continue; }
                contactIds.add(tracker.TargetId);
            }
    
            if (contactIds.isEmpty()) { return; }
    
            Map<Id, Contact> contacts = new Map<Id, Contact>([SELECT Id, (SELECT Id FROM Tasks WHERE TYPE = 'Call' AND CompletedDateTime >= N_DAYS_AGO:14) FROM Contact WHERE Id IN :contactIds]);
    
            Set<Id> contactsWithoutCallsInLast14Days = new Set<Id>();
            for (Id contactId : contacts.keySet()) {
                Contact contact = contacts.get(contactId);
                if (contact.Tasks.isEmpty() == false) { continue; }
                contactsWithoutCallsInLast14Days.add(contactId);
            }
    
            if (contactsWithoutCallsInLast14Days.isEmpty()) { return; }
    
            List<ActionCadenceTracker> trackersToProcess = new List<ActionCadenceTracker>();
            for (ActionCadenceTracker tracker : scope) {
                if (contactsWithoutCallsInLast14Days.contains(tracker.TargetId) == false) { continue; }
                trackersToProcess.add(tracker);
            }
    
            Map<String, Object> flowInputs = new Map<String, Object>();
            flowInputs.put('AssigneeId', Label.Tier_1_Will_Call_Accounts_Cadence_Second_Assignee);
            flowInputs.put('inputActionCadenceTrackers', trackersToProcess);
    
            Flow.Interview.Remove_and_Re_Add_Target_to_Cadence flow = new Flow.Interview.Remove_and_Re_Add_Target_to_Cadence(flowInputs);
            if (!Test.isRunningTest()) {
                flow.start();
            }
    }

    // The batch job finishes
    public void finish(Database.BatchableContext bc){
        // System.debug('>>>> finish ' + job.Status);
        // AsyncApexJob job = [SELECT Id, Status FROM AsyncApexJob WHERE Id = :bc.getJobId()]; 
    }
}