public class MaterialTriggerHandler {
    public static Boolean runOnce = false;
    private static final ID StockKeeping = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Stock Keeping').getRecordTypeId();
    private static final ID Manufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
    private static final ID NonManufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Non-Manufactured').getRecordTypeId();
    private static final ID Outsourced = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Outsourced').getRecordTypeId();
    public static void rollUps(List<Material__c> newList,Map<Id,Material__c> oldMap){
        Set<Id> crIds = new Set<Id>();
        List<Coil_Requirement__c> crList = [SELECT id, Force_Roll_Ups__c FROM Coil_Requirement__c  WHERE valMaterialID__c IN: newList];
        for(Coil_Requirement__c cr : crList){
            cr.Force_Roll_Ups__c = true;
        }
        if(crList.size()>0)
            update crList;
    }
    /**public static void UpdateWorkOrderStatus(List<Material__c> newList,Map<Id,Material__c> oldMap){
        if(!runOnce && !WorkOrderTriggerHandler.runOnce){
            Set<Id> productIds = new Set<Id>();
            for(Material__c mat : newList){
                for(Coil_Requirement__c cr : mat.Coil_Requirements__r){
                    productIds.add(cr.vProductID__c);
                }
            }
            List<WorkOrder__c> updateWorkOrders = new List<WorkOrder__c>();
            Map<Id,WorkOrder__c> updateWorkOrderFromInvHold = new Map<Id,WorkOrder__c>([SELECT id, name,Number_of_Coil_Usage__c,Total_LF_Raw_Mat_Coil_Require__c, Customer_Account__c,Accounting_Standing__c,
                                                                                          Net_Qty_Remaining__c,status__c,Override_Status_On_Hol__c,Work_Order_Total_Linear_Ft__c,
                                                                                          RecordTypeId,Bundles__c,UpdateStatusOnInsert__c,Finished_Material_Location__c,Is_this_a_Trim_Work_Order__c,
                                                                                          Product_Name__r.Total_LF_Available__c,Product_to_Manufacture__r.Product_Catalog_Name__r.Total_LF_Available__c
                                                                                          FROM WorkOrder__c
                                                                                          WHERE (Needed_Coil_Name__c IN: newList OR Product_Name__c IN: productIds)
                                                                                          AND Status__c != 'Completed' AND Status__c != 'Cancelled' ]);
            for(WorkOrder__c WO : updateWorkOrderFromInvHold.Values()){
                Boolean notNew = false;
                String currentStatus = wo.Status__c;
                Decimal WOLFRemaining = WO.Net_Qty_Remaining__c != null ? WO.Net_Qty_Remaining__c : 0;
                Decimal MetrolLFRemaining = 0;
                if(WO.Product_Name__r != null){
                    MetrolLFRemaining = WO.Product_Name__r.Total_LF_Available__c != null ? WO.Product_Name__r.Total_LF_Available__c : 0;
                }
                else if(wo.Product_to_Manufacture__r != null && wo.Product_to_Manufacture__r.Product_Catalog_Name__r != null){
                    MetrolLFRemaining = wo.Product_to_Manufacture__r.Product_Catalog_Name__r.Total_LF_Available__c != null ? WO.Product_to_Manufacture__r.Product_Catalog_Name__r.Total_LF_Available__c : 0;                
                }
                wo.Total_LF_Raw_Mat_Coil_Require__c = MetrolLFRemaining;
                if(currentStatus != 'Approval Hold' && currentStatus != 'Production Hold' && currentStatus != 'Completed' && currentStatus != 'Cancelled'){
                    if(WO.Override_Status_On_Hol__c == false && (WO.Product_Name__r != null || wo.Product_to_Manufacture__r != null)){
                        if(wo.Is_this_a_Trim_Work_Order__c == false && 0 > MetrolLFRemaining){
                            WO.Status__c = 'Inventory Hold';
                            notNew = true;
                        }
                    }
                    if(wo.Is_this_a_Trim_Work_Order__c == true && WOLFRemaining < wo.Work_Order_Total_Linear_Ft__c && wo.Bundles__c != null && wo.Finished_Material_Location__c != null){
                        WO.Status__c = 'Completed';
                        notNew = true;
                    }
                    if(WOLFRemaining <=0 && (wo.RecordTypeId == Manufactured || wo.RecordTypeId == StockKeeping) && wo.Bundles__c != null && wo.Finished_Material_Location__c != null){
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
                update updateWorkOrders;
            }
        }
    }**/
}