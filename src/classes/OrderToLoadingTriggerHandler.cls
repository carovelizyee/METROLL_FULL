public class OrderToLoadingTriggerHandler {
    public static void rollUpTimeStamps(List<Order_to_Loading_Event__c> newList, Map<Id,Order_to_Loading_Event__c> oldMap){
        Set<Id> schId = new Set<Id>();
        for(Order_to_Loading_Event__c ordToLoad : newList){
            if(oldMap == null || ordToLoad.Loader_Began_Loading__c != oldMap.get(ordToLoad.id).Loader_Began_Loading__c){
                schId.add(ordToLoad.Schedule_Loading_Event__c);
            } else if(oldMap == null || ordToLoad.Loader_Finished_Loading__c != oldMap.get(ordToLoad.id).Loader_Finished_Loading__c){
                schId.add(ordToLoad.Schedule_Loading_Event__c);
            }
        }
        if(schId.size()>0){
            List<Schedule_Loading_Event__c> ordtoLoadingList = [SELECT id, Loader_Began_Loading__c, Loader_Finished_Loading__c,
                                                                (SELECT id, Loader_Began_Loading__c, Loader_Finished_Loading__c FROM Order_to_Loading_Events__r) 
                                                                FROM Schedule_Loading_Event__c WHERE Id IN :schId FOR UPDATE];
            for(Schedule_Loading_Event__c schEvent : ordtoLoadingList){
                DateTime earliestBegan = null;
                DateTime latestEnd = null;
                Decimal numOfOrders = 0;
                Decimal numOfOrdersLoaded = 0;
                for(Order_to_Loading_Event__c ordToLoad : schEvent.Order_to_Loading_Events__r){
                    numOfOrders++;
                    if(ordToLoad.Loader_Finished_Loading__c != null)  numOfOrdersLoaded++;
                    if(ordToLoad.Loader_Began_Loading__c != null && (earliestBegan == null || ordToLoad.Loader_Began_Loading__c < earliestBegan)){
                        earliestBegan = ordToLoad.Loader_Began_Loading__c;
                    }
                    if(ordToLoad.Loader_Finished_Loading__c != null && (latestEnd == null || ordToLoad.Loader_Finished_Loading__c > latestEnd)){
                        latestEnd = ordToLoad.Loader_Finished_Loading__c;
                    }
                }
                schEvent.Number_of_Orders_to_Load__c = numOfOrders;
                schEvent.Number_of_Orders_Loaded__c = numOfOrdersLoaded;
                schEvent.Loader_Began_Loading__c = earliestBegan;
                schEvent.Loader_Finished_Loading__c = latestEnd;
            }
            if(ordtoLoadingList.size()>0){
                update ordtoLoadingList;
            }
        }
    }
    
    public static void addBundles(List<Order_to_Loading_Event__c> newList){
        Set<Id> ordIds = new Set<Id>();
        for(Order_to_Loading_Event__c ole: newList){
            if(ole.Order__c != null){   ordIds.add(ole.Order__c);
            }
        }
        if(ordIds.size()>0){
            List<Bundle__c> bundlesToUpdate = new List<Bundle__c>(); List<Bundle__c> bundlersOnOrder = [SELECT Id, Schedule_Loading_Event__c, Order__c FROM Bundle__c WHERE Order__c IN :ordIds AND Picked_Up__c = false];
            //Deselects the Bundles
            if(!bundlersOnOrder.isEmpty()){
                for(Bundle__c bund : bundlersOnOrder){
                    if(bund.Schedule_Loading_Event__c == null){ bund.Schedule_Loading_Event__c = newList[0].Schedule_Loading_Event__c;  bund.Selected__c = false;  bundlesToUpdate.add(bund);
                    }
                }
            }
            
            if(bundlesToUpdate.size() > 0){ update bundlesToUpdate;
            }
        }
    }
}