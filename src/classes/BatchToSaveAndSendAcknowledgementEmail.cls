global class BatchToSaveAndSendAcknowledgementEmail implements Database.Batchable<sObject>, Schedulable {
    
    global static void schedule() {
        System.schedule('Hourly sending order Acknowledgement emails 00', '0 0 * * * ?', new BatchToSaveAndSendAcknowledgementEmail());
        System.schedule('Hourly sending order Acknowledgement emails 15', '0 15 * * * ?', new BatchToSaveAndSendAcknowledgementEmail());
        System.schedule('Hourly sending order Acknowledgement emails 30', '0 30 * * * ?', new BatchToSaveAndSendAcknowledgementEmail());
        System.schedule('Hourly sending order Acknowledgement emails 45', '0 45 * * * ?', new BatchToSaveAndSendAcknowledgementEmail());
    }
    
    global void execute(SchedulableContext SC) {
        Database.executeBatch(new BatchToSaveAndSendAcknowledgementEmail(),1);
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String goLiveDateTime='2022-07-12T00:00:00Z';
        
        //DateTime goLiveDate = DateTime.newInstance(2022, 07, 12);
        //string goLiveDateStr = string.valueOfGmt(goLiveDate);
        //System.debug('goLiveDateStr'+goLiveDateStr);
        //DateTime goLiveDate = DateTime.format('12/07/2022');
        String query = 'SELECT Id, Status, OrderNumber, CreatedDate, Acknowledge_Email_Sent__c, Order_Contact_Email__c '
            + 'FROM Order '
            + 'WHERE CreatedDate >=' + goLiveDateTime
            + ' AND (Status = \'Credit Hold\''
            + ' OR Number_of_WorkOrder_on_Hold__c > 0)'
            + ' AND Acknowledge_Email_Sent__c = null'
            + ' AND Confirmation_Email_Sent__c = null'
            + ' AND Work_Orders_Being_Generated__c = false'
            + ' AND (Release_Order_into_Production__c = true'
            + ' OR (Portal_Accepted__c = true AND Portal_Order__c = true))';        
        
        System.debug('query'+query);
        if(test.isRunningTest())
        	query = 'SELECT Id, Status, OrderNumber, CreatedDate, Acknowledge_Email_Sent__c, Order_Contact_Email__c FROM Order';
        return Database.getQueryLocator(query);
        
    }
    global void execute(Database.BatchableContext BC, List<Order> orderList) {
        System.debug('orderList::' + orderList);
        Set<Id> orderIds = new Set<Id>();
        for(Order orderRecord : orderList){
            orderIds.add(orderRecord.Id);
        }
        
        List<Order> toUpdate = new List<Order>();
        EmailTemplate emailTemplate = null; EmailTemplate et = null;  OrgWideEmailAddress owa = null;
        List<Messaging.SingleEmailMessage> messages = new List<Messaging.SingleEmailMessage>();
        Map<Id,Order> OrderMap = new Map<Id,Order>([SELECT id,Order_Contact__c,Order_Contact_Email__c,Account.Owner.email, OrderNumber,Acknowledge_Email_Sent__c, Number_of_WorkOrder_on_Hold__c FROM Order WHERE id IN: orderIds ]);
        
        for(ID ordId : orderIds){ 
            Order newOrder = OrderMap.get(ordId); 
            if(newOrder.Number_of_WorkOrder_on_Hold__c == 0 && newOrder.Acknowledge_Email_Sent__c == null){
                if (et == null)   
                    et = [SELECT Id FROM EmailTemplate WHERE Name = 'Order Acknowledge Email'];
                String orderOrgEmail=Label.OrderReady_Email;
                if (owa == null) 
                    owa = [SELECT Id, Address, DisplayName from OrgWideEmailAddress WHERE Address = :orderOrgEmail limit 1];
                
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new List<String> { newOrder.Order_Contact_Email__c });
                email.setCCAddresses(new List<String> { newOrder.Account.Owner.email });  
                email.setOrgWideEmailAddressId(owa.id);
                email.setReplyTo('info@fontana.metroll.com'); 
                email.setInReplyTo('info@fontana.metroll.com');
                email.setTemplateId(et.Id);   
                email.setTargetObjectId(newOrder.Order_Contact__c);
                email.setWhatId(newOrder.Id);  
                email.setBccSender(false);
                email.setUseSignature(false);  
                email.setSaveAsActivity(true);

                toUpdate.add(new Order(Id = newOrder.Id, Acknowledge_Email_Sent__c = System.now()));
            }
        }        
        
        if (messages.size() > 0 && !Test.isRunningTest()) { Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
                                                          }
        
        if (toUpdate.size() > 0) { 
            update toUpdate;
        }        
    }
    
    global void finish(Database.BatchableContext BC) { 
    }
}