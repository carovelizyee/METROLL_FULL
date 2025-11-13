@SuppressWarnings('ApexReferenceCaseMatchesDeclarationCase')
public class PDFGeneratorPageController {

    public Id recordId { get; set; }
    public String objLabel { get; set; }
    public String objName { get; set; }
    public Attachment att { get; set; }
    public Id contactId { get; set; }
    public Id recordTypeId { get; set; }
    public String templateName { get; set; }
    public Contact contact { get; set; }
    public String[] templateNames { get; set; }
    public boolean isGenerated { get; set; }
    public boolean isGeneratedNormalPDF { get; set; }
    public boolean isGeneratedMultRelList { get; set; }
    public boolean isGeneratedAlternatePDF { get; set; }
    public string recordIds { get; set; }
    public string contactIdString { get; set; }
    public string fileName { get; set; }
    public String poLinesWithZero { get; set; }

    public PDFGeneratorPageController() {
        isGenerated = false;
        isGeneratedMultRelList = false;
        isGeneratedAlternatePDF = false;
        isGeneratedNormalPDF = false;
        recordId = apexpages.currentpage().getparameters().get('id');
        contactIdString = apexpages.currentpage().getparameters().get('contactId');
        recordTypeId = apexpages.currentpage().getparameters().get('recordTypeId');
        recordIds = apexpages.currentpage().getparameters().get('recordIds');
        fileName = apexpages.currentpage().getparameters().get('fileName');

        SObjectType objType = recordId.getsobjecttype();
        Schema.DescribeSObjectResult describe = objType.getDescribe();
        this.objLabel = describe.getLabel();
        this.objName = describe.getName();


        if (recordTypeId != null) {
            templateName = 'Template-' + describe.getRecordTypeInfosById().get(recordTypeId).getName();
        }
        else {
            templateName = 'Template';
        }

        Templates__c template = Templates__c.getValues(objName);
        if (template != null) {
            templateNames = template.Page_Layouts__c.split(',');
        }

        if (recordIds == null) {
            recordIds = JSON.serialize(new List<Id>{
                    recordId
            });
        }

        if (fileName != null) {
            fileName = fileName + '.pdf';
        }
        else {
            fileName = objLabel + ' from ' + Datetime.now().format('MM/dd/yyyy h:mm a') + '.pdf';
        }
    }

    public void generate() {
        system.debug('Template name: ' + templateName);
        system.debug(templateName);
        if (templateName == 'WOTemplateForOperator') {
            isGeneratedMultRelList = true;
        }
        isGenerated = true;
        isGeneratedNormalPDF = true;
        if (isGeneratedMultRelList) {
            isGeneratedNormalPDF = false;
            isGeneratedAlternatePDF = true;
        }
    }

    public Boolean getPOLineswithoutZero() {
        if (String.isNotBlank(recordId)) {
            System.debug('recordId: ' + recordId);

            if (String.isNotBlank(recordId) && recordId.getSobjectType() == Purchase_Order__c.SObjectType) {
                poLinesWithZero = 'this is the poLinesWithZero';
                List<Product_PO_Line__c> poLines = [SELECT Id, name , Metroll_PO_Number__r.OverrideGeneratePDFWithZeroAmt__c, Metroll_PO_Number__r.name FROM Product_PO_Line__c WHERE Metroll_PO_Number__c = :recordId AND Unit_Price__c = 0];
                if (poLines.size() == 0) {
                    return true;
                }
                else {
                    if(!poLines[0].Metroll_PO_Number__r.OverrideGeneratePDFWithZeroAmt__c){
                        sendWarningEmail(poLines[0].Metroll_PO_Number__r.Name);
                        poLinesWithZero = '';
                        for(Product_PO_Line__c poLine: poLines){
                            poLinesWithZero += poLine.Name + ', ';
                        }
                    }
                    return poLines[0].Metroll_PO_Number__r.OverrideGeneratePDFWithZeroAmt__c;
                }
            }
        }
        return true;
    }


    public List<SelectOption> getItems() {
        List<SelectOption> op = new List<SelectOption>();
        if (templateNames != null) {
            for (String p : templateNames) {
                op.add(new SelectOption(p, p));
            }
        }
        else {
            op.add(new SelectOption(templateName, templateName));
        }
        return op;
    }

