global class DeliveryDocketLoader {
    public Id recordId {get;set;}
    public Order ord {get;set;}
    public Boolean displayNotes {get;set;}
    public Boolean stepTwo {get;set;}
    public Boolean stepThree {get;set;}
    public Boolean stepFour {get;set;}
    public Boolean driverSignature {get;set;}
    public Boolean error {get;set;}
    public Boolean displayButtons {get;set;}
    public Boolean selectedOLI {get;set;}
    public Boolean fileUploaded {get;set;}
    public Boolean isGenerated{get;set;}
    public Boolean signed {get;set;}
    public Id contactId {get;set;}
    public Id packSlipId {get;set;}
    public string contactIdString {get;set;}
    public String message {get;set;}
    public String bypassText {get;set;}
    public String gotItText {get;set;}
    public String selectedOLIId {get;set;}
    public String signatureName {get;set;}
    public Attachment attachmentObj {get;set;}
    public Blob file{get;set;}
    public String AttachmentName {get;set;}
    public DocketPDFGenerator generator {get;set;}
    public Integer OLIsToLoad {get;set;}
    public Integer OLIsLoaded {get;set;}
    public Integer counter {get;set;}
    public List<WorkOrder__c> workOrders {get;set;}
    public List<Order_Line_Item__c> OLIsNotSelected {get;set;}
    public List<Order_Line_Item__c> OLIsSelected {get;set;}
    public List<Order_Line_Item__c> OLIsNotCompleted {get;set;}
    public String OLIsSelectedIds {get;set;}
    public Attachment att {get;set;}
    public DateTime stampOpeningDocket {get;set;}
    global Boolean signatureAccepted {get;set;}
    public Boolean tarpReq {get;set;}
    public DeliveryDocketLoader(){
        recordId = apexpages.currentpage().getparameters().get('id');
        gotItText = '';
        message = '';
        displayNotes = false;
        error = false;
        displayButtons = false;
        stepTwo = true;
        stepThree = false;
        stepFour = false;
        fileUploaded = false;
        isGenerated = false;
        signed = false;
        signatureAccepted = false;
        signatureName = '';
        tarpReq = false;
        OLIsNotCompleted = new List<Order_Line_Item__c>();
        attachmentObj = new Attachment();
        ord = [SELECT id,Selected__c,OrderNumber,Loading_Notes__c,Signature_Name__c,Signature_Date__c,OLI_Picked_Up_Or_Delivered__c,ShipToContactId,Most_Recent_Signature__c,
               (SELECT id, ownerid, Schedule_Loading_Event__c, Loader_Began_Loading__c, Loader_Finished_Loading__c, Schedule_Loading_Event__r.Tarp_Required__c  FROM Order_to_Loading_Events__r 
                WHERE Start_Time__c = TODAY AND Loader_Finished_Loading__c = null Order By Schedule_Loading_Event__r.Scheduled_Time_for_Truck_Loading__c ASC) FROM Order WHERE id = : recordId];
        if(ord.Loading_Notes__c != null){
            displayNotes = true;
            stepTwo = false;
        }
        
        if(ord.Order_to_Loading_Events__r.size()==0 || ord.Order_to_Loading_Events__r == null){
            message = 'There is not a loading event for this order.';
            error = true;
            displayNotes = false;
            stepTwo = false;
        } else {
            for(Order_to_Loading_Event__c o2L  :  ord.Order_to_Loading_Events__r){
                if(o2L.Schedule_Loading_Event__r.Tarp_Required__c){
                    tarpReq = true;
                }
            }
        }
        ord.Most_Recent_Signature__c = null;
        ord.Signature_Date__c = date.today();
        contactIdString = ord.ShipToContactId;
        List<Id> recordIds = new List<Id>();
        recordIds.add(ord.Id);
        apexpages.currentpage().getparameters().put('id', ord.Id);
        apexpages.currentpage().getparameters().put('recordIds', JSON.serialize(recordIds));
        apexpages.currentpage().getparameters().put('templateName', 'DeliveryDocket');
        generator = new DocketPDFGenerator();
        OLIsToLoad = 0;
        OLIsLoaded = 0;
        counter = 0;
        workOrders = new List<WorkOrder__c>();
        workOrders = generator.childRecordList;
        for(WorkOrder__c wo : workOrders){
            for(Order_Line_Item__c oli : wo.Order_Line_Items__r){
                if(oli.Order_Line_WO_Status__c != 'Work Order Completed'){
                    OLIsNotCompleted.add(oli);
                }
                else if(oli.Selected__c)
                    OLIsLoaded++;
                else
                    OLIsToLoad++;
            }
        }
        if(OLIsToLoad == 0 && OLIsLoaded == 0){
            error = true;
            message = 'This Order has no order line items to load.';
            displayButtons = true;
            displayNotes = false;
            stepTwo = false;
        }
        stampOpeningDocket = System.Now();
        
        
    }
    
    public PageReference cancel() {
        return new PageReference('/'+ recordId);
    }
    public void updateTally(){
        fileUploaded = false;
        OLIsToLoad = 0;
        OLIsLoaded = 0;
        workOrders = new List<WorkOrder__c>();
        workOrders = generator.childRecordList;
        OLIsSelected = new List<Order_Line_Item__c>();
        for(WorkOrder__c wo : workOrders){
            for(Order_Line_Item__c oli : wo.Order_Line_Items__r){
                if(oli.Order_Line_WO_Status__c != 'Work Order Completed'){
                    OLIsNotCompleted.add(oli);
                }
                else if(oli.Selected__c){
                    OLIsLoaded++;
                	OLIsSelected.add(oli);
                }
                else
                    OLIsToLoad++;
                
            }
        }
        if(OLIsSelected.size() > 0)
        	update OLIsSelected;
    }
    
    public void save() {
        fileUploaded = false;
        if(gotItText != 'Got it' || gotItText != 'Got It' || gotItText != 'got it'){
            message = 'Must acknowledge the loading notes by typing "Got it" into the text box.';
            error = true;
        } else{
            displayNotes = false;
            stepTwo = true;
            error = false;
            message = '';
            // TODO: Create Task  ----- uncomment after testing completed
            Task tas = new Task();
            tas.Subject = 'Follow up with customer in regards to the order loaded';
            tas.OwnerId = label.Follow_up_task_owner;
            tas.whatid = ord.id;
            insert tas;
        }
    }
    public void SaveOLIsLoaded(){
        fileUploaded = false;
        stepTwo = false;
        stepThree = true;
        OLIsSelected = new List<Order_Line_Item__c>();
        OLIsNotSelected = new List<Order_Line_Item__c>();
        for(WorkOrder__c wo : workOrders){
            for(Order_Line_Item__c oli : wo.Order_Line_Items__r){
                if(oli.Selected__c)
                    OLIsSelected.add(oli);
                else
                    OLIsNotSelected.add(oli);
            }
        }
        List<Id> OLIIds = new List<Id>();
            for(Order_Line_Item__c oli : OLIsSelected){
                OLIIds.add(oli.id);
            }
            OLIsSelectedIds = JSON.serialize(OLIIds);
        if(OLIsToLoad == 0){
            stepFour = true;
            stepThree = false;
            // Create packing slip record
            Packing_Slip__c packSlip = new Packing_Slip__c();
            packSlip.Order__c = ord.id;
            packSlip.Signature_Date__c = ord.Signature_Date__c;
            packSlip.Signature__c = ord.Most_Recent_Signature__c;
            packSlip.Signer_Name__c = ord.Signature_Name__c;
            insert packSlip;
            packSlipId = packSlip.id;
            
            // Update OLIs as picked up or delivered, also triggers invoice in OLI trigger handler.
            for(Order_Line_Item__c oli : OLIsSelected){
                oli.Packing_Slip__c = packSlip.id;
                //oli.Order_Line_WO_Status__c = 'Picked Up Or Delivered';
                //oli.Date_Order_Released__c = Date.today();
            }
            update OLIsSelected;
            
        }
        Boolean firstOneOnly = false;
        List<Order_to_Loading_Event__c> updateOrdertoLoad = new List<Order_to_Loading_Event__c>();
        For(Order_to_Loading_Event__c ordToLoad : ord.Order_to_Loading_Events__r){
            if(ordToLoad.Loader_Began_Loading__c == null && firstOneOnly == false){
                ordToLoad.Loader_Began_Loading__c = stampOpeningDocket;
                updateOrdertoLoad.add(ordToLoad);
                firstOneOnly = true;
            }   
        }
        if(updateOrdertoLoad.size()>0){
            update updateOrdertoLoad;
        }
    }
    public void back(){
        fileUploaded = false;
        stepTwo = true;
        stepThree = false;
    }
    public void backPDF(){
        stepFour = true;
            stepThree = false;
            error = false;
            message = '';
        driverSignature = false;
    }
    public void acceptName(){
        Order ordSign = [SELECT id, Most_Recent_Signature__c,Signature_Name__c, (SELECT id,Name FROM Attachments Order BY Createddate desc) FROM Order WHERE id = :ord.Id];
        signatureName = ord.Signature_Name__c;
        if(ordSign.Attachments.size()>0 && ordSign.Attachments[0].name == 'Signature.png' && signatureName != null && signatureName != ''){
            ordSign.Most_Recent_Signature__c = ordSign.Attachments[0].id;
			ordSign.Signature_Date__c = date.today();
            ordSign.Signature_Name__c = signatureName;
            update ordSign;
        	stepFour = true;
        	signed = true;
        	stepThree = false;
        	error = false;
       	 	message = '';
        	driverSignature = false;
        }else{
            error = true;
       	 	message = 'Must save signature or name before moving forward.';
        }
    }
    public void GeneratePacking(){
        fileUploaded = false;
        if(bypassText != 'BYPASS'){
            message = 'Type "BYPASS" in all caps to bypass this warning to generate a Packing Slip.';
            error = true;
        } else{
            stepFour = true;
            stepThree = false;
            error = false;
            message = '';
            // Create packing slip record
            Packing_Slip__c packSlip = new Packing_Slip__c();
            packSlip.Order__c = ord.id;
            packSlip.Signature_Date__c = ord.Signature_Date__c;
            packSlip.Signature__c = ord.Most_Recent_Signature__c;
            packSlip.Signer_Name__c = ord.Signature_Name__c;
            insert packSlip;
            packSlipId = packSlip.id;
            
            // Update OLIs as picked up or delivered, also triggers invoice in OLI trigger handler.
            for(Order_Line_Item__c oli : OLIsSelected){
                oli.Packing_Slip__c = packSlip.id;
                //oli.Order_Line_WO_Status__c = 'Picked Up Or Delivered';
                //oli.Date_Order_Released__c = Date.today();
            }
            update OLIsSelected;
            
        }
        
    }
    public void uploadPicture(){
        attachmentObj = new Attachment();
        attachmentObj.parentId = ord.id;
        String namingConvention = 'img' + counter;
        if(AttachmentName == null || AttachmentName == '' || AttachmentName == namingConvention){
            counter++;
            AttachmentName = 'img' + counter;
            
        }
        attachmentObj.Name = AttachmentName +'.jpg';
        attachmentObj.body = file;
        insert attachmentObj;
        attachmentObj = new Attachment();
        file = null;
        fileUploaded = true;
        System.debug(attachmentObj.Id);
    }
    public void signAndDate(){
        stepFour = false;
        driverSignature = true;
    }
    public PageReference saveToOrder(){
        insertPDF();
        Id loadingEvent = ord.Order_to_Loading_Events__r[0].Schedule_Loading_Event__c;
        return new PageReference('/'+ loadingEvent);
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
        
        
        List<Id> recordIds = new List<Id>();
        recordIds.add(ord.Id);
        PageReference pdfPage = Page.DeliveryDocketLoaderPDF;
        pdfPage.getParameters().put('id', recordId);
        pdfPage.getParameters().put('templateName', 'DeliveryDocket');
        pdfPage.getParameters().put('packSlip', packSlipId);
        
        att = new Attachment();
        Blob body;
        try {
            body = pdfPage.getContentAsPDF();
        } catch (VisualforceException e) {
            body = Blob.valueOf('The file was not properly generated!');
        }
        // Add packing slip pdf to the order
        att.Body = body;
        att.ContentType = 'application/pdf';      
        att.Name = 'Packing Slip '+Date.today().format();
        att.IsPrivate = false;
        att.ParentId = recordId;
        // insert att;
        
        Packing_Slip__c packSlip = new Packing_Slip__c();
        packSlip.Order__c = ord.id;
        packSlip.Signature_Date__c = ord.Signature_Date__c;
        packSlip.Signature__c = ord.Most_Recent_Signature__c;
        packSlip.Signer_Name__c = ord.Signature_Name__c;
        packSlip.Id = packSlipId;
        update packSlip;
        
        
        // Add packing slip pdf to the packing slip object
        att = new Attachment();       
        att.Body = body;
        att.ContentType = 'application/pdf';      
        att.Name = 'Packing Slip '+Date.today().format();
        att.IsPrivate = false;
        att.ParentId = packSlipId;
        insert att;
        
        // Stamp the time of signature for the Loading Event
        List<Order_to_Loading_Event__c> updateOrdertoLoad = new List<Order_to_Loading_Event__c>();
        Boolean firstOneOnly = false;
        For(Order_to_Loading_Event__c ordToLoad : ord.Order_to_Loading_Events__r){
            if(ordToLoad.Loader_Finished_Loading__c == null && firstOneOnly == false){
                ordToLoad.Loader_Finished_Loading__c = System.now();
                updateOrdertoLoad.add(ordToLoad);
                firstOneOnly = true;
            }   
        }
        if(updateOrdertoLoad.size()>0){
            update updateOrdertoLoad;
        }
        // Update OLIs as picked up or delivered, also triggers invoice in OLI trigger handler.
        for(Order_Line_Item__c oli : OLIsSelected){
            oli.Packing_Slip__c = packSlipId;
            oli.Order_Line_WO_Status__c = 'Picked Up Or Delivered';
            oli.Date_Order_Released__c = Date.today();
        }
        update OLIsSelected;
        
        // Remove signature from order
        ord.Signature_Date__c = null;
        ord.Most_Recent_Signature__c = null;
        ord.Signature_Name__c = null;
        update ord;
        
        
        //return packSlip.id;
	}
    public void generate() {
        isGenerated = true;

    }
    @RemoteAction
    public static string GenerateImage(string dataurl){

        Attachment myAttach = new Attachment();

        myAttach.name = 'Signature.png';
        myAttach.ParentId ='8018A000000b8zW';  
        myAttach.body = ((Blob) EncodingUtil.base64Decode(dataurl.split(',')[1]));
        insert myAttach;
        return myAttach.Id;
    }
    
    
    // Signature portion of the controller
    public id objParentId{get;set;}
	public String getJSStart() { return '<script>document.write('; } 
    public String getJSEnd() { return ')</script>'; }   
    
    
    @RemoteAction
    public static String uploadSignature(String b64SignData, String id){
        returnData ret = new returnData();
        ret.success = true;
        ret.message = 'Signature uploaded successfully';
        try{
            Blob signature = EncodingUtil.base64Decode(b64SignData);
            Attachment att = new Attachment();
            att.body = signature;
            att.ContentType = 'image/png';
            att.name = 'eSignature_dtd_' + Datetime.now().format('MM_dd_yyyy_HH_MM_ss');
            att.IsPrivate = false;
            att.ParentId = id;
            insert att;
            ID objParentId = (ID) id;
            Schema.SObjectType sobjectType = objParentId.getSObjectType();
            String sobjectName = sobjectType.getDescribe().getName();
            sObject s = Schema.getGlobalDescribe().get(sobjectName).newSObject() ;
            s.put('Id',objParentId);
            s.put('Most_Recent_Signature__c', att.Id);
            update s;
        }catch(Exception e){
            ret.success = false;
            ret.message = e.getMessage();
        }    
 
        return JSON.serialize(ret);
    }
 
     private class returnData{
        Boolean success {get;set;}
        String message {get;set;}
    }
    
    @RemoteAction
    global static String saveSignature(String signatureBody, id parentId){
        returnData ret = new returnData();
        ret.success = true;
        ret.message = 'Signature uploaded successfully';
        try{
            system.debug('Record== ' + parentId);
            system.debug(signatureBody);
            Attachment a = new Attachment();
            a.ParentId =parentId;
            a.Body = EncodingUtil.base64Decode(signatureBody);
            a.ContentType = 'image/png';
            a.Name = 'Signature Capture.png';
            insert a;
            
            Schema.SObjectType sobjectType = parentId.getSObjectType();
            String sobjectName = sobjectType.getDescribe().getName();
            sObject s = Schema.getGlobalDescribe().get(sobjectName).newSObject() ;
            s.put('Id',parentId);
            s.put('Most_Recent_Signature__c', a.Id);
            update s;
            
        }catch(Exception e){
            system.debug(e);
            
        }
        return JSON.serialize(ret);
    }
}