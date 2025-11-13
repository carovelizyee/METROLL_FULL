public class SendEmail {
    public string toMail { get; set;}
    public string ccMail { get; set;}
    public string repMail { get; set;}
    public string subject {get;set;}
    public Id attachmentId {get;set;}
    public Id recordId {get;set;}
    public string body {get;set;}
    public List<Attachment> atts {get;set;}
    public string fileName {get;set;}
    public Blob fileBody {get;set;}
    public List<EmailTemplate> emailTemplates {get;set;}
    public Id selectedEmailTemplateId {get;set;}
    public string selectedEmailTemplateOption {get;set;}

    public SendEmail() {
        toMail =  apexpages.currentpage().getParameters().get('toMail');
        ccMail =  apexpages.currentpage().getParameters().get('ccMail');
        repMail = apexpages.currentpage().getParameters().get('repMail');
        attachmentId = apexpages.currentpage().getParameters().get('attachmentId');
        recordId = apexpages.currentpage().getParameters().get('recordId');
        
        selectedEmailTemplateOption = '--None--';
        
        String objLabel = getObjectName(recordId);
        emailTemplates = getEmailTemplates(objLabel);
                           
        if(attachmentId != null) {
            atts = getAttachment();
        }
    }
    
    public List<EmailTemplate> getEmailTemplates(String objLabel) {
        return [SELECT Id, Name, Subject, body, DeveloperName, IsActive, RelatedEntityType 
                FROM EmailTemplate WHERE IsActive = true AND Folder.Name = :objLabel];
    }
    
    public String getObjectName(Id recordId) {
        SObjectType objType = recordId.getsobjecttype();
        Schema.DescribeSObjectResult describe = objType.getDescribe();
        return describe.getLabel();
    }
    
    public List<SelectOption> getItems() {
        List<SelectOption> op = new List<SelectOption>();
        op.add(new SelectOption('--None--', '--None--'));
        for(EmailTemplate p : emailTemplates) {
            op.add(new SelectOption(p.Id, p.Name));
        }

        return op;
    }
    
    public List<Attachment> getAttachment() {
        return [SELECT Id, Name, Body, ContentType FROM Attachment WHERE Id = :attachmentId];
    }
    
    public PageReference cancel() {
        return new PageReference('/'+ recordId);
    }
    
    public void Attach() {
        atts.add(new Attachment(body=fileBody, name=fileName));
    }
    
    public void onTemplateChange() {
        system.debug('selectedEmailTemplateId: ' + selectedEmailTemplateOption);
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        setEmailMessage(email);
        setEmailAttachments(email);
        // body = email.getHTMLBody();
        // subject = email.getSubject();
    }
    
    public void setEmailMessage(Messaging.SingleEmailMessage email) {
        string[] to = toMail.split(';');
        string[] cc = ccMail.split(';');
        
        if(toMail!=null && toMail != '')
            email.setToAddresses(to);
        if(ccMail!=null && ccMail != '')
            email.setCcAddresses(cc);
        if(repmail!=null && repmail!= '')
            email.setInReplyTo(repMail);
            
        if(selectedEmailTemplateOption != '--None--') {
            selectedEmailTemplateId = selectedEmailTemplateOption;
            // The email template ID used for the email
            email.setTemplateId(selectedEmailTemplateId);
            
            Map<Id, Contact> contacts = new Map<Id, Contact>([SELECT Id, Name, email FROM Contact WHERE email IN :to]);

            if(contacts.size() > 0) {
                List<Id> contactIds = new List<Id>(contacts.keySet());
            	email.setTargetObjectId(contactIds.get(0));
            }

            // Who you are sending the email to
            // which CONTACT to use??
            // email.setTargetObjectId('0031F000006UFnr');
            
            if(recordId != null) {
                email.setWhatId(recordId);
            }
            
            email.setBccSender(false);
            email.setUseSignature(false);
            
            getEmailContent(email);
            
        }
        else {
            email.setSubject(subject);
            email.setHTMLBody(body);
            
            system.debug('body: ' + email.getHTMLBody());
            system.debug('subject: ' + email.getSubject());
        }
        
        
    }
    
    
    public void getEmailContent(Messaging.SingleEmailMessage email) {
        Messaging.SingleEmailMessage[] previewEmails = new Messaging.SingleEmailMessage[]{};
        Messaging.SingleEmailMessage secondPreviewEmail = new Messaging.SingleEmailMessage();
        previewEmails.add(secondPreviewEmail);
        previewEmails.add(email);

        try {
            List<Messaging.SendEmailResult> previewResult = Messaging.sendEmail(previewEmails);
        }
        catch(Exception e) {
            body = email.getHTMLBody();
            if(body == null) {
                body = email.getPlainTextBody();
            }
            subject = email.getSubject();
            system.debug('body (template): ' + body);
            system.debug('subject (template): ' + subject);
        }
    }
    
    public void setEmailAttachments(Messaging.SingleEmailMessage email) {
        List<Messaging.Emailfileattachment> fileAttachments = new List<Messaging.Emailfileattachment>();
        Messaging.Emailfileattachment efa = new Messaging.Emailfileattachment();
        
        for(Attachment att : atts) {
            efa.setFileName(att.Name);
            efa.setBody(att.Body);
            efa.setContentType(att.ContentType);
            fileAttachments.add(efa);
        }
        
        email.setFileAttachments(fileAttachments);
    }
    
    public PageReference sendMail(){
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        setEmailMessage(email);
        setEmailAttachments(email);
        
        Messaging.SingleEmailMessage[] messages =   new List<Messaging.SingleEmailMessage> {email};
        Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        
        if (results[0].success) {
            new apexpages.message(apexpages.severity.error,'The email was sent successfully.');
        } else {
            new apexpages.message(apexpages.severity.error,'The email failed to send: ' + results[0].errors[0].message);
        }

        return new PageReference('/'+ recordId);
    }
}