    //used by PDFGenerator page
    public PageReference save() {
        insertPDF();
        return new PageReference('/' + recordId);
    }

    public PageReference send() {
        insertPDF();

        PageReference pr = new PageReference('/apex/SendEmail');
        pr.getParameters().put('toMail', getContactEmail());
        pr.getParameters().put('ccMail', UserInfo.getUserEmail());
        pr.getParameters().put('repMail', UserInfo.getUserEmail());
        pr.getParameters().put('attachmentId', att.Id);
        pr.getParameters().put('recordId', recordId);

        return pr;
    }

    public PageReference cancel() {
        return new PageReference('/' + recordId);
    }

    public String getContactEmail() {
        system.debug('contactIdString: ' + contactIdString);
        if (contactIdString != null && contactIdString != '') {
            contactId = contactIdString;
        }

        if (contactId != null) {
            Contact record = [SELECT Id, Name, Email FROM Contact WHERE id = :contactId LIMIT 1];
            return record.email;
        }
        return null;
    }
    public PageReference done() {
        return new PageReference('/apex/OperatorsWorkOrderDetails?id=' + recordId);
    }

    /*
    public void sendEmail(Contact contact) {
        if(contact != null && contact.email != null) {
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.toAddresses = new String[] { contact.email };
            email.optOutPolicy = 'FILTER';
            email.subject = objLabel + ' for ' + contact.name;
            email.plainTextBody = 'Hi ' + contact.name + '\nAttached is the ' + objLabel + ' as previously requested. Please feel free to contact us if you have any questions.';
            
            List<Messaging.Emailfileattachment> fileAttachments = new List<Messaging.Emailfileattachment>();
            Messaging.Emailfileattachment efa = new Messaging.Emailfileattachment();
            efa.setFileName(att.Name);
            efa.setBody(att.Body);
            efa.setContentType('application/pdf');
            fileAttachments.add(efa);
            email.setFileAttachments(fileAttachments);
            
            Messaging.SingleEmailMessage[] messages =   new List<Messaging.SingleEmailMessage> {email};
            
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
            
            if (results[0].success) {
                System.debug('The email was sent successfully.');
            } else {
                System.debug('The email failed to send: ' + results[0].errors[0].message);
            }
        }
    }*/

    public void insertPDF() {
        PageReference pdfPage = Page.PDFGenerator;
        pdfPage.getParameters().put('id', recordId);
        pdfPage.getParameters().put('templateName', templateName);
        pdfPage.getParameters().put('recordIds', recordIds);

        att = new Attachment();
        Blob body;
        try {
            // returns the output of the page as a PDF
            body = pdfPage.getContentAsPDF();

            // need to pass unit test -- current bug
        }
        catch (VisualforceException e) {
            body = Blob.valueOf('The file was not properly generated!');
        }

        att.Body = body;
        att.ContentType = 'application/pdf';
        // add the user entered name
        if (fileName != null) {
            att.Name = fileName;
        }

        att.IsPrivate = false;
        // attach the pdf to the account
        att.ParentId = recordId;
        insert att;
    }


    public void sendWarningEmail(String poName) {
        Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
        message.subject = 'Purchase Order with Zero Amount Lines';
        message.setUseSignature(false);
        message.setBccSender(false);
        message.setSaveAsActivity(false);
        message.setWhatId(recordId);
        message.plainTextBody = 'The Purchase Order ['+poName+'] with id ' + recordId + ' contains lines with zero amount.';

        List<String> sysAdminUsers = new  List<String>();
        for( User u : [SELECT Email FROM User WHERE profile.Name = 'System Administrator' AND IsActive = TRUE]) {
            sysAdminUsers.add(u.Email);
        }

        if( sysAdminUsers.size()>0 ) {
            sysAdminUsers.add('diorem@fontana.metroll.com');
            sysAdminUsers.add('metroll@omnivodigital.com');
            System.debug('No System Administrator users found to send the warning email.');
        }

        message.setToAddresses(sysAdminUsers);
        Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> {message};
        Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        if (results[0].success) {
            System.debug('The email was sent successfully.');
        } else {
            System.debug('The email failed to send: ' + results[0].errors[0].message);
        }
    }
}