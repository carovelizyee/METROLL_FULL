public class CoilInventoryTriggerHandler {
    
    public static Boolean runOnce = false;
    private static final ID StockKeeping = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Stock Keeping').getRecordTypeId();
    private static final ID Manufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
    private static final ID NonManufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Non-Manufactured').getRecordTypeId();
    private static final ID Outsourced = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Outsourced').getRecordTypeId();
    public static void AfterInsert(Map<Id, Coil_Inventory__c> newMap,Map<Id,Coil_Inventory__c> oldMap){
        if(!runOnce && !WorkOrderTriggerHandler.runOnce){
            Set<Id> productIds = new Set<Id>();
            Set<Id> materialIds = new Set<Id>();
            Map<Id,Decimal> LFAvailable = new Map<Id, Decimal>();
            Map<Id,Id> matAndCI = new Map<Id,Id>();
            for(Coil_Inventory__c CI : newMap.Values()){
                materialIds.add(CI.Material_Name__c);
                matAndCI.put(CI.Material_Name__c,CI.Id);
                for(Coil_Requirement__c cr : CI.Material_Name__r.Coil_Requirements__r){
                    productIds.add(cr.vProductID__c);
                    matAndCI.put(cr.vProductID__c,CI.Id);
                }
            }
            List<WorkOrder__c> updateWorkOrders = new List<WorkOrder__c>();
            Map<Id,WorkOrder__c> updateWorkOrderFromInvHold = new Map<Id,WorkOrder__c>([SELECT id, name,Needed_Coil_Name__c,Number_of_Coil_Usage__c,Total_LF_Raw_Mat_Coil_Require__c, Customer_Account__c,Accounting_Standing__c,
                                                                                        Net_Qty_Remaining__c,status__c,Override_Status_On_Hol__c,Work_Order_Total_Linear_Ft__c,
                                                                                        RecordTypeId,Bundles__c,UpdateStatusOnInsert__c,Finished_Material_Location__c,Is_this_a_Trim_Work_Order__c,
                                                                                        Product_Name__r.Total_LF_Available__c,Product_to_Manufacture__r.Product_Catalog_Name__r.Total_LF_Available__c
                                                                                        FROM WorkOrder__c
                                                                                        WHERE (Needed_Coil_Name__c IN: materialIds OR Product_Name__c IN: productIds)
                                                                                        AND Status__c = 'Inventory Hold']);
            
            
            
            for(WorkOrder__c WO : updateWorkOrderFromInvHold.Values()){
                Id MatOrProduct = matAndCI.keyset().Contains(wo.Needed_Coil_Name__c) ? matAndCI.get(wo.Needed_Coil_Name__c) : matAndCI.get(wo.Product_Name__c);
                Coil_Inventory__c CI = newMap.get(MatOrProduct);
                
                Boolean notNew = false;
                String currentStatus = wo.Status__c;
                Decimal WOLFRemaining = WO.Net_Qty_Remaining__c != null ? WO.Net_Qty_Remaining__c : 0;
                Decimal MetrolLFRemaining = 0;
                ID ProductBeingProduced = null;
                Decimal LFAvailableForProduct = 0;
                if(WO.Product_Name__r != null){
                    MetrolLFRemaining = WO.Product_Name__r.Total_LF_Available__c != null ? WO.Product_Name__r.Total_LF_Available__c+ci.Estimated_Linear_Ft__c : ci.Estimated_Linear_Ft__c;
                    ProductBeingProduced = wo.Product_Name__c;
                }
                else if(wo.Product_to_Manufacture__r != null && wo.Product_to_Manufacture__r.Product_Catalog_Name__r != null){
                    MetrolLFRemaining = wo.Product_to_Manufacture__r.Product_Catalog_Name__r.Total_LF_Available__c != null ? WO.Product_to_Manufacture__r.Product_Catalog_Name__r.Total_LF_Available__c+ci.Estimated_Linear_Ft__c : ci.Estimated_Linear_Ft__c;                
                	ProductBeingProduced = wo.Product_to_Manufacture__r.Product_Catalog_Name__c;
                }
                wo.Total_LF_Raw_Mat_Coil_Require__c = MetrolLFRemaining;
                if(LFAvailable.keyset().Contains(ProductBeingProduced)){
                    LFAvailableForProduct = LFAvailable.get(ProductBeingProduced);
                    LFAvailable.put(ProductBeingProduced,LFAvailableForProduct-WOLFRemaining);
                }
                else{
                    LFAvailableForProduct = MetrolLFRemaining;
                    LFAvailable.put(ProductBeingProduced,MetrolLFRemaining-WOLFRemaining);
                }
                
                if(currentStatus != 'Approval Hold' && currentStatus != 'Production Hold' && currentStatus != 'Completed' && currentStatus != 'Cancelled'){
                    if(WO.Override_Status_On_Hol__c == false && (WO.Product_Name__r != null || wo.Product_to_Manufacture__r != null)){
                        if(wo.Is_this_a_Trim_Work_Order__c == false && 0 > LFAvailableForProduct){
                            WO.Status__c = 'Inventory Hold';
                            notNew = true;
                        }
                    }
                    if(wo.Is_this_a_Trim_Work_Order__c == true && WOLFRemaining < wo.Work_Order_Total_Linear_Ft__c && wo.Bundles__c != null ){
                        WO.Status__c = 'Completed';
                        notNew = true;
                    }
                    if(WOLFRemaining <=0 && (wo.RecordTypeId == Manufactured || wo.RecordTypeId == StockKeeping) && wo.Bundles__c != null ){
                        WO.Status__c = 'Completed';
                        notNew = true;
                    }
                    if(wo.Number_of_Coil_Usage__c > 0  && WO.Status__c != 'Completed' && !notNew
                       && WO.Override_Status_On_Hol__c == false && wo.RecordTypeId != Outsourced && wo.RecordTypeId != NonManufactured){
                           WO.Status__c = 'In Progress';
                           notNew = true;
                       }
                }
                if(notNew == false && WO.Override_Status_On_Hol__c == false){
                    WO.Status__c = 'New';
                }
                wo.UpdateStatusOnInsert__c = true;
                System.debug(wo.Status__c + ' Materialtriggerhandler setting '+ wo.Name);
                updateWorkOrders.add(wo);
            }
            
            if(updateWorkOrders.size()>0){
                runOnce = true;
                WorkOrderTriggerHandler.runOnce = true;
                update updateWorkOrders;
            }
        }
    }
    public static void AfterUpdate(List<Coil_Inventory__c> coilInventories, Map<Id, Coil_Inventory__c> oldCoilInventories) {

        forceUpdateWorkOrder(coilInventories, oldCoilInventories);
    }


    private static void forceUpdateWorkOrder(List<Coil_Inventory__c> coilInventories, Map<Id, Coil_Inventory__c> oldCoilInventories) {
        List<Id> coilInventoryIds = new List<Id>();
        for(Coil_Inventory__c coilInventory:coilInventories){
            Coil_Inventory__c oldCoilInventory = oldCoilInventories.get(coilInventory.Id);
            if(coilInventory.Coil_Cost__c != oldCoilInventory.Coil_Cost__c ||
                    coilInventory.Estimated_Linear_Ft__c != oldCoilInventory.Estimated_Linear_Ft__c){
                coilInventoryIds.add(coilInventory.Id);
            }
        }
        if(System.isFuture() || System.isBatch() || System.isQueueable()) {
            forceUpdateWorkOrder(coilInventoryIds);
        }
        else {
            forceUpdateWorkOrderFuture(coilInventoryIds);
        }
    }

    @Future
    private static void forceUpdateWorkOrderFuture(List<Id> coilInventoryIds) {
        forceUpdateWorkOrder(coilInventoryIds);
    }

    private static void forceUpdateWorkOrder(List<Id> coilInventoryIds) {
        Set<Id> woIds = new Set<Id>();
        for( Coil_Usage__c coilUsage: [SELECT Id, Work_Order_No__c, Work_Order_No__r.Name FROM Coil_Usage__c WHERE Coil_ID__c = :coilInventoryIds]){
            woIds.add(coilUsage.Work_Order_No__c);
        }

        System.debug('woIds');
        System.debug(woIds);
        CoilUsageTriggerHandler.forceUpdateWorkOrder(new List<Id>(woIds), 'update');
    }

    public static void SetCoilIdOnPOLineItem(List<Coil_Inventory__c> newList, List<Coil_Inventory__c> oldList) {

        Set<Id> polIds = new Set<Id>();

        if (newList != null) {
            for (Coil_Inventory__c ci : newList) {
                if (ci.PO_Line_No__c != null) {
                    polIds.add(ci.PO_Line_No__c);
                }
            }
        }
        if (oldList != null) {
            for (Coil_Inventory__c ci : oldList) {
                if (ci.PO_Line_No__c != null) {
                    polIds.add(ci.PO_Line_No__c);
                }
            }
        }

        if (polIds.size() > 0) {
            List<PO_Line_Item__c> pols = [SELECT Id, Coil_Id__c,
                                                (SELECT Name FROM Coil_Inventory__r ORDER BY CreatedDate DESC LIMIT 1) 
                                            FROM PO_Line_Item__c WHERE Id IN :polIds];

            List<PO_Line_Item__c> toUpdate = new List<PO_Line_Item__c>();

            for (PO_Line_Item__c pol : pols) {
                String coilId = pol.Coil_Inventory__r.size() == 0 ? null : pol.Coil_Inventory__r[0].Name;
                if (pol.Coil_Id__c != coilId) {
                    pol.Coil_Id__c = coilId;
                    toUpdate.add(pol);
                }
            }

            if (toUpdate.size() > 0) {
                update toUpdate;
            }
        }
    }



}