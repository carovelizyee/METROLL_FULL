/**
 * Created by cveli on 7/18/2025.
 */
    //changed from VSCODE3
    global class productionScheduleBatch implements Database.Batchable<SObject> {


        global Database.QueryLocator start(Database.BatchableContext BC){
            System.debug('WorkOrdersWeekScheduleBatch.start() called');


            List<WorkOrder__c> workOrders = [SELECT Id, Name
                                                FROM WorkOrder__c
                                                WHERE To_Be_Scheduled__c = TRUE
                                                AND (Work_Order_Due_Date__c <= :Date.today() OR (Status__c IN('New', 'In Progress')) OR Urgent__c = TRUE)
                                                AND Status__c != 'Completed'
                                                AND (Id NOT IN( SELECT WorkOrder__c FROM Scheduling__c ))
                                                ORDER BY  Status__c DESC, Urgent__c DESC, Work_Order_Due_Date__c ASC  LIMIT 1];
            System.debug(workOrders.size());
            //System.debug(workOrders[0]);

            return Database.getQueryLocator( [SELECT Id, Name
                                                FROM WorkOrder__c
                                                WHERE To_Be_Scheduled__c = TRUE
                                                AND (Work_Order_Due_Date__c <= :Date.today() OR (Status__c IN ('New', 'In Progress')) OR Urgent__c = TRUE)
                                                AND Status__c != 'Completed'
                                                AND (Id NOT IN( SELECT WorkOrder__c FROM Scheduling__c ))
                                                ORDER BY  Status__c DESC, Urgent__c DESC, Work_Order_Due_Date__c ASC  LIMIT 1] );

        }

        global void execute(Database.BatchableContext info, List<WorkOrder__c> workOrders){
            System.debug('productionScheduleBatch. execute() called with ' + workOrders.size() + ' work orders');
            if(workOrders != null && workOrders.size() > 0) {
                System.debug('Processing work order: ' + workOrders[0].Id + ' - ' + workOrders[0] );
                System.enqueueJob(new productionScheduleWith2PartWO(workOrders[0].Id));
            }
        }

        public void finish(Database.BatchableContext bc) {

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