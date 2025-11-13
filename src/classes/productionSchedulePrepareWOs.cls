/**
 * Created by cveli on 7/18/2025.
 */

    global class productionSchedulePrepareWOs implements Schedulable {


        global void execute (SchedulableContext SC){
            System.debug('productionScheduleBatchPrepareWOs.start() called');

            Boolean canContinue = true;
            List<Scheduling__c> toDelete = [SELECT Id, WorkOrder__c FROM Scheduling__c];
            try {
                delete toDelete;
            } catch (Exception e) {
                canContinue = false;
                sendErrorEmail('Error deleting Scheduling__c records: ' + e.getMessage(), true);
                System.debug('Error deleting Scheduling__c records: ' + e.getMessage());
            }

            if(canContinue) {
                try {
                    WorkOrdersWeekSchedule.assignTimeToRepair();
                    WorkOrdersWeekSchedule.prepareWOToBeScheduled();
                    WorkOrdersWeekSchedule.assignLunchBreaks();
                }
                catch (Exception e) {
                    canContinue = false;
                    sendErrorEmail('Error in WorkOrdersWeekScheduler: ' + e.getMessage(), true);
                    System.debug('Error in WorkOrdersWeekScheduler: ' + e.getMessage());
                }
            }

            if(canContinue){
                productionScheduleBatch b = new productionScheduleBatch();
                Database.executeBatch(b, 1);
                sendErrorEmail('Batch ran without issues: ', false);
            }
        }


        global static void sendErrorEmail(String messageStr, Boolean isError){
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