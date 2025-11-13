public without sharing class Tier1WillCallCadenceAssignmentScheduler implements Schedulable {
    String query = 'SELECT TargetId, ActionCadenceId FROM ActionCadenceTracker WHERE ActionCadence.Name IN :actionCadenceName AND State = \'Running\' AND CreatedDate <= N_DAYS_AGO:13';
    Map<String, Object> binds = new Map<String, Object> {
        'actionCadenceName' => new Set<String> { Label.Tier_1_Will_Call_Accounts_Cadence }
    };
    
    public void execute(SchedulableContext sc) {
        BatchTier1WillCallCadenceAssignment b = new BatchTier1WillCallCadenceAssignment(query, binds); 
        Database.executeBatch(b, 1);
    }

    public static void scheduleMe(String cronExpression) {  // 0 5 */14 * *
        // Remove any existing scheduled jobs for this class
        try {
            System.abortJob('Tier1WillCallCadenceAssignmentScheduler');
        } catch (Exception e) {
            // Ignore if no existing job is found
        }

        // Create a new instance of the class
        Tier1WillCallCadenceAssignmentScheduler myScheduledInstance = new Tier1WillCallCadenceAssignmentScheduler();

        // Schedule the class using the provided cron expression
        String jobId = System.schedule('Tier1WillCallCadenceAssignmentScheduler', cronExpression, myScheduledInstance);
        System.debug('Job scheduled with ID: ' + jobId);
    }
}