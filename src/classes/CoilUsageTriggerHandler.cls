public class CoilUsageTriggerHandler {
    public static void Rollups (List<Coil_Usage__c> newList,Map<Id,Coil_Usage__c> oldMap){
        List<Id> woIds = new List<Id>();
        for(Coil_Usage__c cu : newList){
            if(oldMap == null || (cu.Linear_Feet_Used__c != oldMap.get(cu.Id).Linear_Feet_Used__c || cu.Linear_Feet_Scrapped__c != oldMap.get(cu.Id).Linear_Feet_Scrapped__c)){
                woIds.add(cu.Work_Order_No__c);
            }
            if(oldMap != null && cu.Work_Order_No__c != oldMap.get(cu.Id).Work_Order_No__c){
                woIds.add(oldMap.get(cu.Id).Work_Order_No__c);
                woIds.add(cu.Work_Order_No__c);
            }
        }
        forceUpdateWorkOrder(woIds,'update');
    }
    // Roll up AverageCoilUsageWeight: Takes the average weight per LF of coil usage to be later used to calculate order line item weight
    // Roll up TotalCoilUsageCost: Used to sum all coil usages cost to help determine COG rate
    public static void forceUpdateWorkOrder(List<ID> woIds, String updateType){
        List<WorkOrder__c> workOrdersToUpdate = [SELECT id, status__c,Number_of_Coil_Usage__c,Weight_per_UM__c,Total_Coil_Usage_Cost__c, 
                                                 (SELECT id, Coil_ID_Name__c,Weight_per_LF__c,Total_Usage_Cost__c FROM Coil_Usages__r) 
                                                 FROM WorkOrder__c WHERE Id IN: woIds];
        for(WorkOrder__c wo : workOrdersToUpdate){
            Integer count = 0;
            Decimal weight = 0;
            Decimal cost = 0;
            for(Coil_Usage__c cu : wo.Coil_Usages__r){
                if(cu.Weight_per_LF__c != null){
                    count++;
                	weight = weight + cu.Weight_per_LF__c;
                }
                if(cu.Total_Usage_Cost__c != null)
                	cost = cost + cu.Total_Usage_Cost__c;
            }
            if(count > 0)
            	wo.Weight_per_UM__c = weight / count;
            else
                wo.Weight_per_UM__c = 0;
            wo.Total_Coil_Usage_Cost__c = cost;
        }
        if(workOrdersToUpdate.size()>0)
        	update workOrdersToUpdate;
    }

}