/**
 * Created by cveli on 7/31/2025.
 */

public with sharing class runProductionScheduleAction {
    @InvocableMethod(Label='Run Production Schedule' Description='Runs the production schedule process')
    public static void run() {
        Datetime dt = Datetime.now().addMinutes(1);
        String cron = dt.format('s m H d M ? yyyy');
        String jobName = 'WorkOrdersWeekScheduler_' + dt.getTime();

        System.schedule(jobName, cron, new productionSchedulePrepareWOs());
    }
}