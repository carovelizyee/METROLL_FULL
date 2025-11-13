public class ProductPOLineTriggerHandler {
    public static void Rollups (List<Product_PO_Line__c> newList){
        Set<Id> matIds = new Set<Id>();
        for(Product_PO_Line__c proPO : newList){
            matIds.add(proPO.Material_Name__c);
        }
        forceUpdateMaterial(matIds,'update');
    }
    // Roll up Inventory Item Average Price: Used to calculate average COG for a product from Product PO Line
    public static void forceUpdateMaterial(Set<ID> matIds, String updateType){
        List<Material__c> materialsToUpdate = [SELECT id,Average_COG_Rate_Part__c, 
                                                 (SELECT Adjusted_COG_Rate__c FROM Product_PO_Lines__r WHERE Status__c != 'Returned' AND 
                                               CreatedDate = LAST_N_DAYS:365 AND Adjusted_COG_Rate__c > 0) 
                                                 FROM Material__c WHERE Id IN: matIds ];
        for(Material__c mat : materialsToUpdate){
            Integer count = 0;
            Decimal cost = 0;
            for(Product_PO_Line__c proPO : mat.Product_PO_Lines__r){
                if(proPO.Adjusted_COG_Rate__c != null){
                    count++;
                    cost = cost + proPO.Adjusted_COG_Rate__c;
                }
            }
            if(count > 0)
            	mat.Average_COG_Rate_Part__c = cost / count;
            else
                mat.Average_COG_Rate_Part__c = 0;
        }
        if(materialsToUpdate.size()>0)
        	update materialsToUpdate;
    }

    public static void updateWorkOrderStatus(Map<Id, Product_PO_Line__c> newMap, Map<Id, Product_PO_Line__c> oldMap ) {
        Set<Id> linesToProcess = new Set<Id>();
        for (Id lineItemId : newMap.keySet()) {
            Product_PO_Line__c newLine = newMap.get(lineItemId);
            Product_PO_Line__c oldLine = oldMap.get(lineItemId);

            if (newLine.PO_Line_Status__c == 'Received' && oldLine.PO_Line_Status__c != 'Received') {
                linesToProcess.add(lineItemId);
            }
        }

        if (linesToProcess.isEmpty()) { return; }

        List<Id> workOrders = new List<Id>();

        List<Order_Line_Item__c> orderLineItems = [SELECT Id, Name,Work_Order_Number__c, Order_Line_WO_Status__c FROM Order_Line_Item__c WHERE Product_PO_Line_ID__c IN :linesToProcess];
        if(orderLineItems.size() == 0){return;}
        for(Order_Line_Item__c oli : orderLineItems){
            oli.Order_Line_WO_Status__c = 'Work Order Completed';
            workOrders.add(oli.Work_Order_Number__c);
        }
        update orderLineItems;

        if(workOrders.size() == 0){return;}

        WorkOrderTriggerHandler.UpdateWorkOrderStatusOutsourced_NonManufactured(workOrders);
    }
}