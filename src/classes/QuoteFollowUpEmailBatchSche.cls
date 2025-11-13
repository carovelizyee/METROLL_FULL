global class QuoteFollowUpEmailBatchSche implements Database.Batchable<sObject>, Schedulable{
    public static String sched = '0 30 10 * * ?';  // Every Day at 10:30AM
    global static String scheduleMe() {
        QuoteFollowUpEmailBatchSche SC = new QuoteFollowUpEmailBatchSche(); 
        return System.schedule('Send Quote Follow Up Emails', sched, SC);
    }
    global void execute (SchedulableContext SC){
        QuoteFollowUpEmailBatchSche b1 = new QuoteFollowUpEmailBatchSche();
        ID batchprocessid = Database.executeBatch(b1,1);  
    }
    global Database.QueryLocator start(Database.BatchableContext BC)
    {
        String query = 'SELECT Id, Name, QuoteNumber, ContactId,Contact.FirstName, Contact.Portal_User__c, Last_Follow_Up_Email_Sent__c, Follow_Up_Email_Stage__c, Account.Bypass_Quote_Email_Follow_Ups__c, Bypass_Quote_Email_Follow_Ups__c,(SELECT id,ContentVersionDocumentId FROM quotedocuments ORDER BY createddate desc LIMIT 1) '+
            'FROM Quote WHERE Account.Bypass_Quote_Email_Follow_Ups__c = false AND Bypass_Quote_Email_Follow_Ups__c = false '+
            'AND Last_Follow_Up_Email_Sent__c < TODAY AND Status = \'Presented\' ';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext info, List<Quote> scope){
        List<Messaging.SingleEmailMessage> listmail = new List<Messaging.SingleEmailMessage>();
        // Only send on weekdays
        if(System.now().format('E') != 'Sun' && System.now().format('E') != 'Sat'){
            EmailTemplate et = [SELECT Id, Subject, HtmlValue, Body 
                                FROM EmailTemplate WHERE developerName  = 'Quote_Follow_Up_Custom'];
            List<OrgWideEmailAddress> fromEmails = [SELECT Id 
                                                    FROM OrgWideEmailAddress WHERE Address = 'sales@fontana.metroll.com'];
            List<string> ccEmails = new List<String>();
            ccEmails.add('sales@fontana.metroll.com');
            List<Quote> toUpdates = new List<Quote>();
            for (Quote quo : scope){
                Quote toUpdate = new Quote();
                toUpdate.Id = quo.id;
                if(quo.Contact.Portal_User__c == false){
                    et = [SELECT Id, Subject, HtmlValue, Body 
                                FROM EmailTemplate WHERE developerName  = 'Quote_Follow_Up_Non_Portal'];
                }
                if(quo.ContactId!=null){
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    mail.setTargetObjectId(quo.ContactId);
                    mail.setWhatId(quo.Id);
                    mail.setSaveAsActivity(true);
                    mail.setTemplateId(et.id);
                    //mail.setCCAddresses(ccEmails); 
                    
                    if (fromEmails.size() > 0)
                        mail.setOrgWideEmailAddressId(fromEmails[0].Id);
                    toUpdate.Last_Follow_Up_Email_Sent__c = System.today();
                    if(quo.quotedocuments != null && quo.quotedocuments.size()>0){
                        mail.setEntityAttachments(new Id[]{quo.quotedocuments[0].ContentVersionDocumentId});
                        if(quo.Last_Follow_Up_Email_Sent__c != null && quo.Follow_Up_Email_Stage__c == '1 Day' && quo.Last_Follow_Up_Email_Sent__c.addDays(3) <= System.today()){
                            listmail.add(mail);
                            toUpdate.Follow_Up_Email_Stage__c = '3 Days';
                            toUpdates.add(toUpdate);
                        } else if(quo.Last_Follow_Up_Email_Sent__c != null && quo.Follow_Up_Email_Stage__c == '3 Days' && quo.Last_Follow_Up_Email_Sent__c.addDays(7) <= System.today()){
                            listmail.add(mail);
                            toUpdate.Follow_Up_Email_Stage__c = '7 Days';
                            toUpdates.add(toUpdate);
                        } else if(quo.Last_Follow_Up_Email_Sent__c != null && quo.Follow_Up_Email_Stage__c == '7 Days' && quo.Last_Follow_Up_Email_Sent__c.addDays(14) <= System.today()){
                            listmail.add(mail);
                            toUpdate.Follow_Up_Email_Stage__c = '14 Days';
                            toUpdates.add(toUpdate);
                        } else if(quo.Last_Follow_Up_Email_Sent__c != null && quo.Follow_Up_Email_Stage__c == '14 Days' && quo.Last_Follow_Up_Email_Sent__c.addDays(21) <= System.today()){
                            listmail.add(mail);
                            toUpdate.Follow_Up_Email_Stage__c = '21 Days';
                            toUpdates.add(toUpdate);
                        }
                    }
                }
            }
            if(listmail.size()>0)
                Messaging.sendEmail(listmail);
            if(toUpdates.size()>0)
                update toUpdates;
        }
    }  
    global void finish(Database.BatchableContext BC){
    }
}