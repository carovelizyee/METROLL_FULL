global class QuoteFirstFollowUpEmailBatchSche implements Database.Batchable<sObject>, Schedulable{
    public static String sched = '0 0 * * * ?';  // Every Hour
    global static String scheduleMe() {
        QuoteFirstFollowUpEmailBatchSche SC = new QuoteFirstFollowUpEmailBatchSche(); 
        return System.schedule('Send Quote First Follow Up Email', sched, SC);
    }
    global void execute (SchedulableContext SC){
        QuoteFirstFollowUpEmailBatchSche b1 = new QuoteFirstFollowUpEmailBatchSche();
        ID batchprocessid = Database.executeBatch(b1,1);  
    }
    global Database.QueryLocator start(Database.BatchableContext BC){	
        DateTime rightNow = System.now();
        String query = 'SELECT Id, Name,Send_First_Follow_Up_Email__c,QuoteNumber,ContactId,contact.email,Contact.EmailBouncedReason,Contact.Firstname, Contact.Portal_User__c, Contact.Lastname, Account.Bypass_Quote_Email_Follow_Ups__c, Bypass_Quote_Email_Follow_Ups__c,(SELECT id,name,ContentVersionDocumentId FROM quotedocuments ORDER BY createddate desc LIMIT 1) '+
            'FROM Quote WHERE Account.Bypass_Quote_Email_Follow_Ups__c = false AND Bypass_Quote_Email_Follow_Ups__c = false '+
            'AND Send_First_Follow_Up_Email__c != null AND Send_First_Follow_Up_Email__c <= TODAY AND Follow_Up_Email_Stage__c = null AND Status = \'Presented\' ';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext info, List<Quote> scope){
        List<Messaging.SingleEmailMessage> listmail = new List<Messaging.SingleEmailMessage>();
        Integer hourNow = System.now().hour();
        // Only send on weekdays
        if(System.now().format('E') != 'Sun' && System.now().format('E') != 'Sat' && (( hourNow >=9 && hourNow <= 17) ||  Test.isRunningTest())){
            EmailTemplate et = [SELECT Id, Subject,Body, HtmlValue FROM EmailTemplate WHERE developerName  = 'Quote_Follow_Up_Custom'];
            List<OrgWideEmailAddress> fromEmails = [SELECT Id FROM OrgWideEmailAddress WHERE Address = 'sales@fontana.metroll.com'];
            List<string> ccEmails = new List<String>();
            
            ccEmails.add('sales@fontana.metroll.com');
            List<Quote> toUpdates = new List<Quote>();
            for (Quote quo : scope){
                if(quo.ContactId != null && quo.contact.email != null && quo.Contact.EmailBouncedReason == null){
                    if(quo.Contact.Portal_User__c == false){
                        et = [SELECT Id, Subject, HtmlValue, Body 
                              FROM EmailTemplate WHERE developerName  = 'Quote_Follow_Up_Non_Portal'];
                    }
                    Quote toUpdate = new Quote();
                    toUpdate.Id = quo.id;
                    toUpdate.Last_Follow_Up_Email_Sent__c = System.today();
                    toUpdate.Follow_Up_Email_Stage__c = '1 Day';
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    //mail.setSubject(subject);
                    // mail.setHtmlBody(htmlBody); 
                    //mail.setPlainTextBody(plainBody);
                    mail.setTargetObjectId(quo.ContactId);
                    mail.setWhatId(quo.Id);
                    mail.setSaveAsActivity(true);
                    mail.setTemplateId(et.id);
                    //mail.setCCAddresses(ccEmails); 
                    if (fromEmails.size() > 0)
                        mail.setOrgWideEmailAddressId(fromEmails[0].Id);
                    if(quo.quotedocuments != null && quo.quotedocuments.size()>0){
                        mail.setEntityAttachments(new Id[]{quo.quotedocuments[0].ContentVersionDocumentId});
                        if(quo.Send_First_Follow_Up_Email__c <= System.now()){
                            listmail.add(mail);  toUpdates.add(toUpdate);
                        }
                    }
                } else if(quo.ContactId != null){
                    String contactId = '0036f00003x5bTl';
                    
                    Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
                    message.setTargetObjectId(contactId); message.setUseSignature(false);message.setBccSender(false); message.setSaveAsActivity(true);
                    message.setPlainTextBody('A Quote Follow Up email was attempted on this quote '+quo.QuoteNumber +', but the email on the contact is bounced. Please review and update, the next time this runs daily it will capture a follow up email.');
                    message.setSubject('FAILURE: Quote Follow Up email FAILED');
                    message.setWhatId(quo.Id);
                    
                    if (fromEmails.size() > 0) message.setOrgWideEmailAddressId(fromEmails[0].Id);
                    listmail.add(message);
                }
                
            }
            
            
            if(listmail.size()>0) Messaging.sendEmail(listmail);
            if(toUpdates.size()>0) update toUpdates;
        }
    }  
    global void finish(Database.BatchableContext BC){
    }
}