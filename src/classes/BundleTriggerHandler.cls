public class BundleTriggerHandler {
    public void handleBeforeInsert(List<Bundle__c> newBundles) {
        Set<Id> orderIds = new Set<Id>();
        for (Bundle__c bundle : newBundles) {
            if(bundle.Order__c != null) {
                orderIds.add(bundle.Order__c);
            }
        }

        Map<Id, Schedule_Loading_Event__c> loadingEventsMap = new Map<Id, Schedule_Loading_Event__c>();
        if(orderIds.isEmpty()) {return;}

        for (Order_To_Loading_Event__c orderToLoadingEvent : [
            SELECT Order__c, Schedule_Loading_Event__c, Schedule_Loading_Event__r.Loader_Finished_Loading__c, 
                   Schedule_Loading_Event__r.Scheduled_Time_for_Truck_Loading__c
            FROM Order_To_Loading_Event__c
            WHERE Order__c IN :orderIds
            ORDER BY Schedule_Loading_Event__r.Scheduled_Time_for_Truck_Loading__c ASC
        ]) {
            if (orderToLoadingEvent.Schedule_Loading_Event__r != null &&
                orderToLoadingEvent.Schedule_Loading_Event__r.Loader_Finished_Loading__c == null) {
                Schedule_Loading_Event__c currentLoadingEvent = loadingEventsMap.get(orderToLoadingEvent.Order__c);
                if (!loadingEventsMap.containsKey(orderToLoadingEvent.Order__c) ||
                    (orderToLoadingEvent.Schedule_Loading_Event__r.Scheduled_Time_for_Truck_Loading__c != null && 
                    (currentLoadingEvent == null || orderToLoadingEvent.Schedule_Loading_Event__r.Scheduled_Time_for_Truck_Loading__c > 
                    currentLoadingEvent.Scheduled_Time_for_Truck_Loading__c))) {
                    loadingEventsMap.put(orderToLoadingEvent.Order__c, orderToLoadingEvent.Schedule_Loading_Event__r);
                }
            }
        }

        if(newBundles != null) {
            for (Bundle__c bundle : newBundles) {
                if (bundle.Order__c != null && loadingEventsMap.containsKey(bundle.Order__c) && bundle.Picked_Up__c == false) {
                    Schedule_Loading_Event__c loadingEvent = loadingEventsMap.get(bundle.Order__c);
                    if (loadingEvent != null) {
                        bundle.Schedule_Loading_Event__c = loadingEvent.Id;
                    }
                }
            }
        }
    }
    
    public void handleAfterInsert(List<Bundle__c> newBundles) {
        Set<Id> bunIds = new Set<Id>();
        for(Bundle__c bun :newBundles){
            if(bun.Picked_Up__c){
                bunIds.add(bun.Id);
            }
        }
        if(bunIds.size()>0){
            List<Bundle_Line_Item__c> BLIs = [SELECT id, Bundle__c, Order_Line_Item__c FROM Bundle_Line_Item__c WHERE Bundle__c IN :bunIds AND Order_Line_Item__r.Quantity_Remaining__c <= 0];
            Set<Id> OLIs = new Set<Id>();
            for(Bundle_Line_Item__c bli :BLIs){
                if(bli.Order_Line_Item__c != null){
                    OLIs.add(bli.Order_Line_Item__c);
                }
            }
            if(OLIs.size()>0){
                RollUpToOLI(OLIs);
            }
        }
        updateFileUploaded(newBundles, null);
    }

    public void handleAfterUpdate(List<Bundle__c> updatedBundles, Map<Id,Bundle__c> oldMap) {
        Set<Id> bunIds = new Set<Id>();
        for(Bundle__c bun :updatedBundles){
            if(bun.Picked_Up__c && oldMap.get(bun.id).Picked_Up__c != true){
                bunIds.add(bun.Id);
            }
        }
        if(bunIds.size()>0){
            List<Bundle_Line_Item__c> BLIs = [SELECT id, Bundle__c, Order_Line_Item__c 
                                              FROM Bundle_Line_Item__c 
                                              WHERE Bundle__c IN :bunIds AND Order_Line_Item__r.Quantity_Remaining__c <= 0];
            Set<Id> OLIs = new Set<Id>();
            for(Bundle_Line_Item__c bli :BLIs){
                if(bli.Order_Line_Item__c != null){
                    OLIs.add(bli.Order_Line_Item__c);
                }
            }
            if(OLIs.size()>0){
                RollUpToOLI(OLIs);
            }
        }

        updateFileUploaded(updatedBundles, oldMap);
    }

    private static void updateFileUploaded(List<Bundle__c> bundles, Map<Id, Bundle__c> oldBundles) {
        List<Id> woIds = new List<Id>();
        for(Bundle__c bundle : bundles) {
            if( ( oldBundles == null || ( bundle.File_Uploaded__c == true && oldBundles.get(bundle.Id).File_Uploaded__c != bundle.File_Uploaded__c)) && bundle.WorkOrder__c != null) {
                woIds.add(bundle.WorkOrder__c);
            }
        }

        if(woIds.size()>0){
            Map<Id, WorkOrder__c> workOrders = new Map<Id, WorkOrder__c>();

            for(Id woId : woIds) {
                WorkOrder__c wo = new WorkOrder__c();
                wo.Id = woId;
                wo.Bundles_without_Uploaded_File__c = 0;
                workOrders.put(woId, wo);
            }

            for(AggregateResult result: [SELECT WorkOrder__c, COUNT(id) countit FROM Bundle__c
                                            WHERE WorkOrder__c IN :woIds and File_Uploaded__c = FALSE GROUP BY WorkOrder__c ]) {
                Id woid = (Id) result.get('WorkOrder__c');
                WorkOrder__c wo = workOrders.get(woid);
                if(wo != null) {
                    wo.Id = woid;
                    wo.Bundles_without_Uploaded_File__c = (Integer) result.get('countit');
                }
            }
            update workOrders.values();
        }
    }

    public void RollUpToOLI(Set<Id> OLIs){
        List<Order_Line_Item__c> lineItems = [SELECT id, Quantity_Remaining__c, Order_Line_WO_Status__c,
                                              (SELECT Id, Order_Line_Item__c, Quantity__c, Bundle__c, Bundle__r.Picked_Up__c FROM Bundle_Line_Items__r)
                                              FROM Order_Line_Item__c 
                                              WHERE id IN :OLIs AND Order_Line_WO_Status__c != 'Picked Up Or Delivered'];
        List<Order_Line_Item__c> toUpdate = new List<Order_Line_Item__c>();
        for(Order_Line_Item__c lineItem :lineItems){
            Boolean fullyLoaded = true;
            for(Bundle_Line_Item__c BLI :lineItem.Bundle_Line_Items__r){
                if(BLI.Bundle__c != null && BLI.Bundle__r.Picked_Up__c != true){
                    fullyLoaded = false;
                } 
            }
            if(fullyLoaded){
                Order_Line_Item__c updateOLI = new Order_Line_Item__c();
                updateOLI.id = lineItem.id;
                updateOLI.Order_Line_WO_Status__c = 'Picked Up Or Delivered';
                toUpdate.add(updateOLI);
            }
        }
        if(toUpdate.size()>0){
            update toUpdate;
        }
    }
}