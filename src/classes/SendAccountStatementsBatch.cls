global class SendAccountStatementsBatch implements Schedulable, Database.Batchable<sObject> {

    global void execute(SchedulableContext SC) {
        Database.executeBatch(new SendAccountStatementsBatch(), 1);
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator('SELECT Id, Default_Bill_to_Contact__c, ' +
                                            '(SELECT Id FROM Invoices__r WHERE (Invoice_Status__c = \'Sent\' OR Invoice_Status__c = \'Created\') AND Invoice_Balance_Remaining__c > 0.02) ' +
                                        'FROM Account WHERE RecordType.DeveloperName = \'Customer\' AND Default_Bill_to_Contact__c != null');
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope) {

        Account acc = (Account)scope[0];
		List<OrgWideEmailAddress> fromEmails = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :Label.AccountingEmail];
        
        if (acc.Invoices__r.size() > 0) {        
            
            Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
            message.setTargetObjectId(acc.Default_Bill_to_Contact__c); 
            message.setUseSignature(false); 
            message.setCcAddresses(new List<String> {LABEL.AutoInvoice_Accounting_Email});
            message.setSaveAsActivity(false);
            EmailTemplate emailTemplate = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'Account_Statement'];
            message.setTemplateID(emailTemplate.Id); 
            message.setWhatId(acc.Id);
			if (fromEmails.size() > 0)
				message.setOrgWideEmailAddressId(fromEmails[0].Id);            
            
            Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> { message };
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);

        }

    }
    
    global void finish(Database.BatchableContext BC) {
    }
}