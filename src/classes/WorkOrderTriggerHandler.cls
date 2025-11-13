public class WorkOrderTriggerHandler {
    private static final Id StockKeeping = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Stock Keeping').getRecordTypeId();
    private static final Id Manufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
    private static final Id NonManufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Non-Manufactured').getRecordTypeId();
    private static final Id Outsourced = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Outsourced').getRecordTypeId();
    private static final String CANCELLED_STATUS = 'Cancelled';
    private static final String NEW_STATUS = 'New';
    
    private static final Map<String, Integer> termsMap = new Map<String, Integer>{
        'Net 5 Days' => 5, 
        'Net 10 Days' => 10, 
        'Net 15 Days' => 15, 
        'Net 30 Days' => 30, 
        'Net 45 Days' => 45, 
        'Net 60 Days' => 60, 
        'Net 30, 1% off Net 10' => 30, 
        'Net 45, 1% off Net 10' => 45, 
        'Net 60, 1% off Net 10' => 60       
        };
            
            
    
    public static Boolean runOnce = false;
    public static Boolean runOnceTrigger = false;
    public static void UpdateWorkOrderStatus(Map<Id, WorkOrder__c> newList,Map<Id, WorkOrder__c> oldList) {
        System.debug('UpdateWorkOrderStatus');
        for(WorkOrder__c wo : newList.values()){
            System.debug('wo: ' + wo);
            System.debug(wo.Bundles__r);

            wo.Force_Update__c = false;
            if(wo.UpdateStatusOnInsert__c == false)
                runOnce = false;
        }
        Set<Id> woIds = new Set<Id>();
        Set<Id> orderIds = new Set<Id>();
        if(!runOnceTrigger){
            Id currentUser = UserInfo.getUserId();
            List<Id> AccountIds = new List<Id>();
            List<WorkOrder__c> updateWorkOrders = new List<WorkOrder__c>();
            Boolean preSkip = false;
            for(WorkOrder__c WO : newList.values()){
                if(WO.Status__c != 'Completed' )
                	woIds.add(WO.Id);
                if(WO.Product_Name__c == null && WO.RecordTypeId != Outsourced && WO.RecordTypeId != NonManufactured)  preSkip = true;
            }
            //Map<Id, List<Coil_Usage__c>> woIdToCoilsMap = getWorkOrderIdToCoilsMap(woIds);
            if(!preSkip){
                // Need to do a query here to get the Product_Name__r.Punched__c field which is used in WOAreCompleted()
                /*List<WorkOrder__c> workOrders = [SELECT Id, Name, Bundles_without_Uploaded_File__c, Machine__c, Pre_Step_Machine__c, QC_Form_Uploaded__c, Product_Name__r.Punched__c,
                                            (SELECT Id, Qty_Ordered__c,Num_Qty_of_Pieces__c,
                                                (SELECT Id, Quantity__c  FROM Bundle_Line_Items__r)
                                            FROM Order_Line_Items__r )
                                            FROM WorkOrder__c
                                            WHERE Id = :newList.keySet()];
                //put list into a map
                Map<Id,WorkOrder__c> workOrdersMap = new Map<Id,WorkOrder__c>();
                for(WorkOrder__c wo : workOrders){
                    workOrdersMap.put(wo.Id, wo);
                }*/
                Map<Id,Boolean> workOrdersAreCompletedMap = WOAreCompleted(newList.values());

                for(WorkOrder__c WO : newList.values()){
                    Boolean isPurlinMillWO = WO.Machine__c == 'Purlin Mill' || WO.Pre_Step_Machine__c == 'Purlin Mill' ? true : false;
                    Boolean isPunchedWO = WO.Product_is_Punched__c;
                    System.debug('isPunchedWO : '+ isPunchedWO);
                    if(WO.Status__c != 'Completed' ){
                        Boolean skip = false;
                        Boolean notNew = false;
                        String currentStatus = WO.Status__c;
                        String oldStatus = '';
                        if(oldList != null)
                            oldStatus = oldList.get(WO.Id).Status__c;
                        if(oldStatus != 'Completed' && currentStatus != 'Completed' && oldStatus != 'Cancelled' && currentStatus != 'Cancelled' ){
                            Decimal WOLFRemaining = WO.Net_Qty_Remaining__c != null ? WO.Net_Qty_Remaining__c : 0;
                            Decimal MetrolLFRemaining = WO.Total_LF_Raw_Mat_Coil_Require_Formula__c != null ? WO.Total_LF_Raw_Mat_Coil_Require_Formula__c : 0;
                            if(WO.Total_LF_Raw_Mat_Coil_Require_Formula__c != null){
                                MetrolLFRemaining = WO.Total_LF_Raw_Mat_Coil_Require_Formula__c;
                                if(oldList == null){ MetrolLFRemaining = MetrolLFRemaining - WOLFRemaining ;
                                                   }
                            }
                            else
                                skip = true;
                            if(currentStatus != 'Approval Hold' && currentStatus != 'Production Hold' && !skip){
                                if(WO.Override_Status_On_Hol__c == false && WO.Total_LF_Raw_Mat_Coil_Require_Formula__c != null ){
                                    if(0 > MetrolLFRemaining){  WO.Status__c = 'Inventory Hold';  notNew = true;
                                                             }
                                }
                                //if(wo.Is_this_a_Trim_Work_Order__c == true && WOLFRemaining < wo.Work_Order_Total_Linear_Ft__c && wo.Bundles__c != null ){
                                /*if(wo.Is_this_a_Trim_Work_Order__c == true && WOLFRemaining <=0 && wo.Bundles__c != null ){
                                    WO.Status__c = 'Completed'; notNew = true;
                                }*/
                                System.debug('**********WO.RecordTypeId: ' + WO.RecordTypeId);
                                System.debug('WO.RecordTypeId: ' + WO.RecordTypeId);
                                System.debug(WOLFRemaining);
                                System.debug(WO.Bundles_without_Uploaded_File__c);
                                System.debug(WO.Bundles__c);
                                System.debug(String.isBlank(WO.Pre_Step_Machine__c));
                                System.debug(WO.Pre_Schedule_Bundle_Completed__c);
                                System.debug('***if statement **');
                                System.debug((WOLFRemaining <=0 &&
                                        (WO.RecordTypeId == Manufactured || (WO.RecordTypeId == StockKeeping && WO.Finished_Material_Location__c != null)) &&
                                        WO.Bundles__c != null &&
                                        WO.Bundles_without_Uploaded_File__c == 0 &&
                                        ( String.isBlank(WO.Pre_Step_Machine__c) || WO.Pre_Schedule_Bundle_Completed__c ) ));

                                if(WOLFRemaining <=0 &&
                                        (WO.RecordTypeId == Manufactured || (WO.RecordTypeId == StockKeeping && WO.Finished_Material_Location__c != null)) &&
                                        WO.Bundles__c != null &&
                                        WO.Bundles_without_Uploaded_File__c == 0 &&
                                        ( String.isBlank(WO.Pre_Step_Machine__c) || WO.Pre_Schedule_Bundle_Completed__c ) &&
                                        (!isPurlinMillWO || !isPunchedWO || (isPurlinMillWO && isPunchedWO && WO.QC_Form_Uploaded__c))) { // For WOs that are Purlin Mill and Punched, they need the QC Form uploaded to be completed
                                        WO.Status__c = 'Completed'; notNew = true;
                                }
                                if(WO.Is_this_a_Trim_Work_Order__c || (WO.RecordTypeId == Outsourced || WO.RecordTypeId == NonManufactured)) {
                                    if( workOrdersAreCompletedMap.get(WO.Id) ) {
                                        WO.Status__c = 'Completed'; notNew = true;
                                    }
                                }
                                List<String> onHoldStatusValues = Label.WorkOrder_On_Hold_Statuses.split(',');
                                if((WO.Total_Linear_Ft_used__c >= 1 || WO.Operator_Printed__c || WO.Pre_steps__c) && notNew == false && WO.Status__c != 'Completed'
                                   /*&& WO.Override_Status_On_Hol__c == false*/ && !onHoldStatusValues.contains(WO.Status__c) && WO.RecordTypeId != Outsourced && WO.RecordTypeId != NonManufactured){
                                       WO.Status__c = 'In Progress'; notNew = true;
                                   }
                                
                            }

                            if(notNew == false && WO.Override_Status_On_Hol__c == false && !skip){
                                WO.Status__c = 'New';
                            }
                        }
                        if(!skip)
                            WO.UpdateStatusOnInsert__c = true;
                        if(oldList == null) if(!updateWorkOrders.contains(WO))updateWorkOrders.add(WO);
                    }
                }
                runOnce = true;                
            }
        }
    }

    //This is called from:
    // 1) OperatorsWorkOrderDetails(Bundle Completed LWC)
    // 2) WorkOrderBundleLineItemTriggerHandler
    //if the workOrder is trim or Outsourced or NON-Manufactured, and the BLI matches the WOLI quantities and all bundles have at least a file then update the WO status to Completed
    public static void UpdateWorkOrderStatusOutsourced_NonManufactured(List<String> workOrderIds) {
        System.debug('UpdateWorkOrderStatusOutsourced_NonManufactured from workorderTrigerHandler');
        System.debug(workOrderIds);

        List<WorkOrder__c> workOrders = [SELECT Id, Name, Bundles_without_Uploaded_File__c, Machine__c, Pre_Step_Machine__c, QC_Form_Uploaded__c, Product_is_Punched__c,
                                            (SELECT Id, Qty_Ordered__c,Num_Qty_of_Pieces__c,
                                                (SELECT Id, Quantity__c  FROM Bundle_Line_Items__r)
                                            FROM Order_Line_Items__r )
                                            FROM WorkOrder__c
                                            WHERE Id = :workOrderIds];
        List<Id> woToUpdate = new List<Id>();

        Map<Id, Boolean> resultMap = WOAreCompleted(workOrders);
        for(Id workOrderId: resultMap.keySet()){
            if(resultMap.get(workOrderId)){
                woToUpdate.add(workOrderId);
            }
        }

        if(woToUpdate.size() > 0) {
            for(Id workOrderId : woToUpdate){
                WorkOrder__c wo = new WorkOrder__c();
                wo.Id = workOrderId;
                wo.Status__c = 'Completed';
                update wo;
            }
        }
    }
    // On 3/3/25 this was bulkified and replaced by WOAreCompleted() because it was hitting SOQL query limits
    /*public static Boolean WOIsCompleted(WorkOrder__c workOrder){
        System.debug('WOIsCompleted');

        List<Order_Line_Item__c> olis = workOrder.Order_Line_Items__r;

        if(olis == null || olis.size() == 0){
            olis = [ SELECT Id, Num_Qty_of_Pieces__c, Qty_Ordered__c,
                            ( SELECT Id, Quantity__c
                                FROM Bundle_Line_Items__r
                                WHERE Bundle__r.WorkOrder__c = :workOrder.Id AND Quantity__c > 0 )
                    FROM Order_Line_Item__c
                    WHERE Work_Order_Number__c = :workOrder.Id ];
        }


        if(workOrder.Bundles_without_Uploaded_File__c == 0) {
            System.debug(workOrder.Order_Line_Items__r);

            if (olis.size() > 0) {
                for (Order_Line_Item__c oli : olis) {
                    Decimal qtySum = 0;
                    if (oli.Bundle_Line_Items__r.size() == 0) {
                        return false;
                    }
                    for (Bundle_Line_Item__c bli : oli.Bundle_Line_Items__r) {
                        qtySum += bli.Quantity__c;
                    }
                    if (qtySum < oli.Num_Qty_of_Pieces__c) {
                        return false;
                    }
                }
            }
            else {
                return false;
            }
        }
        else {
            return false;
        }

        return true;
    }*/

    public static Map<Id, Boolean> WOAreCompleted(List<WorkOrder__c> workOrders) {
        System.debug('WOIsCompleted Bulkified');
        Map<Id, Boolean> resultMap = new Map<Id, Boolean>();
    
        // Collect all WorkOrder Ids
        Set<Id> workOrderIds = new Set<Id>();
        for (WorkOrder__c wo : workOrders) {
            workOrderIds.add(wo.Id);
        }
    
        // Query Order_Line_Items__c and related Bundle_Line_Items__c in bulk
        Map<Id, List<Order_Line_Item__c>> woToOliMap = new Map<Id, List<Order_Line_Item__c>>();
        List<Order_Line_Item__c> olis = [
                                    SELECT Id, Num_Qty_of_Pieces__c, Qty_Ordered__c, Work_Order_Number__c, RecordType.DeveloperName,
                                        (SELECT Id, Quantity__c FROM Bundle_Line_Items__r WHERE Quantity__c > 0)
                                    FROM Order_Line_Item__c
                                    WHERE Work_Order_Number__c IN :workOrderIds
                                ];
    
        // Group OLIs by WorkOrder Id
        for (Order_Line_Item__c oli : olis) {
            if (!woToOliMap.containsKey(oli.Work_Order_Number__c)) {
                woToOliMap.put(oli.Work_Order_Number__c, new List<Order_Line_Item__c>());
            }
            woToOliMap.get(oli.Work_Order_Number__c).add(oli);
        }
    
        // Iterate over WorkOrders and determine completion status
        // this is the new code logic
        for (WorkOrder__c wo : workOrders) {
            Boolean isCompleted = false;
            Boolean isPurlinMillWO = wo.Machine__c == 'Purlin Mill' || wo.Pre_Step_Machine__c == 'Purlin Mill' ? true : false;
            Boolean isPunchedWO = wo.Product_is_Punched__c;
            Boolean hasQCForm = wo.QC_Form_Uploaded__c;
            List<Order_Line_Item__c> woOlis = woToOliMap.get(wo.Id);

            if(wo.Bundles_without_Uploaded_File__c != 0 || woOlis == null || woOlis.isEmpty()){
                resultMap.put(wo.Id, isCompleted);
                continue;
            } else {
                // check if there are OLIs and if all OLIs have their BLIs quantities met
                if(woOlis.size() > 0){
                    Integer woOlisCount = woOlis.size();
                    Integer woOlisValidated = 0;
                    for (Order_Line_Item__c oli : woOlis) {
                        Decimal bliQtySum = 0;

                        if(oli.Bundle_Line_Items__r == null || oli.Bundle_Line_Items__r.isEmpty()) {
                            break;
                        }
                        if (oli.Bundle_Line_Items__r != null && !oli.Bundle_Line_Items__r.isEmpty()) {
                            for (Bundle_Line_Item__c bli : oli.Bundle_Line_Items__r) {
                                bliQtySum += bli.Quantity__c;
                            }
                        }
                        Decimal oliQuantity = oli.RecordType.DeveloperName == 'QTY' ? oli.Qty_Ordered__c : oli.Num_Qty_of_Pieces__c;

                        if (bliQtySum >= oliQuantity) {
                            woOlisValidated++;
                        }
                    }
                    isCompleted = woOlisCount == woOlisValidated ? true : false;
                    if(isPurlinMillWO && isPunchedWO && !hasQCForm) {
                        isCompleted = false;
                    }
                }
                resultMap.put(wo.Id, isCompleted);
            }
        }
        
        // this is the old code logic --- don't use unless we need to rollback the changes above
        /*for (WorkOrder__c wo : workOrders) {
            Boolean isCompleted = true;
            List<Order_Line_Item__c> woOlis = woToOliMap.get(wo.Id);
    
            if (wo.Bundles_without_Uploaded_File__c != 0 || woOlis == null || woOlis.isEmpty()) {
                isCompleted = false;
            } else {
                for (Order_Line_Item__c oli : woOlis) {
                    Decimal qtySum = 0;
                    if(oli.Bundle_Line_Items__r == null || oli.Bundle_Line_Items__r.isEmpty()) {
                        isCompleted = false;
                        break;
                    }
                    if (oli.Bundle_Line_Items__r != null && !oli.Bundle_Line_Items__r.isEmpty()) {
                        for (Bundle_Line_Item__c bli : oli.Bundle_Line_Items__r) {
                            qtySum += bli.Quantity__c;
                        }
                    }
                    if (qtySum < oli.Num_Qty_of_Pieces__c) {
                        isCompleted = false;
                        break;
                    }
                }
            }
    
            // Add WorkOrder Id to result map with completion status
            resultMap.put(wo.Id, isCompleted);
        }*/
        
        return resultMap;
    }
    
    
    

    /*private static Map<Id, List<Coil_Usage__c>> getWorkOrderIdToCoilsMap(Set<Id> woIds) {
        Map<Id, List<Coil_Usage__c>> workOrderIdToCoilsMap = new Map<Id, List<Coil_Usage__c>>();

        List<WorkOrder__c> woList = [
            SELECT Id,
                (SELECT Id, IsScanned__c FROM Coil_Usages__r WHERE IsScanned__c = TRUE)
            FROM WorkOrder__c
            WHERE Id IN :woIds
            LIMIT 50000
        ]; 

        for (WorkOrder__c wo : woList) {
            if (workOrderIdToCoilsMap.containsKey(wo.Id)) {
                workOrderIdToCoilsMap.get(wo.Id).addAll(wo.Coil_Usages__r);
            } else {
                workOrderIdToCoilsMap.put(wo.Id, wo.Coil_Usages__r);
            }
        }

        return workOrderIdToCoilsMap;
    }*/
    
    public static void RollUps (List<WorkOrder__c> newList, Map<Id,WorkOrder__c> oldMap){
        System.debug('WO RollUps');
        Set<Id> matIds = new Set<Id>();
        Set<Id> matIdsNeededCoil = new Set<Id>();
        Set<Id> orderIds = new Set<Id>();
        Set<Id> woIds = new Set<Id>();
        for(WorkOrder__c wo : newList){
            if( oldMap == null || wo.M_Stock_COG_Per_Piece__c != oldMap.get(wo.Id).M_Stock_COG_Per_Piece__c || wo.Status__c != oldMap.get(wo.Id).Status__c )
            	matIds.add(wo.Product_to_Manufacture__c);
            if( oldMap == null || wo.Net_Qty_Remaining__c != oldMap.get(wo.Id).Net_Qty_Remaining__c
               || wo.Work_Order_Total_Linear_Ft__c != oldMap.get(wo.Id).Work_Order_Total_Linear_Ft__c || wo.Status__c != oldMap.get(wo.Id).Status__c)
            	matIdsNeededCoil.add(wo.Needed_Coil_Name__c);
            if(oldMap == null || wo.Bundles__c != oldMap.get(wo.Id).Bundles__c || wo.Status__c != oldMap.get(wo.Id).Status__c)
                orderIds.add(wo.Order_No_SF__c);
            if(oldMap != null && wo.Needed_Coil_Name__c != oldMap.get(wo.Id).Needed_Coil_Name__c){	matIdsNeededCoil.add(wo.Needed_Coil_Name__c);
                matIdsNeededCoil.add(oldMap.get(wo.Id).Needed_Coil_Name__c);
            }
            if(oldMap != null && wo.Product_to_Manufacture__c != oldMap.get(wo.Id).Product_to_Manufacture__c){	matIds.add(wo.Product_to_Manufacture__c);
                matIds.add(oldMap.get(wo.Id).Product_to_Manufacture__c);
            }
        }
        System.debug('before forceUpdateMaterial');
        forceUpdateMaterial(matIds,matIdsNeededCoil,'update');
        forceUpdateOrder(orderIds,'Update');
    }
    // Roll up ManufacturedSK Item Average Price: Calculates and stores the average cost of a manufactured stock item.  
    // Roll up WO Total LF on Hold: Sum the total linear feet that is on hold for the material
    // Roll up WorkOrderQtyReserved: Sum the qty remaining on work orders In progress or New for the material
    public static void forceUpdateMaterial(Set<Id> matIds, Set<Id> matIdsNeededCoil, String updateType){
        System.debug('forceUpdateMaterial');
        System.debug(matIds);
        System.debug(matIdsNeededCoil);
        if(matIds.size()>0){
            List<Material__c> materialsToUpdate = [SELECT Id,Average_COG_Rate_MStock__c,
                                                   (SELECT M_Stock_COG_Per_Piece__c 
                                                    FROM WorkOrders__r WHERE Date_Created__c = LAST_N_DAYS:180 AND M_Stock_COG_Per_Piece__c > 0) 
                                                   FROM Material__c WHERE Id IN: matIds ];
            for(Material__c mat : materialsToUpdate){
                Integer count = 0;
                Decimal cost = 0;
                for(WorkOrder__c wo : mat.WorkOrders__r){
                    if(wo.M_Stock_COG_Per_Piece__c != null){  count++; cost = cost + wo.M_Stock_COG_Per_Piece__c;
                    }
                }
                if(count > 0)  mat.Average_COG_Rate_MStock__c = cost / count;
                else
                    mat.Average_COG_Rate_MStock__c = 0;
            }
            if(materialsToUpdate.size()>0)
                update materialsToUpdate;
        }
        Set<Id> woIds = new Set<Id>();
        if(matIdsNeededCoil.size()>0){
            List<Material__c> materialsNeededCoilToUpdate = [SELECT Id,Work_Order_Qty_Reserved__c,valWorkOrderOnHold__c,
                                                             (SELECT Work_Order_Total_Linear_Ft__c,Net_Qty_Remaining__c,Status__c,Date_Created__c 
                                                              FROM WorkOrders1__r) 
                                                             FROM Material__c WHERE Id IN: matIdsNeededCoil ];
            
            for(Material__c mat : materialsNeededCoilToUpdate){
                Decimal qty = 0; Decimal LF = 0;
                for(WorkOrder__c wo : mat.WorkOrders1__r){
                    if((wo.Status__c == 'In Progress' || wo.Status__c == 'New') && wo.Net_Qty_Remaining__c != null)  qty = qty + wo.Net_Qty_Remaining__c;
                    if((wo.Status__c == 'Inventory Hold' || wo.Status__c == 'On Hold' || wo.Status__c == 'Credit Hold' || wo.Status__c == 'Production Hold' || wo.Status__c == 'Approval Hold')
                       && wo.Net_Qty_Remaining__c != null){
                        LF = LF + wo.Net_Qty_Remaining__c;
                    }
                }
                mat.Work_Order_Qty_Reserved__c = qty; mat.valWorkOrderOnHold__c = LF;
            }
            
            if(materialsNeededCoilToUpdate.size()>0) update materialsNeededCoilToUpdate;
        }
    }
    //Rollup Bundles to Order
    public static void forceUpdateOrder(Set<Id> orderIds, String updateType){
        if(orderIds.size()>0){
            List<Order> ordersToUpdate = [SELECT Id,Bundles__c,
                                                   (SELECT Bundles__c, Status__c 
                                                    FROM WorkOrders__r ) 
                                                   FROM Order WHERE Id IN: orderIds ];
            for(Order ord : ordersToUpdate){
                Integer bundles = 0;
                Integer statusCountHold = 0;
                for(WorkOrder__c wo : ord.WorkOrders__r){
                    if(wo.Bundles__c != null && wo.Bundles__c != 'Trim Pending . . .'  ) bundles = bundles + Integer.valueOf(wo.Bundles__c);
                    if(wo.Status__c.contains('Hold')) statusCountHold = statusCountHold + 1;
                }
                ord.Bundles__c = bundles;
                ord.Number_of_WorkOrder_on_Hold__c = statusCountHold;
            }
            
            if(ordersToUpdate.size()>0)
                update ordersToUpdate;
            
        }
        
    }

    public static void updateDeliveryArea(List<WorkOrder__c> wos) {
		Set<Id> woIds = new Set<Id>();
        for (WorkOrder__c wo : wos) {
            if (wo.Order_No_SF__c != null && 
                wo.Delivery_Area__c != wo.Order_Delivery_Area__c &&
                wo.Ship_or_Pick_Up_Date__c != wo.Order_Ship_or_Pick_Up_Date__c) {
                    wo.Delivery_Area__c = wo.Order_Delivery_Area__c;
                    wo.Ship_or_Pick_Up_Date__c = wo.Order_Ship_or_Pick_Up_Date__c;
            }
        } 
    }

    public static void updateInventory(List<WorkOrder__c> wos) {
        List<WorkOrder__c> wosToUpdate = new List<WorkOrder__c>();
        List<Material__c> materialsToUpdate = new List<Material__c>();
        Set<Id> woIds = new Set<Id>();
        for (WorkOrder__c wo : wos) {
            if (wo.Status__c == 'Completed' && !wo.valAdjustInventoryFlag__c) {
                Material__c aux = new Material__c();
                if(wo.Product_to_Manufacture__c != null && wo.Material_ValueQtyOnHand__c != null && wo.sk_Qty_to_Make__c != null){
                    aux.valueQtyOnHand__c = wo.Material_ValueQtyOnHand__c + wo.sk_Qty_to_Make__c;
                    aux.Id = wo.Product_to_Manufacture__c;
                    materialsToUpdate.add(aux);
                    WorkOrder__c updatedWO = new WorkOrder__c(Id = wo.Id, valAdjustInventoryFlag__c = true);
                    wosToUpdate.add(updatedWO);
                }
            } else if (wo.Status__c != 'Completed' && wo.valAdjustInventoryFlag__c) {
                Material__c aux = new Material__c();
                if(wo.Product_to_Manufacture__c != null && wo.Material_ValueQtyOnHand__c != null && wo.sk_Qty_to_Make__c != null){
                    aux.valueQtyOnHand__c = wo.Material_ValueQtyOnHand__c - wo.sk_Qty_to_Make__c;
                    aux.Id = wo.Product_to_Manufacture__c;
                    materialsToUpdate.add(aux);
                    WorkOrder__c updatedWO = new WorkOrder__c(Id = wo.Id, valAdjustInventoryFlag__c = false);
                    wosToUpdate.add(updatedWO);
                }
            }
        }

        if (!materialsToUpdate.isEmpty()) { update materialsToUpdate;
        }

        if (!wosToUpdate.isEmpty()) { update wosToUpdate;
        }

    }

    public static void updateRelatedOLI(List<WorkOrder__c> wos) {
      
        Set<Id> woIds = new Set<Id>();
        Set<Id> woId = new Set<Id>();
        for (WorkOrder__c wo : wos) {
            woIds.add(wo.Id);
        }

        List<WorkOrder__c> wosToUpdate = [
            SELECT Id, Status__c, Date_Order_Released__c, 
                (SELECT Id, Order_Line_WO_Status__c, Work_Order_Completed__c, Work_Order_Number__c
                FROM Order_Line_Items__r)
            FROM WorkOrder__c
            WHERE Id IN :woIds
        ];

        List<WorkOrder__c> leanWos = new List<WorkOrder__c>();
        List<Order_Line_Item__c> olisToUpdate = new List<Order_Line_Item__c>();

        if (!wosToUpdate.isEmpty()) {
            for (WorkOrder__c wo : wosToUpdate) {
                if (wo.Status__c == 'Completed') {
                    if (wo.Date_Order_Released__c == null) {
                        for (Order_Line_Item__c oli : wo.Order_Line_Items__r) {
                            if(oli.Order_Line_WO_Status__c != 'Picked Up Or Delivered'){
                                oli.Order_Line_WO_Status__c = 'Work Order Completed';
                                oli.Work_Order_Completed__c = true; olisToUpdate.add(oli);
                            }
                        }
                    } else {
                        for (Order_Line_Item__c oli : wo.Order_Line_Items__r) {
                            oli.Date_Order_Released__c = wo.Date_Order_Released__c;
                            oli.Work_Order_Completed__c = true;
                            oli.Order_Line_WO_Status__c = 'Picked Up Or Delivered'; olisToUpdate.add(oli);
                        }
                    }

                    WorkOrder__c leanWo = new WorkOrder__c( Id = wo.Id, All_Related_OLI_Updated__c = true);

                    leanWos.add(leanWo);
                }
            }
        }
		if(olisToUpdate.size()>0) update olisToUpdate;
        if(leanWos.size()>0) update leanWos;          
    }
    
    public static void processReshedulingAfterInsert(List<WorkOrder__c> triggerNew) {
        Set<Id> woIds = new Set<Id>();

        for (WorkOrder__c wo : triggerNew) {
            if (wo.Urgent__c) {
                woIds.add(wo.Id);
            }
        }

        if (!woIds.isEmpty()) {
            executeWorkOrdersWeekScheduleBatch();
        }
    } 


    public static void processReshedulingOnChangeStatusToCancelled(List<WorkOrder__c> triggerNew, Map<Id, WorkOrder__c> triggerOldMap) {
        Set<Id> woIds = new Set<Id>();

        //List<WorkOrder__c> woList = getWorkOrders(triggerNew);

        for (WorkOrder__c wo : triggerNew) {
            if (
                triggerOldMap.get(wo.Id).Status__c == NEW_STATUS && wo.Status__c == CANCELLED_STATUS
                && wo.Scheduling__r.size() > 0
                ) {
                woIds.add(wo.Id);
            }
        }

        if (!woIds.isEmpty()) {
            executeWorkOrdersWeekScheduleBatch();
        }
    } 

    public static void processReshedulingOnDueDateChanged(List<WorkOrder__c> triggerNew, Map<Id, WorkOrder__c> triggerOldMap) {
        Set<Id> woIds = new Set<Id>();

        //List<WorkOrder__c> woList = getWorkOrders(triggerNew);

        for (WorkOrder__c wo : triggerNew) {
            if (
                triggerOldMap.get(wo.Id).Work_Order_Due_Date__c != wo.Work_Order_Due_Date__c
                && wo.Scheduling__r.size() > 0
                ) {
                woIds.add(wo.Id);
            }
        }

        if (!woIds.isEmpty()) {
           executeWorkOrdersWeekScheduleBatch();
        }
    } 

    public static void processReshedulingOnDelete(List<WorkOrder__c> triggerOld) {
        Set<Id> woIds = new Set<Id>();

        List<WorkOrder__c> woList = getWorkOrders(triggerOld);

        for (WorkOrder__c wo : woList) {
            if (wo.Scheduling__r.size() > 0) {
                woIds.add(wo.Id);
            }
        }

        if (!woIds.isEmpty() || Test.isRunningTest()) {
            executeWorkOrdersWeekScheduleBatch();
        }
    } 
    
    private static List<WorkOrder__c> getWorkOrders(List<WorkOrder__c> workOrders) {
        return [
            SELECT Id, Status__c, Work_Order_Due_Date__c, (SELECT Id, StartTime__c FROM Scheduling__r WHERE DAY_ONLY(StartTime__c) = :Date.today())
            FROM WorkOrder__c
            WHERE Id IN :workOrders
        ];
    }
    

    private static void executeWorkOrdersWeekScheduleBatch() {
        WorkOrdersWeekScheduleBatch b = new WorkOrdersWeekScheduleBatch(true, null);
        if(!Test.isRunningTest()) {
            Database.executeBatch(b, 1);
        }
    }

    public static void afterUpdate(List<WorkOrder__c> workOrders, Map<Id, WorkOrder__c> oldWorkOrders) {

        for(WorkOrder__c wo: workOrders){
            //do something
        }

    }





}