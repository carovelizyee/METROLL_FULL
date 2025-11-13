global class WorkOrdersWeekScheduler implements Schedulable {

    global void execute(SchedulableContext sc) {

        Boolean cancontinue = true;
		Set<Id> woIds = new Set<Id>();
        List<Scheduling__c> toDelete = [SELECT Id, WorkOrder__c FROM Scheduling__c];
        for (Scheduling__c sch : toDelete) {
            if (sch.WorkOrder__c != null) {
                woIds.add(sch.WorkOrder__c);
            }
        }
        try {
            delete toDelete;
        } catch (Exception e) {
            cancontinue = false;
            senderrorEmail('Error deleting Scheduling__c records: ' + e.getMessage(), true);
            System.debug('Error deleting Scheduling__c records: ' + e.getMessage());
        }


        // Commenting this out because if a 2-step WO spans 2 Days, we don't want to clear the Pre_Machine_Schedule_End__c because if we do, the second day will be scehduled on the Pre_Step_Machine__c again
        /*if (woIds.size() > 0) {
            Set<String> WORK_ORDER_STATUSES = new Set<String> { 'New', 'In Progress' };
            List<WorkOrder__c> wos = [SELECT Id FROM WorkOrder__c WHERE Id IN :woIds AND Pre_Machine_Schedule_End__c != null AND Status__c IN :WORK_ORDER_STATUSES];
            for (WorkOrder__c wo : wos) {
                wo.Pre_Machine_Schedule_End__c = null;
            }
            update wos;
        }*/

        if(cancontinue) {
            try {
                WorkOrdersWeekSchedule.assignTimeToRepair();

                WorkOrdersWeekSchedule.prepareWOToBeScheduled();

                WorkOrdersWeekSchedule.assignLunchBreaks();
            } catch (Exception e) {

                cancontinue = false;
                senderrorEmail('Error in WorkOrdersWeekScheduler: ' + e.getMessage(), true);
                System.debug('Error in WorkOrdersWeekScheduler: ' + e.getMessage());
            }
            if(cancontinue) {
                WorkOrdersWeekScheduleBatch b = new WorkOrdersWeekScheduleBatch(true, null);
                Database.executeBatch(b, 1);
                senderrorEmail('Batch ran without issues: ', false);
            }
        }
    }

    global static void senderrorEmail(String messageStr, Boolean isError){
        Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
        message.subject = 'WorkOrdersWeekScheduler class ' + (isError ? 'Error' : 'Info');
        message.setUseSignature(false);
        message.setBccSender(false);
        message.setSaveAsActivity(false);
        message.setPlainTextBody(messageStr);

        String[] toAddresses = Label.WorkOrdersWeekScheduler_EmailError.split(';');

        if(toAddresses.size() == 0){
            toAddresses = new String[] {UserInfo.getUserId()};
        }

        message.toAddresses = toAddresses;
        Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> {message};
        Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        if (results[0].success) {
            System.debug('The email was sent successfully.');
        }
        else {
            System.debug('The email failed to send: ' + results[0].errors[0].message);
        }
    }
}