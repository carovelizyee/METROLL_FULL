public with sharing class OperatorsWorkOrderDetails {

    public static String SCRAP_COIL_MATERIAL_NAME = 'SCRAP-COIL';

    public Id woId { get; set; }
    public WorkOrder__c wo { get; set; }
    public User usr { get; set; }

    public List<Order_Line_Item__c> lineItems { get; set; }
    public Boolean hasLineItems {  get {return lineItems != null && lineItems.size() > 0;
    }
    }
    public Integer noLIColumns {  get {return SObjectType.Order_Line_Item__c.fieldSets.Operators_List_View.getFields().size();
    }
    }

    public List<Coil_Inventory__c> coilOptions { get; set; }

    public List<CoilUsageWrapper> usages { get; set; }

    private Map<Id, Coil_Inventory__c> coilsMap = new Map<Id, Coil_Inventory__c>();

    private List<Coil_Usage__c> usagesToDelete { get; set; }

    public Boolean canPrint { get; set; }
    public String cannotPrintMessage { get; set; }
    public String cannotUploadQCFormMessage { get; set; }

    public Boolean canAddCoils { get; set; }
    public String cannotAddCoilsMessage { get; set; }
    public Boolean isBundleAvailable {get;set;}
    public Boolean showEnabledQCFormUpload { get; set; }
    public Boolean showDisabledQCFormUpload { get; set; }

    public OperatorsWorkOrderDetails(ApexPages.StandardController ctrl) {

        woId = ctrl.getId();

        LoadData();
    }


    @AuraEnabled
    public static List<OrderLineItem> getRelatedOrderLineItemsByWOId(String woId){
        Id rtQTY = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();

        List<OrderLineItem> resultLst = new List<OrderLineItem>();
        List<Order_Line_Item__c> relatedLineItems = new List<Order_Line_Item__c>();
        if(!String.isBlank(woId) && woId != null) relatedLineItems = getLineItemsByOrderId(woId);

        for(Order_Line_Item__c item : relatedLineItems ) {
            resultLst.add(new OrderLineItem(
                    item.Id,
                    item.List_Sort_Order__c == null ? item.Line_Item_Number__c : String.valueOf(item.List_Sort_Order__c),
                    item.Order_Line_Description__c == null ? '' : item.Order_Line_Description__c,
                    item.Special_Notes__c == null ? '' : item.Special_Notes__c,
                    item.RecordTypeId == rtQTY ? item.Qty_Ordered__c : item.Num_Qty_of_Pieces__c,
                    '',
                    0,
                    item.Quantity_Remaining__c,
                    item.Total_Length_in_Inches__c,
                    item.Weight_per_UM__c,
                    null
            ));
        }

        return resultLst;
    }

    @AuraEnabled
    public static WkOrder getWOInfo(String woId) {

        System.debug('getWOInfo');
        WkOrder result;
        System.debug(woId);
        if (String.isNotBlank(woId)) {
            List<WorkOrder__c> wo = [
                    SELECT Id, Name, RecordType.Name, Finished_Material_Location__c, Overall_Packaging_Instructions__c,Is_this_a_Trim_Work_Order__c,Pre_Step_Machine__c,
                            Total_Linear_Ft_used__c,Pre_Schedule_Bundle_Completed__c
                    FROM WorkOrder__c
                    WHERE Id = :woId
                    LIMIT 1
            ];
            if (wo.size() > 0) {
                Boolean isTwoStep = false;
                Boolean onStepTwo = false;
                if(wo[0].Pre_Step_Machine__c != null) {
                    isTwoStep = true;
                    onStepTwo = wo[0].Pre_Schedule_Bundle_Completed__c;

                }
                result = new WkOrder( woId,
                        wo[0].Name,
                        wo[0].Overall_Packaging_Instructions__c,
                        wo[0].RecordType.Name,
                        wo[0].Finished_Material_Location__c,
                        wo[0].Is_this_a_Trim_Work_Order__c,
                        isTwoStep,
                        onStepTwo,
                        getEmployeeList()
                );
            }
        }
        return result;
    }


    @AuraEnabled
    public static String getPackagingInstructions(String woIds){
        System.debug('getPackagingInstructions');
        System.debug(woIds);
        if (!String.isBlank(woIds) && woIds != null ){
            List<WorkOrder__c> wo = [
                    SELECT Id, Overall_Packaging_Instructions__c
                    FROM WorkOrder__c
                    WHERE Id =: woIds
                    LIMIT 1
            ];
            if (wo == null || wo.size() == 0 || wo[0].Overall_Packaging_Instructions__c == null ) {
                return null;
            }
            return (String)wo[0].Overall_Packaging_Instructions__c;
        }
        return null;
    }
    //coilsUsage

    @AuraEnabled
    public static List<UsageItem> getRelatedUsageItemsByWOId(String woId) {
        WkOrder WOInfo = getWOInfo(woId);
        System.debug(WOInfo);
        List<UsageItem> resultLst = new List<UsageItem>();
        List<Coil_Usage__c> relatedLineItems = new List<Coil_Usage__c>();
        if (!String.isBlank(woId) && woId != null) relatedLineItems = getUsageByOrderId(woId);

        if (relatedLineItems.size() > 0) {
            for (Coil_Usage__c item : relatedLineItems) {
                if(WOInfo.isTwoStep == true && WOInfo.onStepTwo == true){ 
                    resultLst.add(new UsageItem(
                            item.Coil_ID_Name__c,
                            item.Id,
                            item.Coil_ID__r.Name + ' - ' + item.Coil_Material_Description__c,
                            item.Linear_Feet_Used__c,
                            0,
                            item.Linear_Feet_Scrapped__c,
                            0,
                            item.Memo_re_Usage__c,
                            true,
                            false,
                            null,
                            new List<OrderLineItem>()
                    ));
                }
                else {
                    resultLst.add(new UsageItem(
                            item.Coil_ID_Name__c,
                            item.Id,
                            item.Coil_ID__r.Name + ' - ' + item.Coil_Material_Description__c,
                            0,
                            item.Linear_Feet_Used__c,
                            0,
                            item.Linear_Feet_Scrapped__c,
                            item.Memo_re_Usage__c,
                            false,
                            false,
                            null,
                            new List<OrderLineItem>()
                    ));
                }
            }
        }
        return resultLst;
    }

    @AuraEnabled
    public static List<SelOption> getPicklistValues(String objectName, String fieldName) {
        try {
            List<SelOption> toReturn = new List<SelOption>();
            List<Schema.PicklistEntry> ples = Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().get(fieldName).getDescribe().getPicklistValues();
            for (Schema.PicklistEntry ple : ples) { toReturn.add(new SelOption(ple));
            }
            return toReturn;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static SaveWorkOrderResponseWrapper saveCoilUsageScrapAndMemo( String coilUsageJson, String operator, String woId) {
        System.debug('saveCoilUsageScrapAndMemo--');
        System.debug(coilUsageJson);

        SaveWorkOrderResponseWrapper result = new SaveWorkOrderResponseWrapper(true, null, false, null);
        if(String.isNotBlank(coilUsageJson)) {
            coilUsageJson = '{"UsageItems":' + coilUsageJson + '}';
            System.debug(coilUsageJson);
            coilUsageJson = coilUsageJson.replaceAll('"LFscrap":""', '"LFscrap":0');
            coilUsageJson = coilUsageJson.replaceAll('"LFUsed":""', '"LFUsed":0');
            System.debug(coilUsageJson);

            OperatorsWorkOrderDetails.UsageItemList coilUsageList = (OperatorsWorkOrderDetails.UsageItemList) JSON.deserializeStrict(coilUsageJson, OperatorsWorkOrderDetails.UsageItemList.class);
            System.debug('coilUsageList parsed');
            System.debug(coilUsageList);

            List<Coil_Usage__c> coilsUsageToUpdate = new List<Coil_Usage__c>();
            List<Coil_Inventory__c> coilsInventoryToUpdate = new List<Coil_Inventory__c>();
            List<String> coilsNames = new List<String>();


            WorkOrder__c currentOrder = new WorkOrder__c();
            if (String.isNotBlank(woId)) {
                currentOrder = getWorkOrderById(woId);
                if (String.isBlank(currentOrder.Pre_Step_Machine__c)) {
                    //Need to create the bundle before the coil usage updates de WO, that way is not marking the WO as completed
                    // Create Bundle
                    System.debug('Create Bundle');
                    Bundle__c newBundle = new Bundle__c();
                    newBundle.WorkOrder__c = currentOrder.Id;
                    newBundle.Bundle_QA_Code_Size__c = '100x100';
                    newBundle.Order__c = currentOrder.Order_No_SF__c;
                    insert newBundle;
                    result.bundleId = newBundle.Id;
                    System.debug(result.bundleId);
                }
            }


            for (UsageItem coilUsage : coilUsageList.UsageItems) {

                if(coilUsage.used || coilUsage.LFUsed != 0) {
                    Coil_Usage__c coilUsageToUpdate = new Coil_Usage__c();
                    coilUsageToUpdate.Id = coilUsage.Useid;
                    coilUsageToUpdate.Employee_Name__c = operator;
                    coilUsageToUpdate.Linear_Feet_Scrapped__c = 0;
                    coilUsageToUpdate.Linear_Feet_Used__c = 0;
                    if (coilUsage.LFscrap != null && coilUsage.LFscrap != 0) {
                        coilUsageToUpdate.Linear_Feet_Scrapped__c = coilUsage.LFscrap + (coilUsage.prevLFscrap == null ? 0 : coilUsage.prevLFscrap) ;
                    }
                    System.debug('LF Used : ' + coilUsage.LFUsed);
                    if (coilUsage.LFUsed != null && coilUsage.LFUsed != 0) {
                        coilUsageToUpdate.Linear_Feet_Used__c = coilUsage.LFUsed + (coilUsage.prevLFUsed == null ? 0 : coilUsage.prevLFUsed) ;
                    }
                    coilUsageToUpdate.Memo_re_Usage__c = coilUsage.memo;
                    coilsUsageToUpdate.add(coilUsageToUpdate);

                    if (coilUsage.gone) {
                        coilsNames.add(coilUsage.coilName);
                    }
                }
            }

            System.debug(coilsUsageToUpdate);

            if(coilsUsageToUpdate.size()>0) {
                try {
                    List<Database.SaveResult> results = Database.update(coilsUsageToUpdate, true);
                    System.debug(results);

                    for (Database.SaveResult res : results) {
                        if (res.isSuccess()) {
                            //nothing yet
                        } else {
                            String error = '';
                            for (Database.Error err : res.getErrors()) {
                                if (error != '') {
                                    error += '\n';
                                }
                                error += '[' + err.getFields() + '] ' + err.getStatusCode() + ' : ' + err.getMessage();
                            }
                            result.error = result.error + error;
                        }
                    }

                } catch (Exception e) {
                    System.debug('exception');
                    System.debug(e);
                    result.success = false;
                    result.error = 'Error when updating Coils. Error: ' + e.getMessage() + '. Contact your SysAdmin';
                }
            }

            if(result.success && coilsNames.size()>0){
                List<Coil_Inventory__c> coilInventories = [SELECT Id, Coil_Used_Completely__c FROM Coil_Inventory__c
                WHERE Object_Name__c IN :coilsNames AND Coil_Used_Completely__c = FALSE];
                for( Coil_Inventory__c coilInventory: coilInventories){
                    coilInventory.Coil_Used_Completely__c = true;
                }

                try {
                    List<Database.SaveResult> results = Database.update(coilInventories, true);
                    System.debug(results);

                    for (Database.SaveResult res : results) {
                        if (res.isSuccess()) {
                            //nothing yet
                        } else {
                            String error = '';
                            for (Database.Error err : res.getErrors()) {
                                if (error != '') {
                                    error += '\n';
                                }
                                error += '[' + err.getFields() + '] ' + err.getStatusCode() + ' : ' + err.getMessage();
                            }
                            result.error = result.error + error;
                        }
                    }

                } catch (Exception e) {
                    System.debug('exception');
                    System.debug(e);
                    result.success = false;
                    result.error = 'Error when updating Coils Inventory. Error: ' + e.getMessage() + '. Contact your SysAdmin';
                }




            }

        }
        else {
            result.success = false;
            result.error = 'Coil is NULL. Contact your SysAdmin';
        }
        System.debug(result);
        return result;
    }

    @AuraEnabled
    public static SaveWorkOrderResponseWrapper saveCoilUsageLinearFeet(String coilUsageJson, String woId, String operator, String bundleId){
        System.debug('saveCoilUsageLinearFeet');
        System.debug(coilUsageJson);
        //Save ONE coil at the time.
        SaveWorkOrderResponseWrapper result = new SaveWorkOrderResponseWrapper(true, null, false, null);

        if(String.isNotBlank(coilUsageJson)) {
            WorkOrder__c currentOrder = new WorkOrder__c();
            if (!String.isBlank(woId)) {
                currentOrder = getWorkOrderById(woId);
            }

            if(String.isBlank(bundleId) || bundleId == null) {
                Bundle__c newBundle = new Bundle__c();
                newBundle.WorkOrder__c = currentOrder.Id;
                newBundle.Bundle_QA_Code_Size__c = '100x100';
                newBundle.Order__c = currentOrder.Order_No_SF__c;
                insert newBundle;
                result.bundleId = newBundle.Id;
            }

            coilUsageJson = coilUsageJson.replaceAll('"LFscrap":""', '"LFscrap":0');
            coilUsageJson = coilUsageJson.replaceAll('"LFUsed":""', '"LFUsed":0');
            System.debug(coilUsageJson);

            OperatorsWorkOrderDetails.UsageItem coilUsage = (OperatorsWorkOrderDetails.UsageItem)JSON.deserializeStrict(coilUsageJson,OperatorsWorkOrderDetails.UsageItem.class);
            System.debug('coilUsage parsed');
            System.debug(coilUsage);

            Coil_Usage__c cuUpdate = new Coil_Usage__c();
            cuUpdate.Id = coilUsage.Useid;
            cuUpdate.Employee_Name__c = operator;
            for(OrderLineItem oli: coilUsage.olis){
                if(oli.manufactured){
                    Decimal currentLinearFeet = (oli.quantityMade * (oli.totalInches/12) );
                    if(currentOrder.Is_this_a_Trim_Work_Order__c){
                        currentLinearFeet = 0;
                    }
                    else if(currentOrder.Half_LF_Needed_to_Produce__c){

                        cuUpdate.Linear_Feet_Used__c = (cuUpdate.Linear_Feet_Used__c == null? 0: cuUpdate.Linear_Feet_Used__c) + (currentLinearFeet/2);

                    }
                    else{
                        cuUpdate.Linear_Feet_Used__c = (cuUpdate.Linear_Feet_Used__c == null? 0: cuUpdate.Linear_Feet_Used__c) + currentLinearFeet ;
                    }

                }
            }
            System.debug(cuUpdate);

            if(cuUpdate.Linear_Feet_Used__c == null && currentOrder.Is_this_a_Trim_Work_Order__c != true) {
                cuUpdate.Linear_Feet_Used__c = 0;
            }
            else if(currentOrder.Is_this_a_Trim_Work_Order__c != true){
                cuUpdate.Linear_Feet_Used__c = Math.ceil(cuUpdate.Linear_Feet_Used__c);
            }

            if(coilUsage.prevLFUsed != null && currentOrder.Is_this_a_Trim_Work_Order__c != true) {
                cuUpdate.Linear_Feet_Used__c = cuUpdate.Linear_Feet_Used__c + coilUsage.prevLFUsed;
            }

            coilUsage.prevLFUsed = cuUpdate.Linear_Feet_Used__c;


            try {
                update cuUpdate;
                result.usageItem = coilUsage;
                System.debug('------------------------- coilUsage --------------------------');
                System.debug(coilUsage);
                System.debug('------------------------- HERE --------------------------');

                System.debug(result);
            }
            catch (Exception e){
                result.success = false;
                result.error = 'Error when updating Coil#'+coilUsage.Usename + '. Error: '+ e.getMessage() +'. Contact your SysAdmin';
            }
        }
        else {
            result.success = false;
            result.error = 'Coil is NULL. Contact your SysAdmin';
        }
        return result;
    }


    @AuraEnabled
    public static SaveWorkOrderResponseWrapper saveWorkOrderDetails(String coilUsageJson, String location, String woId,
            Boolean isNonManufactured, Boolean isOutsourced, Boolean trimCompletedWO,
            String bundleId) {
        System.debug('saveWorkOrderDetails');
        System.debug(coilUsageJson);
        System.debug(location);
        System.debug(woId);
        System.debug(isNonManufactured);
        System.debug(isOutsourced);
        System.debug(trimCompletedWO);
        System.debug(bundleId);


        SaveWorkOrderResponseWrapper result = new SaveWorkOrderResponseWrapper(true, null, false, null);
        try {
            WorkOrder__c currentOrder = new WorkOrder__c();
            if (!String.isBlank(woId))
                currentOrder = getWorkOrderById(woId);
            System.debug('currentOrder--0');
            System.debug(currentOrder);
            System.debug(trimCompletedWO);
            try {
                if (currentOrder != null) {
                    currentOrder.Finished_Material_Location__c = location;
                    /*if(currentOrder.Is_this_a_Trim_Work_Order__c && trimCompletedWO){
                        currentOrder.Status__c = 'Completed';
                        System.debug('currentOrder--');
                    }*/
                    if (currentOrder.Status__c != 'Completed') {
                        if (currentOrder.Bundles__c == null) {
                            currentOrder.Bundles__c = '1';
                        } else if (currentOrder.Bundles__c == 'Trim Pending . . .') {
                            currentOrder.Bundles__c = '1';
                        } else {
                            currentOrder.Bundles__c = String.valueOf(Integer.valueOf(currentOrder.Bundles__c) + 1);
                        }
                        update currentOrder;

                    }

                    if(String.isNotBlank(coilUsageJson)) {

                        coilUsageJson = coilUsageJson.replaceAll('"LFscrap":""', '"LFscrap":0');
                        coilUsageJson = coilUsageJson.replaceAll('"LFUsed":""', '"LFUsed":0');
                        System.debug(coilUsageJson);
                        OperatorsWorkOrderDetails.UsageItemList coilUsageList;
                        if(isNonManufactured || isOutsourced){
                            OperatorsWorkOrderDetails.UsageItem coilUsage = (OperatorsWorkOrderDetails.UsageItem)JSON.deserializeStrict(coilUsageJson,OperatorsWorkOrderDetails.UsageItem.class);
                            System.debug(coilUsage);
                            coilUsageList = new UsageItemList();
                            System.debug(coilUsageList);
                            coilUsageList.UsageItems = new List<OperatorsWorkOrderDetails.UsageItem>();
                            coilUsageList.UsageItems.add(coilUsage);
                        }
                        else{
                            coilUsageJson = '{"UsageItems":' + coilUsageJson + '}';
                            System.debug(coilUsageJson);
                            coilUsageList= (OperatorsWorkOrderDetails.UsageItemList) JSON.deserializeStrict(coilUsageJson, OperatorsWorkOrderDetails.UsageItemList.class);
                        }


                        System.debug('coilUsageList parsed');
                        System.debug(coilUsageList);

                        //For Manufactured WO  the bundle is created before the coil usage is updated
                        //For outsource the bundle is created when saving the workorder
                        Bundle__c newBundle = new Bundle__c();
                        if(String.isBlank(bundleId) || bundleId == null){
                            newBundle.WorkOrder__c = currentOrder.Id;
                            newBundle.Bundle_QA_Code_Size__c = '100x100';
                            newBundle.Order__c = currentOrder.Order_No_SF__c;
                            insert newBundle;
                            result.bundleId = newBundle.Id;
                        }
                        else {
                            newBundle.Id = bundleId;
                            newBundle.Finished_Bundle_Location__c = location;
                            update newBundle;
                            result.bundleId = bundleId;
                        }

                        /*System.debug('wo status 2--');
                        System.debug([SELECT Id, Status__c FROM WorkOrder__c WHERE Id = :woId]);*/

                        List<Usage_Detail__c> usageDetails = new List<Usage_Detail__c>();

                        Map<Id,Decimal> olisMade = new Map<Id,Decimal>();
                        for (UsageItem usageItem : coilUsageList.UsageItems) {
                            for( OrderLineItem oli: usageItem.olis) {
                                if (oli.manufactured && oli.quantityMade != null && oli.quantityMade != 0) {
                                    Decimal qty = olisMade.get(oli.id);
                                    qty = qty==null?oli.quantityMade : (qty + oli.quantityMade);
                                    olisMade.put(oli.id, qty);

                                    Usage_Detail__c usageDetail = new Usage_Detail__c();
                                    usageDetail.Coil_Usage__c = usageItem.Useid;
                                    usageDetail.Order_Line_Item__c = oli.id;
                                    usageDetail.Quantity__c = oli.quantityMade;
                                    usageDetails.add(usageDetail);
                                }
                            }
                        }
                        if(olisMade.size()>0) {
                            List<Bundle_Line_Item__c> bundleLineItems = new List<Bundle_Line_Item__c>();
                            for(Id oliID: olisMade.keySet()) {
                                Bundle_Line_Item__c newBLI = new Bundle_Line_Item__c();
                                newBLI.Bundle__c = newBundle.Id;
                                newBLI.Order_Line_Item__c = oliID;
                                newBLI.Quantity__c = Double.valueOf( olisMade.get(oliID));
                                bundleLineItems.add(newBLI);

                            }
                            insert bundleLineItems;

                            /*System.debug('wo status 3--');
                            System.debug([SELECT Id, Status__c FROM WorkOrder__c WHERE Id = :woId]);*/

                            for(Bundle_Line_Item__c bli: bundleLineItems ) {
                                for(Usage_Detail__c usageDetail: usageDetails){
                                    if(bli.Order_Line_Item__c == usageDetail.Order_Line_Item__c){
                                        usageDetail.Bundle_Line_Item__c = bli.Id;
                                        usageDetail.Bundle__c =  bli.Bundle__c;
                                    }
                                }
                            }

                            insert usageDetails;
                            /*System.debug('wo status 4--');
                            System.debug([SELECT Id, Status__c FROM WorkOrder__c WHERE Id = :woId]);*/


                        }
                        System.debug('currentOrder.RecordType.Name');
                        System.debug(currentOrder.RecordType.Name);
                        /*//TODO: REMOVE THIS AND EXECUTE IT WHEN THE FILE HAS BEEN UPLOADED
                        if(currentOrder.Is_this_a_Trim_Work_Order__c || (currentOrder.RecordType.Name == 'Outsourced' || currentOrder.RecordType.Name == 'Non-Manufactured')) {
                            UpdateWorkOrderStatus(woId);
                        }*/
                    }
                    else {
                        result.success = false;
                        result.error = 'Coil is NULL. Contact your SysAdmin';
                    }
                    currentOrder = [SELECT Status__c FROM WorkOrder__c WHERE Id = :currentOrder.Id];
                    result.redirect = currentOrder.Status__c == 'Completed';


                } else {
                    result.success = false;
                    result.error = 'No order provided';
                }
            } catch (Exception e) {
                result.success = false;
                result.error = e.getMessage() + '. Contact your SysAdmin';
            }
        } catch (Exception ex) {
            result.success = false;
            result.error = ex.getMessage() + '. Contact your SysAdmin';
        }
        System.debug(result);
        return result;
    }

    @AuraEnabled
    public static SaveWorkOrderResponseWrapper updatePreSchedule(String woId){
        System.debug('updatePreSchedule');
        System.debug(woId);
        SaveWorkOrderResponseWrapper result = new SaveWorkOrderResponseWrapper(true, null, false, null);
        try {
            WorkOrder__c currentOrder = new WorkOrder__c();
            if (!String.isBlank(woId)) {
                currentOrder = getWorkOrderById(woId);
                System.debug('currentOrder--');
                System.debug(currentOrder);

                if (currentOrder != null) {
                    currentOrder.Pre_Schedule_Bundle_Completed__c = true;
                    update currentOrder;
                }
                else {
                    result.success = false;
                    result.error = 'No order provided';
                }
            }
            else {
                result.success = false;
                result.error = 'No order provided';
            }
        }
        catch (Exception e) {
            result.success = false;
            result.error = e.getMessage() + '. Contact your SysAdmin';
        }
        System.debug(result);
        return result;
    }

    //it was moved to WorkOrderTriggerHandler
    /*public static void UpdateWorkOrderStatus(String workOrderId) {
        System.debug('UpdateWorkOrderStatus');
        System.debug(workOrderId);

        List<Order_Line_Item__c> olis = [select id, Num_Qty_of_Pieces__c,
        (SELECT id, Quantity__c
        from Bundle_Line_Items__r
        WHERE Bundle__r.WorkOrder__c = :workOrderId and Quantity__c>0)
        from Order_Line_Item__c
        WHERE Work_Order_Number__c = :workOrderId];
        System.debug(olis);
        if(olis.size()>0 ) {
            Boolean updateStatus = true;

            for (Order_Line_Item__c oli : olis) {
                Decimal qtySum = 0;
                if(oli.Bundle_Line_Items__r.size() == 0) {
                    updateStatus = false;
                    break;
                }
                for (Bundle_Line_Item__c bli : oli.Bundle_Line_Items__r) {
                    qtySum += bli.Quantity__c;
                }
                if(qtySum < oli.Num_Qty_of_Pieces__c) {
                    updateStatus = false;
                    break;
                }
            }

            if(updateStatus){
                WorkOrder__c wo = new WorkOrder__c();
                wo.Id = workOrderId;
                wo.Status__c = 'Completed';
                update wo;
            }
        }

    }*/


    private static WorkOrder__c getWorkOrderById(String woId) {
        return [
                SELECT Id, RecordType.Name, Total_Linear_Ft_used__c, Status__c, Finished_Material_Location__c, Order_No_SF__c,Bundles__c, Half_LF_Needed_to_Produce__c, Is_this_a_Trim_Work_Order__c,
                        Pre_Step_Machine__c
                FROM WorkOrder__c
                WHERE Id =: woId
                LIMIT 1
        ];
    }

    private static List<Order_Line_Item__c> getLineItemsByOrderId(String woId) {
        return [
                SELECT Id, Name,Quantity_Remaining__c, List_Sort_Order__c, Line_Item_Number__c, Order_Line_Description__c, Special_Notes__c, Qty_Ordered__c, Num_Qty_of_Pieces__c, Work_Order_Number__c, Total_Length_in_Inches__c,
                        Weight_per_UM__c, RecordTypeId
                FROM Order_Line_Item__c
                WHERE Work_Order_Number__c =: woId AND Quantity_Remaining__c > 0
                ORDER BY List_Sort_Order__c
        ];
    }

    public static List<Coil_Usage__c> getUsageByOrderId(String woId) {
        List<Coil_Usage__c> result = new List<Coil_Usage__c>();
        List<Coil_Usage__c> coilUsages = [SELECT Id, Name, Coil_ID__r.Name, Linear_Feet_Used__c, Linear_Feet_Scrapped__c, Memo_re_Usage__c, Coil_Material_Description__c,Coil_ID_Name__c
        FROM Coil_Usage__c
        WHERE Work_Order_No__c =: woId
        ORDER BY Coil_ID__r.Name,Name];

        List<String> coilNames = new List<String>();
        for(Coil_Usage__c coilUsage : coilUsages){
            coilNames.add(coilUsage.Coil_ID_Name__c);
        }

        if(coilNames.size()>0){
            Map<String, Coil_Inventory__c> coilInventories = new Map<String, Coil_Inventory__c>();
            for( Coil_Inventory__c coilInventory: [ SELECT Object_Name__c, Id, Coil_Used_Completely__c FROM Coil_Inventory__c
            WHERE Object_Name__c  IN : coilNames AND Coil_Used_Completely__c = TRUE
            ORDER BY Object_Name__c]){
                coilInventories.put(coilInventory.Object_Name__c,coilInventory);
            }

            for(Coil_Usage__c coilUsage : coilUsages){
                Coil_Inventory__c coilInventory = coilInventories.get(coilUsage.Coil_ID_Name__c);
                if(coilInventory == null)
                    result.add(coilUsage);
            }

        }

        return result;
    }

    private void LoadData() {
        if(Limits.getQueries() > 99){  ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Saved, please refresh the page to display updated information.'));
        } else {
            // Query Work Order
            String query = 'SELECT Id, Acknowledge_Packaging_Instructions__c, Needed_Coil_Name__c, Product_Name__c,Work_Order_Total_Linear_Ft__c, Operator_Printed__c' +
                    ', Product_to_Manufacture__r.Product_Catalog_Name__c, Number_of_Coil_Usage__c, Is_this_a_Trim_Work_Order__c' +
                    ', Product_to_Manufacture__r.Product_Catalog_Name__r.Raw_Material_Assigned__c,Product_Name__r.Family, Machine__c, Pre_Step_Machine__c, QC_Form_Uploaded__c' +
                    ', Product_is_Punched__c';

            Set<String> usedFields = new Set<String> { 'Id', 'Needed_Coil_Name__c', 'Work_Order_Total_Linear_Ft__c', 'Operator_Printed__c' };
            for (Schema.FieldSetMember fsm : SObjectType.WorkOrder__c.fieldSets.Operators_Detail_View.getFields()) {
                if (!usedFields.contains(fsm.getFieldPath())) {
                    query += ', ' + fsm.getFieldPath();
                    usedFields.add(fsm.getFieldPath());
                }
            }
            for (Schema.FieldSetMember fsm : SObjectType.WorkOrder__c.fieldSets.Operators_Editable_Fields.getFields()) {
                if (!usedFields.contains(fsm.getFieldPath())) {
                    query += ', ' + fsm.getFieldPath();
                    usedFields.add(fsm.getFieldPath());
                }
            }
            query += ' FROM WorkOrder__c WHERE Id = :woId';

            wo = Database.query(query);

            CheckQCUploadButtonVisibility(wo);

            // Query Line Items
            String query2 = 'SELECT Id';

            for (Schema.FieldSetMember fsm : SObjectType.Order_Line_Item__c.fieldSets.Operators_List_View.getFields()) {
                if (fsm.getFieldPath() != 'Id') {
                    query2 += ', ' + fsm.getFieldPath();
                }
            }
            query2 += ' FROM Order_Line_Item__c WHERE Work_Order_Number__c = :woId AND Quantity_Remaining__c != 0 ORDER BY List_Sort_Order__c';

            lineItems = Database.query(query2);
            if(Limits.getQueries() > 99){

            }else{
                LoadAvailableCoils();
                if(Limits.getQueries() > 99){  ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Saved, please refresh the page to display updated information.'));
                }
                else{
                    LoadCoilUsages();
                    if(Limits.getQueries() > 99){  ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Saved, please refresh the page to display updated information.'));
                    }
                    else{
                        EvaluateCanPrint();
                        if(Limits.getQueries() > 99){  ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Saved, please refresh the page to display updated information.'));
                        }
                        else{
                            EvaluateCanAddCoils();
                            if(Limits.getQueries() > 99){  ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Saved, please refresh the page to display updated information.'));
                            }
                            else{
                                CheckCompletedButtomAvailability();
                                EvaluateCanUploadQCForm();
                            }
                        }
                    }
                }

            }
        }

    }

    private void EvaluateCanAddCoils() {
        canAddCoils = true;
        Decimal totalUsage = 0;
        Set<String> statuses = new Set<String> { 'New', 'In Progress', 'Ready to Review', 'Further Review Required'};
        if (!statuses.contains(wo.Status__c) ) {
            canAddCoils = false;
            cannotAddCoilsMessage = 'Cannot add coils: Invalid work order status.'; return;
        }
        return;
    }
    private void EvaluateCanPrint() {
        canPrint = true;
        Decimal totalUsage = 0;
        Set<String> statuses = new Set<String> { 'New', 'In Progress', 'Ready to Review', 'Further Review Required'};
        if(usr == null)
            usr = [SELECT Override_Operator_Print_Lock__c FROM User WHERE Id = :UserInfo.getUserId()];
        if (usr.Override_Operator_Print_Lock__c == true) { return;
        }


        if (!statuses.contains(wo.Status__c) ) {
            canPrint = false;
            cannotPrintMessage = 'Cannot print: Invalid work order status.';
            return;
        }
        if (wo.Operator_Printed__c == true) {
            canPrint = false;
            cannotPrintMessage = 'Cannot print: This work order was already printed';
            return;
        }

        Boolean isScrap = false;
        for (CoilUsageWrapper cuw : usages) {
            if (cuw.remaining != null) {  totalUsage += cuw.remaining;
            }
            if (coilsMap.containsKey(cuw.usage.Coil_ID__c)) {
                if (coilsMap.get(cuw.usage.Coil_ID__c).Material_Name__r.Name == SCRAP_COIL_MATERIAL_NAME) {
                    isScrap = true;
                }
            }
        }

        if (isScrap) {   return;
        }


        if(wo.Is_this_a_Trim_Work_Order__c && totalUsage>0){
            canPrint = true;
            return;
        }
        /*
        if (totalUsage < wo.Work_Order_Total_Linear_Ft__c) {
            canPrint = false;
            cannotPrintMessage = 'Cannot print: Total coil usage smaller than "Work Order Qty Ordered"';
            return;
        }
        */



    }
    public void EvaluateCanUploadQCForm() {
        if((wo.Machine__c == 'Purlin Mill' || wo.Pre_Step_Machine__c == 'Purlin Mill') && wo.Product_is_Punched__c && wo.QC_Form_Uploaded__c){
            showDisabledQCFormUpload = true;
            cannotUploadQCFormMessage = 'QC Form already uploaded'; return;
        } else {
            showDisabledQCFormUpload = false;
        }

    }

    public void CheckCompletedButtomAvailability() {
        Boolean result = false;
        WorkOrder__c currentWo = [
                SELECT Id, IsMachineSettled__c, IsPackagingInstructions__c, Bundles__c, (
                        SELECT Id, IsScanned__c, IsBundleScanned__c
                        FROM Coil_Usages__r
                )
                FROM WorkOrder__c
                WHERE Id = :woId
        ];
        if(currentWo.IsMachineSettled__c && currentWo.IsPackagingInstructions__c ) {
            for(Coil_Usage__c coil : currentWo.Coil_Usages__r) { if(coil.IsScanned__c) result = true;
            }
        }

        // isBundleAvailable = result;
        isBundleAvailable = true;
    }

    public void CheckQCUploadButtonVisibility(WorkOrder__c workOrder) {
        if(workOrder != null && workOrder.Id != null && (workOrder.Machine__c == 'Purlin Mill' || workOrder.Pre_Step_Machine__c == 'Purlin Mill') && workOrder.Product_is_Punched__c && !workOrder.QC_Form_Uploaded__c) {
            showEnabledQCFormUpload = true;
        } else {
            showEnabledQCFormUpload = false;
        }
    }

    private void LoadAvailableCoils() {

        coilOptions = new List<Coil_Inventory__c>();
        coilsMap = new Map<Id, Coil_Inventory__c>();

        Set<Id> matIds = new Set<Id>();
        Set<Id> matCoilReqIds = new Set<Id>();
        if(wo.Product_Name__r.Family == 'TRIM/FLASHING'){
            for (Material__c mat : [SELECT Id FROM Material__c WHERE Name = :SCRAP_COIL_MATERIAL_NAME]) {
                matIds.add(mat.Id);
            }
        }
        if(wo.Is_this_a_Trim_Work_Order__c == true){
            if (wo.Needed_Coil_Name__c != null  ) {  matIds.add(wo.Needed_Coil_Name__c);
            }

            if (wo.Needed_Coil_Name__c != null && wo.Product_Name__c != null) {
                for (Coil_Requirement__c cReq : [SELECT Id, valMaterialID__c FROM Coil_Requirement__c WHERE vProductID__c = :wo.Product_Name__c AND valMaterialID__c NOT IN : matIds]) {
                    matCoilReqIds.add(cReq.valMaterialID__c);
                }
            }

        }
        else{

            if (wo.Product_to_Manufacture__r != null && wo.Product_to_Manufacture__r.Product_Catalog_Name__r != null ) {
                matIds.add(wo.Product_to_Manufacture__r.Product_Catalog_Name__r.Raw_Material_Assigned__c);
            }

            if (wo.Product_to_Manufacture__r != null && wo.Product_to_Manufacture__r.Product_Catalog_Name__c != null) {
                for (Coil_Requirement__c cReq : [SELECT Id, valMaterialID__c FROM Coil_Requirement__c
                WHERE vProductID__c = :wo.Product_to_Manufacture__r.Product_Catalog_Name__c
                AND valMaterialID__c NOT IN : matIds]) {

                    matCoilReqIds.add(cReq.valMaterialID__c);
                }
            }
        }

        if (matIds.size() > 0) {
            for (Coil_Inventory__c cReq : [SELECT Id, Name, Material_Description__c,Total_Linear_Ft_Remaining__c, Material_Name__r.Name, Estimated_Cost_per_LF__c
            FROM Coil_Inventory__c
            WHERE Material_Name__c IN :matIds
            AND Coil_Used_Completely__c != TRUE
            AND (Material_Name__r.Name = :SCRAP_COIL_MATERIAL_NAME OR Total_Linear_Ft_Remaining__c > :Decimal.valueOf(Label.Coil_Used_Completely_Threshold_Query))
            ORDER BY Estimated_Cost_per_LF__c DESC]) {
                coilOptions.add(cReq);  coilsMap.put(cReq.Id, cReq);
            }
        }
        if (matCoilReqIds.size() > 0) {
            for (Coil_Inventory__c cReq : [SELECT Id, Name, Material_Description__c,Total_Linear_Ft_Remaining__c, Material_Name__r.Name, Estimated_Cost_per_LF__c
            FROM Coil_Inventory__c
            WHERE Material_Name__c IN :matCoilReqIds
            AND Coil_Used_Completely__c != TRUE
            AND (Material_Name__r.Name = :SCRAP_COIL_MATERIAL_NAME OR Total_Linear_Ft_Remaining__c > :Decimal.valueOf(Label.Coil_Used_Completely_Threshold_Query))
            ORDER BY Estimated_Cost_per_LF__c DESC]) {
                coilOptions.add(cReq);
                coilsMap.put(cReq.Id, cReq);
            }
        }
    }

    private void LoadCoilUsages() {

        String query = 'SELECT Id';
        for (Schema.FieldSetMember fsm : SObjectType.Coil_Usage__c.fieldSets.Operators_List_View.getFields()) {
            if (fsm.getFieldPath() != 'Id') {
                query += ', ' + fsm.getFieldPath();
            }
        }
        query += ' FROM Coil_Usage__c WHERE Work_Order_No__c = :woId';

        usages = new List<CoilUsageWrapper>();

        for (Coil_Usage__c usage : Database.query(query)) {
            usages.add(new CoilUsageWrapper(usage));
        }

        SetRemaining();
    }

    private void SetRemaining() {

        for (CoilUsageWrapper cuw : usages) {

            if (cuw.usage.Coil_ID__c != null && ((String)cuw.usage.Coil_ID__c).trim() != '') {
                if (coilsMap.containsKey(cuw.usage.Coil_ID__c)) {
                    cuw.remaining = coilsMap.get(cuw.usage.Coil_ID__c).Total_Linear_Ft_Remaining__c;
                    cuw.isScrap = coilsMap.get(cuw.usage.Coil_ID__c).Material_Name__r.Name == SCRAP_COIL_MATERIAL_NAME;
                    cuw.coilDesc = coilsMap.get(cuw.usage.Coil_ID__c).Material_Description__c;

                }
            }
        }
    }

    public void AddCoilUsage() {

        //decimal totalLength = 0;
        //for (Order_Line_Item__c lineItem : lineItems) {
        //    totalLength += (lineItem.Total_Length_in_Inches__c == null ? 0 : lineItem.Total_Length_in_Inches__c) *
        //                   (lineItem.Num_Qty_of_Pieces__c == null ? 0 : lineItem.Num_Qty_of_Pieces__c);
        //}

        //usages = new List<CoilUsageWrapper>();
        Integer coilIndex = 0;
        //while (totalLength > 0 && coilIndex < coilOptions.size()) {
        String coilIdToAdd = '';
        for(Coil_Inventory__c coilOption :coilOptions){
            Boolean found = false;
            for(CoilUsageWrapper useage :usages){
                if(coilOption.Id == useage.usage.Coil_ID__c){
                    found = true;
                }
            }
            if(found == false){
                coilIdToAdd = coilOption.Id;
                break;
            }
        }
        Coil_Usage__c newUsage = new Coil_Usage__c();
        newUsage.Work_Order_No__c = woId;
        newUsage.Coil_ID__c = coilIdToAdd; //coilOptions[0].Id
        newUsage.Date_of_Use__c = Date.today();
        insert newUsage;
        usages.add(new CoilUsageWrapper(newUsage));

        //totalLength -= coilOptions[coilIndex].Total_Linear_Ft_Remaining__c * 12;
        //coilIndex++;
        //}
    }

    public void RemoveCoilUsage() {
        String guid = ApexPages.currentPage().getParameters().get('guid');

        for (Integer i = 0; i < usages.size(); i++) {
            if (usages[i].guid == guid) {
                if (usages[i].usage.Id != null) { if (usagesToDelete == null) { usagesToDelete = new List<Coil_Usage__c>();
                }
                    usagesToDelete.add(usages[i].usage);
                }
                usages.remove(i);
                return;
            }
        }
    }

    public void CoilIdChanged() {
        SetRemaining();
    }

    public void SaveCoilUsages() {
        Boolean hasError = false;
        Decimal totalLinearFeetUsed = 0;
        Set<Id> coilInvIds = new Set<Id>();
        for (CoilUsageWrapper cuw : usages) {
            if (coilInvIds.contains(cuw.usage.Coil_ID__c)) {
                hasError = true;
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'A coil cannot be selected more than once'));
            }
            if (cuw.usage.Linear_Feet_Used__c < 0) {
                hasError = true;
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'A coil cannot have a negative coil usage'));
            }
            totalLinearFeetUsed += cuw.usage.Linear_Feet_Used__c == null  ? 0 : cuw.usage.Linear_Feet_Used__c;
            if (totalLinearFeetUsed > wo.Work_Order_Total_Linear_Ft__c  && !wo.Is_this_a_Trim_Work_Order__c) {
                hasError = true;
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Coil usage total cannot be more than work order quantity'));
            }
            coilInvIds.add(cuw.usage.Coil_ID__c);
        }

        if (!hasError) {
            Savepoint sp = Database.setSavepoint();
            List<Coil_Usage__c> cuToInsert = new List<Coil_Usage__c>();
            List<Coil_Usage__c> cuToUpdate = new List<Coil_Usage__c>();
            try {
                Decimal totalUsage = 0;
                Decimal count = 0;
                for (CoilUsageWrapper cuw : usages) {
                    if (cuw.usage.Id == null){
                        cuw.usage.Linear_Feet_Used__c = cuw.usage.Linear_Feet_Used__c == null  ? 0 : cuw.usage.Linear_Feet_Used__c;
                        cuToInsert.add(cuw.usage);
                    }
                    else {
                        cuw.usage.Linear_Feet_Used__c = cuw.usage.Linear_Feet_Used__c == null  ? 0 : cuw.usage.Linear_Feet_Used__c;
                        cuToUpdate.add(cuw.usage);
                    }
                    totalUsage += cuw.usage.Linear_Feet_Used__c;
                    count++;
                }

                if (usagesToDelete != null && usagesToDelete.size() > 0) {
                    delete usagesToDelete;
                    usagesToDelete = new List<Coil_Usage__c>();
                }

                if (cuToUpdate.size() > 0) {
                    upsert cuToUpdate;
                }
                if (cuToInsert.size() > 0) {
                    insert cuToInsert;
                }

                Set<String> statuses = new Set<String> { 'New', 'In Progress', 'Ready to Review', 'Further Review Required'};

                if (statuses.contains(wo.Status__c) ) {
                    if(count==0){
                        wo.Number_of_Coil_Usage__c = count;
                        wo.Status__c = 'New';
                    }
                    if(count>0){
                        wo.Number_of_Coil_Usage__c = count;
                        wo.Status__c = 'In Progress';
                    }
                    if (totalUsage == wo.Work_Order_Total_Linear_Ft__c && wo.Bundles__c != null && wo.Finished_Material_Location__c != null) {
                        wo.Status__c = 'Completed';
                    }
                    /*
                    if(wo.Is_this_a_Trim_Work_Order__c && totalUsage >0 && wo.Bundles__c != Null && wo.Finished_Material_Location__c != null){
                        wo.Status__c = 'Completed';
                    }*/
                }
                // wo.Operator_Printed__c = false;

                update wo;

                // Check for below Label.Coil_Used_Completely_Threshold feet remaining and mark as used
                List<Coil_Inventory__c> tempInvs = [SELECT Id, Total_Linear_Ft_Remaining__c, Material_Name__r.Name FROM Coil_Inventory__c WHERE Id IN :coilsMap.keySet()];
                List<Coil_Inventory__c> tempInvsToUpdate = new List<Coil_Inventory__c>();
                for (Coil_Inventory__c tempInv : tempInvs) {
                    if (tempInv.Material_Name__r.Name != SCRAP_COIL_MATERIAL_NAME) {
                        if (tempInv.Total_Linear_Ft_Remaining__c < Decimal.valueOf(Label.Coil_Used_Completely_Threshold)) {
                            Database.rollback(sp);
                            for (Coil_Usage__c usg : cuToInsert) { // Reset the Ids in case the DB rolled back
                                usg.Id = null;
                            }
                            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Coil inventory cannot fall below ' + Label.Coil_Used_Completely_Threshold + ' linear feet'));
                            return;
                        }
                        if (tempInv.Total_Linear_Ft_Remaining__c <= 25) {
                            tempInv.Coil_Used_Completely__c = true;
                            tempInvsToUpdate.add(tempInv);
                        }
                    }
                }
                if (tempInvsToUpdate.size() > 0) {
                    update tempInvsToUpdate;
                }

                LoadData();

                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.INFO, 'Records successfully saved'));
                if(wo.Acknowledge_Packaging_Instructions__c)
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING, wo.Overall_Packaging_Instructions__c));

            } catch (Exception ex) {  Database.rollback(sp);
                for (Coil_Usage__c usg : cuToInsert) { // Reset the Ids in case the DB rolled back
                    usg.Id = null;
                }
                ApexPages.addMessages(ex);
            }
        }
    }

    private static List<SelOption> getEmployeeList() {
        return getPicklistValues('Coil_usage__c', 'Employee_Name__c');
    }

    public PageReference GoToPrint() {

        update new WorkOrder__c(Id = wo.Id, Operator_Printed__c = true);

        PageReference pr = Page.PDFGeneratorPage;
        pr.getParameters().put('id', wo.Id);
        LoadData();
        return pr;
    }

    public PageReference GoToBundleComponent() {

        PageReference retURL = new PageReference(Label.LightningBaseURL	 + '/lightning/n/Bundle_Creation');
        retURL.setRedirect(true);
        return retURL;
    }
    public PageReference PrintAvailCoils() {
        PageReference pr = Page.OperatorsPrintAvailCoils;
        pr.getParameters().put('id', wo.Id);
        return pr;
    }

    public class WkOrder {
        @AuraEnabled public String id {get;set;}
        @AuraEnabled public String name {get;set;}
        @AuraEnabled public String instructions {get;set;}
        @AuraEnabled public String recordTypeName {get;set;}
        @AuraEnabled public String location {get;set;}
        @AuraEnabled public Boolean isTrim {get;set;}
        @AuraEnabled public Boolean isTwoStep {get;set;}
        @AuraEnabled public Boolean onStepTwo {get;set;}
        @AuraEnabled public List<SelOption> employeeList {get;set;}
        @AuraEnabled public Boolean isNonManufactured {get{ return recordTypeName == 'Non-Manufactured';} set;}
        @AuraEnabled public Boolean isOutsourced {get{ return recordTypeName == 'Outsourced';} set;}
        public WkOrder(
                String id,
                String name,
                String instruction,
                String rtName,
                String location,
                Boolean isTrim,
                Boolean isTwoStep,
                Boolean onStepTwo,
                List<SelOption> empList
        ) {
            this.id = id;
            this.name = name;
            this.instructions = instruction;
            this.recordTypeName = rtName;
            this.location = location;
            this.isTrim = isTrim;
            this.isTwoStep = isTwoStep;
            this.onStepTwo = onStepTwo;
            this.employeeList = empList;
        }
    }

    public class CoilUsageWrapper {
        public String guid { get; set; }
        public Coil_Usage__c usage { get; set; }
        public Decimal remaining { get; set; }
        public String coilDesc { get; set; }
        public Boolean isScrap { get; set; }

        public CoilUsageWrapper(Coil_Usage__c usage) {
            this.guid = GuidUtil.NewGuid();
            this.usage = usage;
            this.isScrap = false;
        }
    }

    public class OrderLineItem {
        @AuraEnabled public String id {get;set;}
        @AuraEnabled public String name {get;set;}
        @AuraEnabled public String description {get;set;}
        @AuraEnabled public String specialNote {get;set;}
        @AuraEnabled public Decimal numOfPieces {get;set;}
        @AuraEnabled public String scrap {get;set;}
        @AuraEnabled public Decimal quantityMade {get;set;}
        @AuraEnabled public Decimal quantityRemaining {get;set;}
        @AuraEnabled public Decimal totalInches {get;set;}
        @AuraEnabled public Decimal umWeight {get;set;}
        @AuraEnabled public Boolean manufactured {get;set;}
        @AuraEnabled public Integer position {get;set;}
        @AuraEnabled public Boolean show {get;set;}
        @AuraEnabled public List<UsageItem> coilUsages {get;set;}


        public OrderLineItem() {
            this.id = null;
            this.name = null;
            this.description = null;
            this.specialNote = null;
            this.numOfPieces = null;
            this.scrap = null;
            this.quantityMade = null;
            this.quantityRemaining = null;
            this.totalInches = null;
            this.umWeight = 0;
            this.manufactured = false;
            this.coilUsages = null;
        }

        public OrderLineItem(
                String id,
                String name,
                String description,
                String specialNote,
                Decimal numOfPieces,
                String scrap,
                Decimal quantityMade,
                Decimal quantityRemaining,
                Decimal totalInches,
                Decimal umWeight,
                List<UsageItem> coilUsages
        ) {
            this.id = id;
            this.name = name;
            this.description = description;
            this.specialNote = specialNote;
            this.numOfPieces = numOfPieces == null ? 0 : numOfPieces;
            this.scrap = scrap;
            this.quantityMade = quantityMade;
            this.quantityRemaining = quantityRemaining==null ? 0 : quantityRemaining;
            this.totalInches = totalInches == null ? 0 : totalInches;
            this.umWeight = umWeight;
            this.manufactured = false;
            this.coilUsages = coilUsages;
            this.show=true;
        }
    }
    public class UsageItemList {
        @AuraEnabled public List<UsageItem> UsageItems {get;set;}
    }
    public class UsageItem {
        @AuraEnabled public String coilName {get;set;}
        @AuraEnabled public String Useid {get;set;}
        @AuraEnabled public String Usename {get;set;}
        @AuraEnabled public String coilIDConfirm {get;set;}
        @AuraEnabled public Decimal LFUsed {get;set;}
        @AuraEnabled public Decimal LFscrap {get;set;}
        @AuraEnabled public String memo {get;set;}
        @AuraEnabled public Decimal prevLFUsed {get;set;}
        @AuraEnabled public Decimal prevLFscrap {get;set;}
        @AuraEnabled public Boolean used {get;set;}
        @AuraEnabled public Boolean gone {get;set;}
        @AuraEnabled public String qty {get;set;}
        @AuraEnabled public Integer position {get;set;}
        @AuraEnabled public List<OrderLineItem> olis {get;set;}

        public UsageItem(
                String name,
                String Useid,
                String Usename,
                Decimal LFUsed,
                Decimal LFPreviousUsed,
                Decimal LFscrap,
                Decimal LFPreviousScrap,
                String memo,
                Boolean used,
                Boolean gone,
                String qty,
                List<OrderLineItem> olis
        ) {
            this.coilName = name;
            this.Useid = Useid;
            this.Usename = Usename;
            this.LFUsed = LFUsed == null ? 0 : LFUsed;
            this.prevLFUsed = LFPreviousUsed == null ? 0 : LFPreviousUsed;
            this.LFscrap = LFscrap == null ? 0 : LFscrap;
            this.prevLFscrap = LFPreviousScrap == null ? 0 : LFPreviousScrap;
            this.memo = memo == null ? '' : memo;
            this.used = used;
            this.gone = gone;
            this.qty = qty;
            this.olis = olis;
            this.coilIDConfirm = '';
        }
    }

    public class SelOption {
        @AuraEnabled
        public String value { get; set; }
        @AuraEnabled
        public String label { get; set; }

        public SelOption(Schema.PicklistEntry ple) {
            value = ple.getValue();
            label = ple.getLabel();
        }

        public SelOption(String value, String label) {
            this.value = value;
            this.label = label;
        }
    }

    public class SaveWorkOrderResponseWrapper {
        @AuraEnabled
        public Boolean success { get; set; }
        @AuraEnabled
        public String error { get; set; }
        @AuraEnabled
        public Boolean redirect { get; set; }
        @AuraEnabled
        public Id bundleId { get; set; }
        @AuraEnabled
        public UsageItem usageItem { get; set; }

        public SaveWorkOrderResponseWrapper(Boolean success, String error) {
            this.success = success;
            this.error = error;
            this.redirect = false;
        }

        public SaveWorkOrderResponseWrapper(Boolean success, String error, Boolean redirect, Id bundleId) {
            this.success = success;
            this.error = error;
            this.redirect = redirect;
            this.bundleId = bundleId;
        }

        public SaveWorkOrderResponseWrapper(Boolean success, String error, Boolean redirect, Id bundleId, Boolean test) {
            this.success = success;
            this.error = error;
            this.redirect = redirect;
            this.bundleId = bundleId;
        }

        public SaveWorkOrderResponseWrapper(Boolean success, String error, Boolean redirect, Id bundleId, Integer test) {
            this.success = success;
            this.error = error;
            this.redirect = redirect;
            this.bundleId = bundleId;
        }

        public SaveWorkOrderResponseWrapper(Boolean success, String error, Boolean redirect, Id bundleId, String test) {
            this.success = success;
            this.error = error;
            this.redirect = redirect;
            this.bundleId = bundleId;
        }

        public SaveWorkOrderResponseWrapper(Boolean success ) {
            this.success = success;
        }
    }

}