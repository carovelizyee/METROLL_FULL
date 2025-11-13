global class EmailService implements Messaging.InboundEmailHandler {
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
        try 
        {
            String messId = null;
            if(email.headers != null)
            for (Messaging.InboundEmail.Header header : email.headers) {
                if(header.name == 'References' && header.value != null){
                    messId = header.value;
                }
                    System.debug('Email Headers name : ' + header.name);
                    System.debug('Email Headers value : ' + header.value);
            }
            Id relateEmailTo = null;
            
            List<EmailMessage> outgoingRelatedEmail = null;
            if(messId != null){
                System.debug(messId);
                String messString = messId.split(' ')[0];
                String query = 'SELECT id, headers, ToAddress, messageIdentifier, relatedtoId FROM EmailMessage WHERE messageIdentifier =\''+messString+'\' ORDER BY Createddate ASC LIMIT 1';
                outgoingRelatedEmail =Database.query(query);
            	//outgoingRelatedEmail = [SELECT id, headers, messageIdentifier, relatedtoId FROM EmailMessage WHERE messageIdentifier =  : messId  LIMIT 1];
                if(outgoingRelatedEmail != null && outgoingRelatedEmail.size()>0)
                	relateEmailTo = outgoingRelatedEmail[0].relatedtoId;
            } 
			List<Contact> contList= [SELECT Id, Name, Email FROM Contact WHERE Email = :email.fromAddress LIMIT 1];
            if(outgoingRelatedEmail != null && outgoingRelatedEmail.size()>0 && outgoingRelatedEmail[0].ToAddress != null)  contList= [SELECT Id, Name, Email FROM Contact WHERE Email = :outgoingRelatedEmail[0].ToAddress LIMIT 1];
            
  
            EmailMessage email2 = new EmailMessage();
		    email2.ToAddress = 'logistics@fontana.metroll.com';
            
            if(email.ccAddresses != null){
                email.ccAddresses.remove(null);
                email2.CcAddress = string.join(email.ccAddresses,','); 
            }
            if(outgoingRelatedEmail != null && outgoingRelatedEmail.size()>0)  email2.FromAddress = outgoingRelatedEmail[0].ToAddress;
            if(contList != null && contList.size()>0) email2.FromName = contList[0].name;
            email2.Subject = email.subject;
            email2.Status = '1';
            email2.Headers = JSON.serialize( email.headers );
            email2.TextBody = email.plainTextBody;
            email2.Incoming = true;
            email2.MessageDate = datetime.now();
            if(relateEmailTo != null) email2.relatedtoId = (relateEmailTo); 
            if(outgoingRelatedEmail != null && outgoingRelatedEmail.size()>0) email2.ReplyToEmailMessageId = outgoingRelatedEmail[0].id;
            insert email2;
            if(contList.size()>0){
                EmailMessageRelation fromEmail = new EmailMessageRelation(EmailMessageId = email2.id, RelationAddress = contList[0].Email, RelationId = contList[0].Id, RelationType = 'FromAddress');
                insert fromEmail;
            }
            if(email.textAttachments != null )
            for (Messaging.Inboundemail.TextAttachment tAttachment : email.textAttachments) {
                Attachment attachment = new Attachment(Name = tAttachment.fileName, Body = Blob.valueOf(tAttachment.body), ParentId = email2.Id); 
                insert attachment;
            }
            if(email.binaryAttachments != null)
            for (Messaging.Inboundemail.BinaryAttachment bAttachment : email.binaryAttachments) {
                Attachment attachment = new Attachment(Name = bAttachment.fileName, Body = bAttachment.body, ParentId = email2.Id);
                insert attachment;
            }
        }
        catch (Exception e) 
        {
            System.debug('Exception : ' + e);
        }
        result.success = true;
        return result;
    }
}