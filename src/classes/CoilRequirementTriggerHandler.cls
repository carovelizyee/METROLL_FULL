public class CoilRequirementTriggerHandler {
    public static void resetForceBooleanUpdate(List<Coil_Requirement__c> newList){
        for(Coil_Requirement__c cr : newList){
            cr.Force_Roll_Ups__c = false;
        }
    }
    public static void forceWorkOrderUpdates(Map<Id, Coil_Requirement__c> newMap,Map<Id, Coil_Requirement__c> oldMap){
        Set<Id> productIds = new Set<Id>();
        Set<Id> materialIds = new Set<Id>();
        for(Coil_Requirement__c CR : newMap.Values()){
            materialIds.add(CR.valMaterialID__c);
            productIds.add(CR.vProductID__c);
        }
        if(oldMap != null)
            for(Coil_Requirement__c CR : oldMap.Values()){
                materialIds.add(CR.valMaterialID__c);
                productIds.add(CR.vProductID__c);
            }
        List<WorkOrder__c> updateWorkOrderFromInvHold = new List<WorkOrder__c>([SELECT id, Force_Update__c
                                                                                FROM WorkOrder__c
                                                                                WHERE (Needed_Coil_Name__c IN: materialIds OR Product_Name__c IN: productIds)
                                                                                AND (Status__c = 'Inventory Hold' OR Status__c = 'New')]);
        
        
        
        for(WorkOrder__c WO : updateWorkOrderFromInvHold){
            WO.Force_Update__c = true;
        }
        if(updateWorkOrderFromInvHold.size()>0){
            update updateWorkOrderFromInvHold;
        }
        
    }
    public static void RollUps (List<Coil_Requirement__c> newList){
        system.debug('CoilRequirement RollUps');
        Set<Id> productIds = new Set<Id>();
        for(Coil_Requirement__c cr : newList){
            productIds.add(cr.vProductID__c);
        }
        if (!System.isFuture() && !System.isBatch()) {
            forceUpdateProduct(productIds,'update');
        }
    }
    // Roll up Product Coil Total LF After All WO: Used between product, coil requirements, and material
    @Future
    public static void forceUpdateProduct(Set<ID> productIds, String updateType){
        system.debug('forceUpdateProduct');
        List<Product2> productsToUpdate = [SELECT id,val_CoilRqTotalLF__c, 
                                                 (SELECT Total_LF_Metroll_After_ALL_WO__c,valMaterialID__r.Total_Inventory_Available_to_Sell__c FROM Coil_Requirements__r ) 
                                                 FROM Product2 WHERE Id IN: productIds ];
        for(Product2 pro : productsToUpdate){
            Decimal LF = 0;
            Decimal LFAvailable = 0;
            for(Coil_Requirement__c proPO : pro.Coil_Requirements__r){
                if(proPO.Total_LF_Metroll_After_ALL_WO__c != null)
                	LF = LF + proPO.Total_LF_Metroll_After_ALL_WO__c;
                if(proPO.valMaterialID__r.Total_Inventory_Available_to_Sell__c != null)
                	LFAvailable = LFAvailable + proPO.valMaterialID__r.Total_Inventory_Available_to_Sell__c;
            }
            pro.val_CoilRqTotalLF__c = LF ;
            pro.LF_of_Coil_on_Sales_Orders__c = LFAvailable;

        }
        if(productsToUpdate.size()>0)
        	update productsToUpdate;
    }
    
    
}