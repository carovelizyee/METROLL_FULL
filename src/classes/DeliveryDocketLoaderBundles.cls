/**
 * Developer: Omnivo Digital
 * Purpose: This class is the controller for the functionality of the DeliveryLoaderWithBundlesPage that provides lots of functionality to load items.
 */
global without sharing class DeliveryDocketLoaderBundles {
    public Id recordId {get;set;}
    public Schedule_Loading_Event__c eve {get;set;}
    public Boolean displayNotes {get;set;}
    public Boolean stepTwo {get;set;}
    public Boolean stepThree {get;set;}
    public Boolean stepFour {get;set;}
    public Boolean display {get;set;}
    public Boolean showMessage {get;set;}
    public Boolean driverSignature {get;set;}
    public Boolean error {get;set;}
    public Boolean displayButtons {get;set;}
    public Boolean fileUploaded {get;set;}
    public Boolean fileExist {get;set;}
    public Boolean signatureExist {get;set;}
    public Boolean isGenerated{get;set;}
    public Boolean signed {get;set;}
    public string contactIdString {get;set;}
    public String message {get;set;}
    public String bypassText {get;set;}
    public String gotItText {get;set;}
    public String selectedOLIId {get;set;}
    public String signatureName {get;set;}
    public String signatureAttachmentID {get;set;}
    public Map<Id, Packing_Slip__c> orderIdToPackingSlip;
    public Attachment attachmentObj {get;set;}
    public Blob file{get;set;}
    public Blob file1{get;set;}
    public Blob file2{get;set;}
    public Blob file3{get;set;}
    public String AttachmentName1 {get;set;}
    public String AttachmentName2 {get;set;}
    public String AttachmentName3 {get;set;}
    public String AttachmentName {get;set;}
    public Integer OLIsToLoad {get;set;}
    public Integer BundlesToLoad {get;set;}
    public Integer OLIsLoaded {get;set;}
    public Integer BundlesLoaded {get;set;}
    public Integer counter {get;set;}
    public List<Packing_Slip__c> packingSlipsList {get;set;}
    public List<Order_Line_Item__c> OLIsNotSelected {get;set;}
    public List<Order_Line_Item__c> OLIsSelected {get;set;}
    public List<Order_Line_Item__c> OLIsNotCompleted {get;set;}
    public List<Order_Line_Item__c> oliDisplayList {get;set;}
    public String OLIsSelectedIds {get;set;}
    public Attachment att {get;set;}
    public DateTime stampOpeningDocket {get;set;}
    global Boolean signatureAccepted {get;set;}
    public Boolean tarpReq {get;set;}
    public Set<Id> orderIds {get;set;}
    Map<Id, Order> ordersMap {get;set;}
    public Integer countTotalRecords{get;set;}
    public List<DeliveryDocketLoaderBundles.currentOrderWrapper> wrapperOrders {get;set;}
    public List<DeliveryDocketLoaderBundles.BundleWrapper> wrappedBundles {get;set;}
    public Decimal weight {get;set;}
    public boolean show {get;set;}
    public boolean refreshMessage {get;set;}
    public boolean refreshMessageBundles {get;set;}
    public boolean loadRemains {get;set;}
    public List<Order> updateOrderList {get; set;}
    public List<Bundle__c> bundleList {get; set;}
    public DeliveryDocketLoaderBundles(){
        recordId = apexpages.currentpage().getparameters().get('id');
        gotItText = '';
        display = false;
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
        signatureExist = false;
        tarpReq = false;
        fileExist = false;
        OLIsToLoad = 0;
        BundlesToLoad = 0;
        OLIsLoaded = 0;
        BundlesLoaded = 0;
        counter = 0;
        weight = 0.0;
        show = false;
        showMessage = false;
        refreshMessage = false;
        refreshMessageBundles = false;
        loadRemains = false;
        file1=null;
        file2=null;
        file3=null;
        AttachmentName1='';
        AttachmentName2='';
        AttachmentName3='';
        OLIsNotCompleted = new List<Order_Line_Item__c>();
        attachmentObj = new Attachment();
        //workOrders = new List<WorkOrder__c>();
        orderIds = new Set<Id>();
        List<Id> recordIds = new List<Id>();
        wrapperOrders = new List<DeliveryDocketLoaderBundles.currentOrderWrapper>();
        oliDisplayList = new List<Order_Line_Item__c>();
        //This checks to see if recordId relates to the Loading Event, if so it assigns the recordId differently
        eve = [SELECT Id, Signature_Name__c, Loader_Began_Loading__c, Loader_Finished_Loading__c, Name, Reviewed_Date__c FROM Schedule_Loading_Event__c WHERE Id =: recordId LIMIT 1];
        List<Order_To_Loading_Event__c> OTLEList = [SELECT Order__c, Schedule_Loading_Event__c FROM Order_To_Loading_Event__c WHERE Schedule_Loading_Event__c =: recordId];
        if(OTLEList != null && !OTLEList.isEmpty()){
            for(Order_To_Loading_Event__c o : OTLEList){
                orderIds.add(o.Order__c);
            }
        }
        Map<Id, WorkOrder__c> OrderToWorkOrder = new Map<Id, WorkOrder__c>();
        Map<Id, Bundle__c> OrderToBundle = new Map<Id, Bundle__c>();
        Map<Id, Order_Line_Item__c> OrderToOLE = new Map<Id, Order_Line_Item__c>();
        countTotalRecords = [SELECT count() FROM Order WHERE Id IN: orderIds];
        ordersMap = new Map<Id, Order> ([SELECT id,Name,Selected__c,OrderNumber,Loading_Notes__c,Signature_Name__c,Signature_Date__c,OLI_Picked_Up_Or_Delivered__c,ShipToContactId,Most_Recent_Signature__c, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode,
               (SELECT id, ownerid, Schedule_Loading_Event__c, Loader_Began_Loading__c, Loader_Finished_Loading__c, Schedule_Loading_Event__r.Tarp_Required__c  FROM Order_to_Loading_Events__r 
                WHERE Start_Time__c = TODAY AND Loader_Finished_Loading__c = null Order By Schedule_Loading_Event__r.Scheduled_Time_for_Truck_Loading__c ASC),(SELECT Id, Name, Order_No_SF__c FROM WorkOrders__r),(SELECT Id, Name, Picked_Up__c, Weight__c, Order__c, Is_Scanned__c, Finished_Bundle_Location__c, Schedule_Loading_Event__c, Selected__c   FROM Bundles__r),(SELECT Id, Name, Selected__c, Order_Line_WO_Status__c, Line_Item_Number__c, Order_Line_Description__c, Total_Estimated_Weight__c, Qty_Ordered__c, Metroll_Loader_Initial__c, Driver_Initial__c, Schedule_Loading_Event__c FROM Order_Line_Items__r) FROM Order WHERE id IN: orderIds]);
        bundleList = [SELECT Id, Name, Picked_Up__c, Weight__c, Order__c, Is_Scanned__c, Finished_Bundle_Location__c, Schedule_Loading_Event__c, Selected__c, Order__r.OLI_Picked_Up_Or_Delivered__c, Order_Number__c,Length_of_Longest_Piece__c,Number_of_Pieces_in_the_Bundle__c,Work_Order_Description1__c, (SELECT Id, Name, Quantity__c, Order_Line_Item__c FROM Bundle_Line_Items__r) FROM Bundle__c WHERE Order__c IN: ordersMap.keySet() AND Schedule_Loading_Event__c =: recordId];
        List<WorkOrder__c> workOrdersWithLineItems = new List<WorkOrder__c>();
        workOrdersWithLineItems = [SELECT Id, Order_No_SF__c, Name, Bundles__c,Finished_Material_Location__c, Status__c, Date_Order_Released__c, (SELECT Id, Name, Selected__c, Order_Line_WO_Status__c, Line_Item_Number__c, Order_Line_Description__c, Total_Estimated_Weight__c, Qty_Ordered__c, Metroll_Loader_Initial__c, Driver_Initial__c, Schedule_Loading_Event__c  FROM Order_Line_Items__r) FROM WorkOrder__c WHERE Order_No_SF__c IN: ordersMap.keySet()];
        Map<String, WorkOrder__c> OrderToWorkOrderMap = new Map<String, WorkOrder__c>();
        List<Bundle__c> bundlesToUpdate = new List<Bundle__c>();
        List<Order_Line_Item__c> oliToUpdate = new List<Order_Line_Item__c>();
        for(Order ord : ordersMap.values()){
            if(ord.Loading_Notes__c != null){
                displayNotes = true;
                stepTwo = false;
            }
            for(Order_to_Loading_Event__c o2L  :  ord.Order_to_Loading_Events__r){
                if(o2L.Schedule_Loading_Event__r.Tarp_Required__c){
                    tarpReq = true;
                }
            }
            //ord.Most_Recent_Signature__c = null;
            ord.Signature_Date__c = date.today();
            contactIdString = ord.ShipToContactId;
            
            DeliveryDocketLoaderBundles.currentOrderWrapper orderInfo = new DeliveryDocketLoaderBundles.currentOrderWrapper(ord);           
            
            wrappedBundles = new List<DeliveryDocketLoaderBundles.BundleWrapper>();
            Set<Id> oliIds = new Set<Id>();
            for(Bundle__c b : bundleList){
                display = true;
                if(b.Schedule_Loading_Event__c == recordId){
                    if(b.Is_Scanned__c){
                        weight = weight + b.Weight__c;
                        BundlesLoaded++;
                    }else{
                        BundlesToLoad++;
                    }
                    DeliveryDocketLoaderBundles.BundleWrapper wrappedBundle = new DeliveryDocketLoaderBundles.BundleWrapper(b);
                    wrappedBundles.add(wrappedBundle);
                    for(Bundle_Line_Item__c bli : b.Bundle_Line_Items__r){
                        oliIds.add(bli.Order_Line_Item__c);
                    }
                }
            }    
            wrapperOrders.add(orderInfo);
        }
        List<Order_Line_Item__c> oliList = new List<Order_Line_Item__c>();
        List<Order_Line_Item__c> tempOliList = [SELECT Id, Order_Line_WO_Status__c, Quantity_Remaining__c, ProductID__r.Family  FROM Order_Line_Item__c WHERE Order__c IN: ordersMap.keySet() AND (Order_Line_WO_Status__c != 'Picked Up Or Delivered' OR Quantity_Remaining__c > 0 OR ProductID__r.Family != 'SERVICES') AND Bypass_Loading_Event__c != true];
        for(Order_Line_Item__c oli : tempOliList){
            if(oli.Order_Line_WO_Status__c == 'Picked Up or Delivered'){
                continue;
            }
            else if(oli.Quantity_Remaining__c <= 0){
                continue;
            }
            else if(oli.ProductID__r.Family == 'SERVICES'){
                continue;
            }else{
                oliList.add(oli);
            }
        }
        if(oliList.size() > 0 && eve.Reviewed_Date__c != null){
            display = false;
            showMessage = true;
        }
        wrappedBundles.sort();
        List<Attachment> attachmentsOnEvent = [SELECT Name From Attachment WHERE ParentId =: eve.Id];
        if(attachmentsOnEvent.size() > 0){
            for(Attachment att : attachmentsOnEvent){
                System.debug('Current att is ' + att);
                if(att.Name.contains('Signature')){
                    System.debug('Signature found');
                    signatureExist = true;
                }else{
                    fileExist = true;
                }
            }
        }
    }  
    public void loadStartTime(){
        if(eve.Loader_Began_Loading__c == null){
            eve.Loader_Began_Loading__c = System.now();
            update eve;
        }
    }
    public void refreshBundles() {
        System.debug('refresh bundles called');
        // Query the list of bundles again and update any necessary variables
        // For example, if you're using a wrapper class to display the bundles, update the wrapper list here
        // Then, rerender the Visualforce component that displays the list
        bundleList = [SELECT Id, Name, Picked_Up__c, Weight__c, Order__c, Is_Scanned__c, Finished_Bundle_Location__c, Schedule_Loading_Event__c, Selected__c, Order__r.OLI_Picked_Up_Or_Delivered__c, Order_Number__c,Length_of_Longest_Piece__c,Number_of_Pieces_in_the_Bundle__c,Work_Order_Description1__c, (SELECT Id, Name, Quantity__c, Order_Line_Item__c FROM Bundle_Line_Items__r) FROM Bundle__c WHERE Order__c IN: ordersMap.keySet() AND Schedule_Loading_Event__c =: recordId];
        System.debug(bundleList);
        wrapperOrders = new List<DeliveryDocketLoaderBundles.currentOrderWrapper>();
        List<WorkOrder__c> workOrdersWithLineItems = new List<WorkOrder__c>();
        for(Order ord : ordersMap.values()){
            DeliveryDocketLoaderBundles.currentOrderWrapper orderInfo = new DeliveryDocketLoaderBundles.currentOrderWrapper(ord);           
            wrappedBundles = new List<DeliveryDocketLoaderBundles.BundleWrapper>();
            Set<Id> oliIds = new Set<Id>();
            for(Bundle__c b : bundleList){
                display = true;
                if(b.Schedule_Loading_Event__c == recordId){
                    if(b.Is_Scanned__c){
                        weight = weight + b.Weight__c;
                        BundlesLoaded++;
                    }else{
                        BundlesToLoad++;
                    }
                    DeliveryDocketLoaderBundles.BundleWrapper wrappedBundle = new DeliveryDocketLoaderBundles.BundleWrapper(b);
                    wrappedBundles.add(wrappedBundle);
                    for(Bundle_Line_Item__c bli : b.Bundle_Line_Items__r){
                        oliIds.add(bli.Order_Line_Item__c);
                    }
                }
            }    
            wrapperOrders.add(orderInfo);
        }
    }
    
        
    
    public PageReference updateScannedFieldOnBundle() {
        //weight = 0.0;
        String bundleId = Apexpages.currentPage().getParameters().get('bundleId');
        //List<Bundle__c> bundles = [SELECT Id, Is_Scanned__c, Weight__c FROM Bundle__c WHERE Id = :bundleId];
        List<Bundle__c> bundles = [SELECT Id, Is_Scanned__c, Weight__c FROM Bundle__c WHERE Id = :bundleId];
        if (bundles.isEmpty()) { return null; }
        Bundle__c bundle = bundles[0];
        if (bundle.Is_Scanned__c) { return null; }
        bundle.Is_Scanned__c = true;
        weight = weight + bundles[0].Weight__c;
        BundlesLoaded++;
        BundlesToLoad--;
        update bundle;
        return null;
    }
    
    
    public PageReference cancel() {
        return new PageReference('/'+ recordId);
    }
    public void updateTally(){
        fileUploaded = false;
        
        Order_Line_Item__c currentOLI = [SELECT Id, Selected__c, Order_Line_WO_Status__c, Total_Estimated_Weight__c FROM Order_Line_Item__c WHERE Id =: selectedOLIId];
        System.debug('currentOLI is ' + currentOLI);
        OLIsSelected = new List<Order_Line_Item__c>();
                if(currentOLI.Order_Line_WO_Status__c != 'Work Order Completed'){
                    OLIsNotCompleted.add(currentOLI);
                }
                else if(currentOLI.Selected__c == false){
                    currentOLI.Selected__c = true;
                    OLIsToLoad--;
                    OLIsLoaded++;
                    weight = weight + currentOLI.Total_Estimated_Weight__c;
                	OLIsSelected.add(currentOLI);
                }
                else{
                    currentOLI.Selected__c = false;
                    OLIsLoaded--;
                    OLIsToLoad++;
                    weight = weight - currentOLI.Total_Estimated_Weight__c;
                    OLIsSelected.add(currentOLI);
                }
        
        if(OLIsSelected.size() > 0){
            update OLIsSelected;
        }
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
            tas.whatid = eve.id;
            insert tas;
        }
    }
    public void SaveOLIsLoaded(){
        System.debug('SaveOlisIsLoaded');
        stepTwo = false;
        stepThree = true;
        display = false;
        Map<Id, WorkOrder__c> OrderToWorkOrder = new Map<Id, WorkOrder__c>();
        Map<Id, Bundle__c> OrderToBundle = new Map<Id, Bundle__c>();
        Map<Id, Order_Line_Item__c> OrderToOLE = new Map<Id, Order_Line_Item__c>();
        List<Bundle__c> bundlesUpdateList = new List<Bundle__c>();
        
        
        Boolean firstOneOnly = false;
        List<Order_to_Loading_Event__c> updateOrdertoLoad = new List<Order_to_Loading_Event__c>();
        orderIdToPackingSlip = new Map<Id, Packing_Slip__c>();
        System.debug(BundlesToLoad);
        if(BundlesToLoad == 0){
            stepFour = true;
            stepThree = false;

            // Create packing slip record
            for(Order ord : ordersMap.values()){

                Packing_Slip__c packSlip = new Packing_Slip__c();
                packSlip.Order__c = ord.id;
                packSlip.Signature_Date__c = Date.today();
                //packSlip.Signature__c = signatureAttachmentID;
                packSlip.Signer_Name__c = String.isNotBlank(signatureName) ? signatureName : 'NOT YET SIGNED';
                orderIdToPackingSlip.put(ord.Id, packSlip);
                For(Order_to_Loading_Event__c ordToLoad : ord.Order_to_Loading_Events__r){
                    if(ordToLoad.Loader_Began_Loading__c == null && firstOneOnly == false){
                        ordToLoad.Loader_Began_Loading__c = stampOpeningDocket;
                        updateOrdertoLoad.add(ordToLoad);
                        firstOneOnly = true;
                    }   
                }
            } 
            
            insert orderIdToPackingSlip.values();

            List<Packing_Slip__c> packSlips = [SELECT Id, Order__c FROM Packing_Slip__c WHERE Order__c IN :orderIdToPackingSlip.keySet()];

            Map<Id, Packing_Slip__c> orderIdToPackingSlipWithIds = new Map<Id, Packing_Slip__c>();
            for(Packing_Slip__c packSlip : packSlips) {
                orderIdToPackingSlipWithIds.put(packSlip.Order__c, packSlip);
            }

            List<Bundle__c> newBundlesMade = [SELECT Id, Order__c FROM Bundle__c WHERE Schedule_Loading_Event__c =: eve.Id AND Is_Scanned__c = true];
            
            for(Bundle__c bundle : newBundlesMade){
                if(orderIdToPackingSlipWithIds.containsKey(bundle.Order__c)){
                    Packing_Slip__c p = orderIdToPackingSlipWithIds.get(bundle.Order__c);
                    bundle.Packing_Slip__c = p.Id;
                    bundlesUpdateList.add(bundle);
                }
            }
            
            List<Bundle__c> newBundles = [SELECT Id FROM Bundle__c WHERE Schedule_Loading_Event__c =: eve.Id AND Is_Scanned__c = false];
            
            List<Order_Line_Item__c> oliList = new List<Order_Line_Item__c>();
            List<Order_Line_Item__c> tempOliList = [SELECT Id, Name, Order_Line_WO_Status__c, Quantity_Remaining__c, ProductID__r.Family  FROM Order_Line_Item__c WHERE Order__c IN: ordersMap.keySet() AND (Order_Line_WO_Status__c != 'Picked Up Or Delivered' OR Quantity_Remaining__c > 0 OR ProductID__r.Family != 'SERVICES') AND Bypass_Loading_Event__c != true];
                for(Order_Line_Item__c oli : tempOliList){
                    if(oli.Order_Line_WO_Status__c == 'Picked Up or Delivered'){
                        continue;
                    }
                    else if(oli.Quantity_Remaining__c <= 0){
                        continue;
                    }
                    else if(oli.ProductID__r.Family == 'SERVICES'){
                        continue;
                    }else{
                        oliList.add(oli);
                    }
                }
            //If any OLIs need reviewed or there is potentially new bundles, display the message
            if(oliList.size() > 0){
                oliDisplayList = oliList;
                refreshMessage = true;
                stepFour = false;
                return;
            }else if(newBundles.size() > 0){
                refreshMessageBundles = true;
                stepFour = false;
                return;
            }
        }else{
            stepFour = true;
            return;
        }
        if(bundlesUpdateList.size()>0){
            update bundlesUpdateList;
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
        updateOrderList = new List<Order>();
        System.debug('orderIds is ' + orderIds);
        Schedule_Loading_Event__c currentEvent = [SELECT Id, Signature_Name__c, (SELECT Id, Name FROM Attachments ORDER BY Createddate desc) FROM Schedule_Loading_Event__c WHERE Id =: recordId LIMIT 1];
        signatureName = eve.Signature_Name__c;
        //List<Order> ordSignList = [SELECT id, Most_Recent_Signature__c,Signature_Name__c, (SELECT id,Name FROM Attachments Order BY Createddate desc) FROM Order WHERE id IN: orderIds];
        /*for(Order ordSign : ordSignList){
            if(currentEvent.Attachments.size() > 0 && currentEvent.Attachments[0].name == 'Signature.png' && signatureName != null && signatureName != ''){
                signatureAttachmentID = currentEvent.Attachments[0].id;
                ordSign.Signature_Name__c = signatureName;
                ordSign.Most_Recent_Signature__c = currentEvent.Attachments[0].id;
                ordSign.Signature_Date__c = date.today();
                updateOrderList.add(ordSign);
                stepFour = true;
                signed = true;
                signatureExist = true;
                stepThree = false;
                error = false;
                message = '';
                driverSignature = false;
            }else{
                error = true;
                message = 'Must save signature or name before moving forward.';
            }
        }*/
        for(Id orderId : orderIdToPackingSlip.keySet()){
            if(currentEvent.Attachments.size() > 0 && currentEvent.Attachments[0].name == 'Signature.png' && signatureName != null && signatureName != ''){
                signatureAttachmentID = currentEvent.Attachments[0].id;
                Order ordSign = new Order();
                ordSign.Id = orderId;
                ordSign.Signature_Name__c = signatureName;
                ordSign.Most_Recent_Signature__c = currentEvent.Attachments[0].id;
                ordSign.Signature_Date__c = date.today();
                updateOrderList.add(ordSign);

                Packing_Slip__c packSlip = orderIdToPackingSlip.get(orderId);
                packSlip.Signer_Name__c = signatureName;
                packSlip.Signature_Date__c = date.today();
                packSlip.Signature__c = currentEvent.Attachments[0].id;


                stepFour = true;
                signed = true;
                signatureExist = true;
                stepThree = false;
                error = false;
                message = '';
                driverSignature = false;
            }else{
                error = true;
                message = 'Must save signature or name before moving forward.';
            }
        }
        if(updateOrderList.size() > 0){
            System.debug('updateOrderList size is ' + updateOrderList.size());
            update updateOrderList;
        }

        update orderIdToPackingSlip.values();
    }
    public void GeneratePacking(){
        System.debug('generate packing called');
        fileUploaded = false;

        if(bypassText != 'BYPASS'){
            message = 'Type "BYPASS" in all caps to bypass this warning to generate a Packing Slip.';
            error = true;
        } else{
            stepFour = true;
            stepThree = false;
            error = false;
            message = '';
            packingSlipsList = new List<Packing_Slip__c>();
            // Create packing slip record
            For(Order ord : updateOrderList){
                Packing_Slip__c packSlip = new Packing_Slip__c();
                packSlip.Order__c = ord.Id;
                packSlip.Signature_Date__c = ord.Signature_Date__c;
                packSlip.Signature__c = ord.Most_Recent_Signature__c;
                packSlip.Signer_Name__c = ord.Signature_Name__c;
            }
            
            System.debug('packingList size before insert is ' + packingSlipsList.size());
            insert packingSlipsList;
            
            List <Packing_Slip__c> psList = [SELECT Id FROM Packing_Slip__c WHERE Order__c IN: orderIds];
            // Update OLIs as picked up or Delivered, also triggers invoice in OLI trigger handler.
            for(Order_Line_Item__c oli : OLIsSelected){
                for(Packing_Slip__c packSlip : psList){
                    oli.Packing_Slip__c = packSlip.id;
                }
            }
            update OLIsSelected;
            
        }
        
    }
    public void uploadPicture(){
        system.debug('uploadPicture');
        if(file != null) {
            attachmentObj = new Attachment();
            attachmentObj.parentId = recordId;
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
        } else {
            // Handle the case where no file was uploaded.
            fileUploaded = false;
            ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR, 'No file selected. Please select a file to upload.');
            ApexPages.addMessage(myMsg);
        }
    }
    
    
    public void signAndDate(){
        stepFour = false;
        driverSignature = true;
    }
    public PageReference saveToOrder(){
        insertPDF();
        eve.Loader_Finished_Loading__c = System.now();
        update eve;
        bundleList = [SELECT Id, Picked_Up__c FROM Bundle__c WHERE Schedule_Loading_Event__c =: recordId];
        for(Bundle__c b : bundleList){
            b.Picked_Up__c = true;
        }
        /*List<Order> updateOrders = new List<Order>();
        for(Order o : ordersMap.values()){
            o.Status = 'Picked Up / Delivered';
            updateOrders.add(o);
        }*/
        update bundleList;
        //System.debug(updateOrders);
        /*if(!updateOrders.isEmpty()){
            update updateOrders;
        }*/
        return new PageReference('/'+ recordId);
    }
    
    public void insertPDF() {
        /*Map<Id, Order_Line_Item__c> updateOLI = new Map<Id,Order_Line_Item__c>();
        List<Packing_Slip__c> updatePackingSlips = new List<Packing_Slip__c>();
        List<Packing_Slip__c> packingSlips = [SELECT Id, Order__c, Signature_Date__c, Signature__c, Signer_Name__c FROM Packing_Slip__c WHERE Order__c IN: orderIds];
        for(Packing_Slip__c packSlip : packingSlips){
            for(Order ord : ordersMap.values()){
                if(packSlip.Order__c == ord.id){
                    packSlip.Signature_Date__c = ord.Signature_Date__c;
                    packSlip.Signature__c = ord.Most_Recent_Signature__c;
                    packSlip.Signer_Name__c = ord.Signature_Name__c;
                    updatePackingSlips.add(packSlip);
                }
            }    
        }
        if(updatePackingSlips.size() > 0){
            //update updatePackingSlips;
        }*/
        
        List<Order_to_Loading_Event__c> updateOrdertoLoad = new List<Order_to_Loading_Event__c>();
        for(Order ord : ordersMap.values()){
            if(ord.Order_to_Loading_Events__r.size() > 0){
                For(Order_to_Loading_Event__c ordToLoad : ord.Order_to_Loading_Events__r){
                    if(ordToLoad.Loader_Finished_Loading__c == null){
                        ordToLoad.Loader_Finished_Loading__c = System.now();
                        updateOrdertoLoad.add(ordToLoad);
                    }   
                }
            }    
        }
        
        if(updateOrdertoLoad.size()>0){
            update updateOrdertoLoad;
        }
        
        
        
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
 
    public class returnData{
        Boolean success {get;set;}
        String message {get;set;}
    }

    private void createAtt( Blob theFile, string recordID, string filename){
        system.debug('uploadOneFile');
        if(theFile != null) {
            Attachment att = new Attachment();
            att.Name = filename;
            att.Body = theFile;
            att.ParentId = recordID;
            att.Description = 'File Upload Done';
            insert att;
            //if I don't do this hre i get this error:
            //Maximum view state size limit (170KB) exceeded. Actual view state size for this page was 186.595KB

            theFile=null;
            att=null;
        }
        //return null;
    }

    public void uploadFileV1(){
        System.debug('uploadFilesV1 called with ');
        System.debug(recordId);

        if(file1== null && file2 == null && file3== null){
            fileUploaded=false;
            ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR, 'No file selected. Please select a file to upload.');
            ApexPages.addMessage(myMsg);
        }
        else {
            try {
                String AttachmentName;
                Integer counter = 0;
                //List<Attachment> attList = new List<Attachment>();


                createAtt(file1, recordId, string.isBlank(AttachmentName1) ? 'img1.jpg' : AttachmentName1 + '.jpg');
                file1=null; //to avoid view state error
                createAtt(file2, recordId, string.isBlank(AttachmentName2) ? 'img2.jpg' : AttachmentName2 + '.jpg');
                file2=null;//to avoid view state error
                createAtt(file3, recordId, string.isBlank(AttachmentName3) ? 'img3.jpg' : AttachmentName3 + '.jpg');
                file3=null;//to avoid view state error

                fileUploaded=true;
                ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.CONFIRM, 'Files uploaded sucessfully');
                ApexPages.addMessage(myMsg);

            } catch (Exception e) {
                fileUploaded=false;
                system.debug(e);
                ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR, e.getMessage());
                ApexPages.addMessage(myMsg);
            }
        }

    }
    @RemoteAction
    public static returnData uploadFiles(List<FileWrapper> files, String recordId) {
        System.debug('uploadFiles called with ');
        System.debug(files);
        System.debug(recordId);
        returnData response = new returnData();
        try{
            String AttachmentName;
            Integer counter = 0;
            List<Attachment> attList = new List<Attachment>();
            for (FileWrapper file : files) {
                Attachment attachment = new Attachment();
                String namingConvention = 'img' + counter;
                if(AttachmentName == null || AttachmentName == '' || AttachmentName == namingConvention){
                    counter++;
                    AttachmentName = 'img' + counter;
                }
                attachment.Name = AttachmentName +'.jpg';
                attachment.parentId = recordId;
                attachment.body = EncodingUtil.base64Decode(file.base64);
                attList.add(attachment);
            }
            insert attList;
        }catch(Exception e){
            response.success = false;
            response.message = e.getMessage();
        }    
        
        response.success = !files.isEmpty();
        response.message = files.isEmpty() ? 'No file selected. Please select a file to upload.' : 'Files uploaded successfully';
        System.debug('response is ' + response);
        return response;
    }
    public void confirmFileUpload(){
        System.debug('confirmFileUpload Called');
        fileUploaded = true;
    }


    public class FileWrapper {
        public String fileName { get; set; }
        public String base64 { get; set; }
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
    public class currentOrderWrapper{
        public Order thisOrder { get; set; }
        public String address {get; set;}
        public Boolean isLastOrder {get; set;}
        public currentOrderWrapper(Order o){
            thisOrder = o;
            address = '';
            if(o.ShippingStreet != null){
                address += o.ShippingStreet + ', ';
            }
            if(o.ShippingCity != null){
                address += o.ShippingCity + ', ' ;
            }
            if(o.ShippingState != null){
                address += o.ShippingState + ' ';
            }
            if(o.ShippingPostalCode != null){
                address += o.ShippingPostalCode;
            }
        }
    
        public List<DeliveryDocketLoaderBundles.workOrderWrapper> workOrders {get;set;}
        public List<DeliveryDocketLoaderBundles.BundleWrapper> Bundles {get;set;}
    }
    
    
    public class workOrderWrapper{
        public WorkOrder__c thisWorkOrder {get;set;}
        public workOrderWrapper(WorkOrder__c w){
            thisWorkOrder = w;
        }
        
        public List<DeliveryDocketLoaderBundles.OrderLineItemWrapper> OrderLineItems {get;set;}
    }
    public class OrderLineItemWrapper{
        public Order_Line_Item__c thisOLI {get;set;}
        public OrderLineItemWrapper(Order_Line_Item__c oli){
            thisOLI = oli;
        }
        
    }
    public class BundleWrapper implements Comparable {
        public Bundle__c thisBundle {get;set;}
        public List<BundleLineItemWrapper> BundleLineItems {get;set;}
        
        public BundleWrapper(Bundle__c b){
            thisBundle = b;
            BundleLineItems = new List<BundleLineItemWrapper>();
            for (Bundle_Line_Item__c bli : b.Bundle_Line_Items__r) {
                BundleLineItems.add(new BundleLineItemWrapper(bli));
            }
        }
        
        public Integer compareTo(Object compareTo) {
            BundleWrapper compareToBundle = (BundleWrapper)compareTo;
            if (thisBundle.Weight__c == compareToBundle.thisBundle.Weight__c) return 0;
            if (thisBundle.Weight__c < compareToBundle.thisBundle.Weight__c) return 1;
            return -1; 
        }
    }
    
    public class BundleLineItemWrapper {
        public Bundle_Line_Item__c thisBundleLineItem {get;set;}
        
        public BundleLineItemWrapper(Bundle_Line_Item__c bli) {
            thisBundleLineItem = bli;
        }
    }
}