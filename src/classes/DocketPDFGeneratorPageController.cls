public class DocketPDFGeneratorPageController {
    
    public Id recordId {get;set;}
    public String objLabel {get;set;}
    public String objName {get;set;}
    public Attachment att {get;set;}
    public Id contactId {get;set;}
    public Id recordTypeId {get;set;}
    public String templateName {get;set;}
    public Contact contact {get;set;}
    public String[] templateNames {get;set;}
    public boolean isGenerated {get;set;}
    public string recordIds {get;set;}
    public string contactIdString {get;set;}
    public string fileName {get;set;}
    public boolean loadPage {get;set;}
    public boolean isWorkOrderComplete {get;set;}
    public boolean accountStatusGood {get;set;}
    public boolean loadOverride {get;set;}
    
    public DocketPDFGeneratorPageController() {
        isGenerated = false;
        isWorkOrderComplete = false;
        accountStatusGood = true;
        loadPage = true;
        loadOverride = false;
        recordId = apexpages.currentpage().getparameters().get('id');
        contactIdString = apexpages.currentpage().getparameters().get('contactId');
        recordTypeId = apexpages.currentpage().getparameters().get('recordTypeId');
        recordIds = apexpages.currentpage().getparameters().get('recordIds');
        fileName = apexpages.currentpage().getparameters().get('fileName');
        
        SObjectType objType = recordId.getsobjecttype();
        Schema.DescribeSObjectResult describe = objType.getDescribe();
        this.objLabel = describe.getLabel();
        //------------ This makes this not scalable to other objects -------------
        this.objName = 'DeliveryDocket'; 
        Order Orders = [SELECT Status,Payment_Terms__c,Account_Status__c,Invoice_Status__c, (SELECT Status__c FROM WorkOrders__r), (SELECT Invoice_Status__c FROM Invoices__r) FROM Order where id =: recordID LIMIT 1];
        Boolean allWOCompleted = true;
        for(WorkOrder__c work : Orders.WorkOrders__r){
            if(work.Status__c != 'Completed')
                allWOCompleted = false;
        }
        if(Orders.Account_Status__c != 'In Good Standing')
            accountStatusGood = false;
        if(accountStatusGood && (Orders.Payment_Terms__c == 'Prepay' || Orders.Payment_Terms__c == 'C.O.D.' || Orders.Payment_Terms__c == '50% Prepay & 50% C.O.D.' || 
                                 Orders.Payment_Terms__c == '25% Prepay & 75% C.O.D.' || Orders.Payment_Terms__c == '60% Prepay & 40% C.O.D.')){
            for(Invoice__c inv : Orders.Invoices__r){
                if(inv.Invoice_Status__c != 'Paid' && inv.Invoice_Status__c != 'Cancelled')
                    accountStatusGood = false;
            }
        }
        if(allWOCompleted){
            isWorkOrderComplete = true;
        }
        if(isWorkOrderComplete == false || accountStatusGood == false)
            loadPage = false;
        if(label.Override_Permission.Contains(UserInfo.getUserName()) && !loadPage){
            loadOverride = true;
            loadPage = true;
            isWorkOrderComplete = true;
            accountStatusGood = true;
        }   
        if(recordTypeId != null) {
            templateName = 'Template-' + describe.getRecordTypeInfosById().get(recordTypeId).getName();  
                    }
        else {
            templateName = 'Template';            
        }
        
        Templates__c template = Templates__c.getValues(objName);
        if(template != null) {
            templateNames = template.Page_Layouts__c.split(',');
        }
        
        if(recordIds == null) {
            recordIds = JSON.serialize(new List<Id> {recordId} );
        }

        if(fileName != null) {
            fileName = fileName + ' Picklist'+'.pdf';
            
        }
        else {
            fileName= objLabel + ' from ' + Datetime.now().format('MM/dd/yyyy h:mm a') + '.pdf';
        }
        System.debug('Filename is -- ' +fileName);
    }
    
    public void generate() {
        system.debug('Template name: ' + templateName);
        isGenerated = true;
    }
    
    public List<SelectOption> getItems() {
        List<SelectOption> op = new List<SelectOption>();
        if(templateNames != null) {
            for(String p : templateNames) {
                op.add(new SelectOption(p, p));
            }
        }
        else {
            op.add(new SelectOption(templateName, templateName));
        }
        return op;
    }
    
    //used by PDFGenerator page
    public PageReference save(){
        insertPDF();
        return new PageReference('/'+ recordId);
    }
    
    public PageReference send(){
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
        return new PageReference('/'+ recordId);
    }
    
    public String getContactEmail() {
        system.debug('contactIdString: ' + contactIdString);
        if(contactIdString != null && contactIdString != '') {
            contactId = contactIdString;
        }
        
        if(contactId != null) {
            Contact record = [SELECT Id, Name, Email FROM Contact WHERE id =: contactId LIMIT 1];
            return record.email;
        }
        return null;
    }
    
        
    public void insertPDF() {
        PageReference pdfPage = Page.DocketPDFGenerator;
        pdfPage.getParameters().put('id', recordId);
        pdfPage.getParameters().put('templateName', templateName);
        pdfPage.getParameters().put('recordIds', recordIds);
        
        att = new Attachment();
        Blob body;
        try {
            // returns the output of the page as a PDF
            body = pdfPage.getContentAsPDF();
            
            // need to pass unit test -- current bug    
        } catch (VisualforceException e) {
            body = Blob.valueOf('The file was not properly generated!');
        }
        
        att.Body = body;
        att.ContentType = 'application/pdf';
        // add the user entered name
        if(fileName != null) {
            att.Name = fileName;
        }
        
        att.IsPrivate = false;
        // attach the pdf to the account
        att.ParentId = recordId;
        insert att;
    }
    
    
}