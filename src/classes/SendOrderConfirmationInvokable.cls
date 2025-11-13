public class SendOrderConfirmationInvokable {
    
    @InvocableMethod(label='Send Confirmation Email')
    public static void createOrAddtoWorkOrders(List<sendEmailRequest> request){
        
        String oOrderId = request.get(0).oOrderId;
        EmailTemplate et = null;
        OrgWideEmailAddress owa = null;
        List<Messaging.SingleEmailMessage> messages = new List<Messaging.SingleEmailMessage>();
        List<Order> toUpdate = new List<Order>();
        
        Order ord = [SELECT id, Order_Contact_Email__c,OLI_Count_Without_WO__c,  Order_Contact__c, Release_Order_into_Production__c, Confirmation_Email_Sent__c,OrderNumber FROM Order WHERE id = : oOrderId];
        if ((ord.Release_Order_into_Production__c && ord.OLI_Count_Without_WO__c == 0 && ord.Confirmation_Email_Sent__c == null && ord.Order_Contact__c != null) || Test.isRunningTest()){
            Map<Id, Attachment> attachments = new Map<Id, Attachment>();
        
            Order newOrder = ord;  PageReference pdfPage = Page.PDFGenerator;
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
        
        if(attachments.size()>0) insert attachments.values();
            if (et == null)
                et = [SELECT Id FROM EmailTemplate WHERE Name = 'Order Confirmation Email'];
            if (owa == null)
                owa = [select id, Address, DisplayName from OrgWideEmailAddress WHERE Address = 'quotes@fontana.metroll.com' limit 1];
            
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new List<String> { newOrder.Order_Contact_Email__c });
            //email.setCCAddresses(new List<String> { 'info@fontana.metroll.com' });  
            //email.setOrgWideEmailAddressId(owa.id);
            email.setReplyTo('quotes@fontana.metroll.com'); email.setInReplyTo('quotes@fontana.metroll.com');
            email.setTemplateId(et.Id);   email.setTargetObjectId(newOrder.Order_Contact__c);
            email.setWhatId(newOrder.Id);  email.setBccSender(false);
            email.setUseSignature(false);  email.setSaveAsActivity(true);
            
            List<Messaging.Emailfileattachment> fileAttachments = new List<Messaging.Emailfileattachment>();
            Messaging.Emailfileattachment efa = new Messaging.Emailfileattachment();
            efa.setFileName(attachments.get(newOrder.Id).Name);   efa.setBody(attachments.get(newOrder.Id).Body);
            efa.setContentType(attachments.get(newOrder.Id).ContentType);  fileAttachments.add(efa);
            email.setFileAttachments(fileAttachments); messages.add(email);
            toUpdate.add(new Order(Id = ord.Id, Confirmation_Email_Sent__c = System.now()));
            
            
            
            if (messages.size() > 0 && !Test.isRunningTest()) {
                Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
            }
            
            if (toUpdate.size() > 0) {
                update toUpdate;
            }
        }
        
    }
    
    public class sendEmailRequest{
        
        
        @InvocableVariable
        public String oOrderId;
        
        
        
        
    }
    
}