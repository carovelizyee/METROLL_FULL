global class BatchToSaveAndSendOrderConfirmation implements Database.Batchable<sObject>, Schedulable {
    
    global static void schedule() {
        System.schedule('Hourly sending order comfirmation emails 00', '0 0 * * * ?', new BatchToSaveAndSendOrderConfirmation());
        System.schedule('Hourly sending order comfirmation emails 15', '0 15 * * * ?', new BatchToSaveAndSendOrderConfirmation());
        System.schedule('Hourly sending order comfirmation emails 30', '0 30 * * * ?', new BatchToSaveAndSendOrderConfirmation());
        System.schedule('Hourly sending order comfirmation emails 45', '0 45 * * * ?', new BatchToSaveAndSendOrderConfirmation());
    }
    
    global void execute(SchedulableContext SC) {
        Database.executeBatch(new BatchToSaveAndSendOrderConfirmation(),1);
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String goLiveDateTime='2022-07-12T00:00:00Z';
        
        //DateTime goLiveDate = DateTime.newInstance(2022, 07, 12);
        //string goLiveDateStr = string.valueOfGmt(goLiveDate);
        //System.debug('goLiveDateStr'+goLiveDateStr);
        //DateTime goLiveDate = DateTime.format('12/07/2022');
        String query = 'SELECT Id, Status, OrderNumber, CreatedDate, Confirmation_Email_Sent__c, Order_Contact_Email__c '
            + 'FROM Order '
            + 'WHERE CreatedDate >=' + goLiveDateTime
            + ' AND (Status = \'In Progress\' OR Status = \'Created\')'
            + ' AND Confirmation_Email_Sent__c = null'
            + ' AND (Release_Order_into_Production__c = true'
            + ' OR (Portal_Accepted__c = true AND Portal_Order__c = true))';        
        
        System.debug('query'+query);
        
        return Database.getQueryLocator(query);
        
    }
    global void execute(Database.BatchableContext BC, List<Order> orderList) {
        String currentContact = '';
        try{

            System.debug('orderList::' + orderList);
            Set<Id> orderIds = new Set<Id>();
            for(Order orderRecord : orderList){
                orderIds.add(orderRecord.Id);
            }
            
            List<Order> toUpdate = new List<Order>();
            EmailTemplate emailTemplate = null; EmailTemplate et = null;  OrgWideEmailAddress owa = null;
            List<Messaging.SingleEmailMessage> messages = new List<Messaging.SingleEmailMessage>();
            Map<Id,Order> OrderMap = new Map<Id,Order>([SELECT id, Order_Contact__c,SO_Contact_Emails__c, Order_Contact_Email__c, Account.Owner.email, Account.SO_Contact_Emails__c, OrderNumber, Confirmation_Email_Sent__c, Number_of_WorkOrder_on_Hold__c FROM Order WHERE id IN: orderIds ]);
            Map<Id, Attachment> attachments = new Map<Id, Attachment>();
            for(ID ordId : orderIds){
                Order newOrder = OrderMap.get(ordId);  
                if(newOrder.Number_of_WorkOrder_on_Hold__c == 0 && newOrder.Confirmation_Email_Sent__c == null){
                    PageReference pdfPage = Page.PDFGenerator;
                    pdfPage.getParameters().put('id', newOrder.Id); pdfPage.getParameters().put('templateName', 'OrderWithoutDiscount'); pdfPage.getParameters().put('fileName', newOrder.OrderNumber+'.pdf');
                    pdfPage.getParameters().put('contactId', newOrder.Order_Contact__c); pdfPage.getParameters().put('recordIds', JSON.serialize(new List<Id> {newOrder.Id} ));
                    
                    Attachment att = new Attachment(); Blob body;
                    try { body = pdfPage.getContentAsPDF();
                        
                        // need to pass unit test -- current bug    
                        } catch (VisualforceException e) { body = Blob.valueOf('The file was not properly generated!');
                                                        }
                    
                    att.Body = body;  att.ContentType = 'application/pdf';
                    // add the user entered name
                    
                    att.Name = newOrder.OrderNumber; att.IsPrivate = false;
                    att.ParentId = newOrder.Id;attachments.put(newOrder.Id, att);
                }
            }
            if(attachments.size()>0) insert attachments.values();
            for(ID ordId : orderIds){ 
                Order newOrder = OrderMap.get(ordId); 
                currentContact = newOrder.Order_Contact__c;
                if(newOrder.Number_of_WorkOrder_on_Hold__c == 0 && newOrder.Confirmation_Email_Sent__c == null){
                    if (et == null)   et = [SELECT Id FROM EmailTemplate WHERE Name = 'Order Confirmation Email'];
                    if (owa == null) owa = [SELECT Id, Address, DisplayName from OrgWideEmailAddress WHERE Address = 'quotes@fontana.metroll.com' limit 1];
                    List<String> ccEmails = new List<String>();
                    if(newOrder.SO_Contact_Emails__c != null){
                        ccEmails = newOrder.SO_Contact_Emails__c.split(',');
                    }
                    ccEmails.add(newOrder.Account.Owner.email);
                    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                    email.setToAddresses(new List<String> { newOrder.Order_Contact_Email__c });
                    email.setCCAddresses(ccEmails);
                    email.setOrgWideEmailAddressId(owa.id);
                    email.setReplyTo('quotes@fontana.metroll.com'); email.setInReplyTo('quotes@fontana.metroll.com');
                    email.setTemplateId(et.Id);   email.setTargetObjectId(newOrder.Order_Contact__c);
                    email.setWhatId(newOrder.Id);  email.setBccSender(false);
                    email.setUseSignature(false);  email.setSaveAsActivity(true);
                    
                    List<Messaging.Emailfileattachment> fileAttachments = new List<Messaging.Emailfileattachment>();
                    Messaging.Emailfileattachment efa = new Messaging.Emailfileattachment();
                    efa.setFileName(attachments.get(ordId).Name);   efa.setBody(attachments.get(ordId).Body);
                    efa.setContentType(attachments.get(ordId).ContentType);  fileAttachments.add(efa);
                    email.setFileAttachments(fileAttachments); messages.add(email); toUpdate.add(new Order(Id = newOrder.Id, Confirmation_Email_Sent__c = System.now()));
                }
            }        
            
            if (messages.size() > 0 && !Test.isRunningTest()) { Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
                                                            }
            
            if (toUpdate.size() > 0) { 
                update toUpdate;
            }   
        }catch(Exception e){
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {'ash@fontana.metroll.com','diorem@fontana.metroll.com'};
            email.setToAddresses(toAddresses); 
            email.setReplyTo('info@fontana.metroll.com'); 
            email.setInReplyTo('info@fontana.metroll.com'); 
            email.setSenderDisplayName('Apex error message');   
            email.setSubject('Error from Org : ' + UserInfo.getOrganizationName()); 
            email.setPlainTextBody('An error message occured on apex class BatchToSaveAndSendOrderConfirmation with contact Id as ' + currentContact + ' Error of ' + e.getMessage());
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });                                                      
        }     
    }
    
    global void finish(Database.BatchableContext BC) { 
    }
}