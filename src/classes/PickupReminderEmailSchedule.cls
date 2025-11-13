/**
 * Created by EdsonG on 9/26/2022.
 */

global class PickupReminderEmailSchedule Implements Schedulable{
    global void execute(SchedulableContext sc){
        EmailReminder();
    }
public List<Order> loadOrders {get;set;}
    public void EmailReminder(){
        if(loadOrders == null){
            loadOrders = [SELECT Id,Order_Schedule__c,Ship_or_Pick_Up_Date__c,ShipToContactId FROM Order WHERE Order_Schedule__c = true AND Ship_or_Pick_Up_Date__c = TOMORROW AND ShipToContactId != null];
        }
        system.debug('loadOrders: '+loadOrders);
        List<Messaging.SingleEmailMessage> messages = new List<Messaging.SingleEmailMessage>();
        List<OrgWideEmailAddress> fromEmails = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :Label.OrderReady_Email];
        EmailTemplate emailTemplate = [SELECT Id FROM EmailTemplate WHERE Name = 'Order Booked Email V1'];

        for (Order newOrder : loadOrders){
            Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
            message.setTargetObjectId(newOrder.ShipToContactId);
            message.setUseSignature(false);
            message.setBccSender(false);
            message.setSaveAsActivity(true);
            message.setTemplateID(emailTemplate.Id);
            message.setWhatId(newOrder.Id);
            if (fromEmails.size() > 0){
                message.setOrgWideEmailAddressId(fromEmails[0].Id);
            }
            messages.add(message);
        }

        if (!messages.isEmpty() && !Test.isRunningTest()) {
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
            system.debug('results: '+results);
        }
    }
}