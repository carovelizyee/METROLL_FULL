public class BundleLineItemTriggerHandler {

    public static void beforeInsert(List<Bundle_Line_Item__c> records){
        setFieldsFromOrderLineItem(records, null, null);
    }
    public static void afterInsert(List<Bundle_Line_Item__c> records){
        Map<Id, Bundle_Line_Item__c> newMap = new Map<Id, Bundle_Line_Item__c>(records);
        rollupBundleLineItems(records, null, newMap);
        setMachineFieldsOnBundle(records, null, newMap);

    }
    public static void beforeUpdate(List<Bundle_Line_Item__c> records, Map<Id,Bundle_Line_Item__c> oldMap){
        setFieldsFromOrderLineItem(records, oldMap, null);
    }
    public static void afterUpdate(List<Bundle_Line_Item__c> records, Map<Id,Bundle_Line_Item__c> oldMap){
        Map<Id, Bundle_Line_Item__c> newMap = new Map<Id, Bundle_Line_Item__c>(records);
        rollupBundleLineItems(records, oldMap, newMap);
        setMachineFieldsOnBundle(records, oldMap, newMap);

    }
    public static void afterDelete(Map<Id,Bundle_Line_Item__c> oldMap){
        rollupBundleLineItems(null, oldMap, null);
    }
    public static void afterUndelete(List<Bundle_Line_Item__c> records){
        Map<Id, Bundle_Line_Item__c> newMap = new Map<Id, Bundle_Line_Item__c>(records);
        rollupBundleLineItems(records, null, newMap);
    }
    

    public static void rollupBundleLineItems(List<Bundle_Line_Item__c> records, Map<Id,Bundle_Line_Item__c> oldMap, Map<Id,Bundle_Line_Item__c> newMap){
        Set<Id> oliIds = new Set<Id>();
        Set<Id> bundleIds = new Set<Id>();
        
        if(records != null){
            for(Bundle_Line_Item__c bli : records){
                oliIds.add(bli.Order_Line_Item__c);
                bundleIds.add(bli.Bundle__c);
            }
        }
        
        if(oldMap != null){
            for(Bundle_Line_Item__c bli : oldMap.values()){
                oliIds.add(bli.Order_Line_Item__c);
                bundleIds.add(bli.Bundle__c);
            }
        }
        
        if(newMap != null){
            for(Bundle_Line_Item__c bli : newMap.values()){
                oliIds.add(bli.Order_Line_Item__c);
                bundleIds.add(bli.Bundle__c);
            }
        }
        
        if(oliIds.size() > 0){
            calculateRollupToOLI(oliIds);
        }
        
        if(bundleIds.size() > 0){
            calculateRollupToBundle(bundleIds);
        }
    }
    

    public static void calculateRollupToOLI(Set<ID> oliIds){
        if(oliIds.size() > 0){
            List<Order_Line_Item__c> oliWithBli = [SELECT Id, Quantity_Manufactured__c, (SELECT Id, Order_Line_Item__c, Quantity__c FROM Bundle_Line_Items__r) FROM Order_Line_Item__c Where Id in: oliIds AND isDeleted = False];
            if(oliWithBli.isEmpty()){return;}
            if(oliWithBli.size() > 0){
                List<Order_Line_Item__c> oliList = new List<Order_Line_Item__c>();
                for(Order_Line_Item__c oli : oliWithBli){
                    decimal totalQuantity = 0;
                    for(Bundle_Line_Item__c bli : oli.Bundle_Line_Items__r){
                        if(bli.Quantity__c != null){
                            totalQuantity = totalQuantity + bli.Quantity__c;
                        }
                    }
                    oli.Quantity_Manufactured__c = totalQuantity;
                    oliList.add(oli);
                }
                if(oliList.size() > 0){
                    update oliList;
                }
            }
        }
    }

    public static void calculateRollupToBundle(Set<ID> bundleIds){
        if(bundleIds.size() > 0){
            List<Bundle__c> bundleWithBli = [SELECT Id, Weight__c, Number_of_Pieces_in_the_Bundle__c, Length_of_Longest_Piece__c, 
                                            (SELECT Id, Order_Line_Item__c, Order_Line_Item__r.Weight_per_UM__c, 
                                                Order_Line_Item__r.Total_Length_in_Inches__c, Quantity__c 
                                            FROM Bundle_Line_Items__r) 
                                            FROM Bundle__c Where Id in: bundleIds AND isDeleted = False];
            if(bundleWithBli.isEmpty()){return;}
            if(bundleWithBli.size() > 0){
                List<Bundle__c> bundleList = new List<Bundle__c>();
                for(Bundle__c bun : bundleWithBli){
                    decimal totalWeight = 0;
                    decimal totalQuantity = 0;
                    decimal maxLinearFoot = 0; // Variable to track longest linear foot
                    for(Bundle_Line_Item__c bli : bun.Bundle_Line_Items__r){
                        if(bli.Quantity__c != null && bli.Order_Line_Item__c != null && bli.Order_Line_Item__r.Weight_per_UM__c != null 
                           && bli.Order_Line_Item__r.Total_Length_in_Inches__c != null) {
                            totalWeight = totalWeight + (bli.Quantity__c * (bli.Order_Line_Item__r.Weight_per_UM__c * ( bli.Order_Line_Item__r.Total_Length_in_Inches__c / 12) ) );
                        }
                        if (bli.Quantity__c != null) {
                                totalQuantity = totalQuantity + bli.Quantity__c;
                            }
                        
                        decimal linearFoot = bli.Order_Line_Item__r.Total_Length_in_Inches__c / 12;
                        if(linearFoot > maxLinearFoot){
                            maxLinearFoot = linearFoot; // Update maxLinearFoot if current linear foot is greater
                            bun.Length_of_Longest_Piece__c = maxLinearFoot;
                        }
                    } 
                    bun.Number_of_Pieces_in_the_Bundle__c = totalQuantity;
                    bun.Weight__c = totalWeight.setScale(2, RoundingMode.HALF_UP);
                    bundleList.add(bun);
                }
                if(bundleList.size() > 0){
                    update bundleList;
                }
            }
        }
    }

    public static void setFieldsFromOrderLineItem(List<Bundle_Line_Item__c> records, Map<Id,Bundle_Line_Item__c> oldMap, Set<Id> orderLineItemIds){
        
        Map<Id,List<Bundle_Line_Item__c>> orderItemIdToBundleLineItemMap = new Map<Id,List<Bundle_Line_Item__c>>();
        Set<Id> bundleLineItemIds = new Set<Id>();
        Boolean needToUpdate = false;
        
        if(oldMap == null && records != null && orderLineItemIds == null){ // before insert
            for(Bundle_Line_Item__c bli : records){
                if(bli.Order_Line_Item__c != null){
                    if(!orderItemIdToBundleLineItemMap.containsKey(bli.Order_Line_Item__c)){
                        orderItemIdToBundleLineItemMap.put(bli.Order_Line_Item__c, new List<Bundle_Line_Item__c>{bli});
                    } else {
                        orderItemIdToBundleLineItemMap.get(bli.Order_Line_Item__c).add(bli);
                    }
                }
            }
        } else if(oldMap != null && records != null && orderLineItemIds == null) { // before update
            for(Bundle_Line_Item__c bli : records){
                if(bli.Order_Line_Item__c != null && bli.Order_Line_Item__c != oldMap.get(bli.Id).Order_Line_Item__c){
                    if(!orderItemIdToBundleLineItemMap.containsKey(bli.Order_Line_Item__c)){
                        orderItemIdToBundleLineItemMap.put(bli.Order_Line_Item__c, new List<Bundle_Line_Item__c>{bli});
                    } else {
                        orderItemIdToBundleLineItemMap.get(bli.Order_Line_Item__c).add(bli);
                    }
                }
            }
        } else if(oldMap == null && records == null && orderLineItemIds != null) { // called from OrderLineItemTriggerHandler
            needToUpdate = true;
            List<Bundle_Line_Item__c> bliList = [SELECT Id, Order_Line_Item__c FROM Bundle_Line_Item__c WHERE Order_Line_Item__c IN :orderLineItemIds];
            for(Bundle_Line_Item__c bli : bliList){
                if(!orderItemIdToBundleLineItemMap.containsKey(bli.Order_Line_Item__c)){
                    orderItemIdToBundleLineItemMap.put(bli.Order_Line_Item__c, new List<Bundle_Line_Item__c>{bli});
                } else {
                    orderItemIdToBundleLineItemMap.get(bli.Order_Line_Item__c).add(bli);
                }
            }
        }

        List<Bundle_Line_Item__c> blisToUpdate = new List<Bundle_Line_Item__c>();
        if(orderItemIdToBundleLineItemMap.size() > 0 ){
            List<Order_Line_Item__c> orderLineItems = [SELECT Id, Order_Line_Description__c FROM Order_Line_Item__c WHERE Id IN :orderItemIdToBundleLineItemMap.keySet()];
            for(Order_Line_Item__c oli : orderLineItems){
                if(oli.Order_Line_Description__c == null){ continue; }
                for(Bundle_Line_Item__c bli : orderItemIdToBundleLineItemMap.get(oli.Id)){
                    Integer result = oli.Order_Line_Description__c.indexOf('Number of Pieces:');
                    if(result != -1){
                        bli.Order_Line_Item_Description__c = oli.Order_Line_Description__c.substring(0, result);
                    } else {
                        bli.Order_Line_Item_Description__c = oli.Order_Line_Description__c;
                    }
                    if(needToUpdate){
                        blisToUpdate.add(bli);
                    }
                }
            }
            if(needToUpdate && blisToUpdate.size() > 0){
                update blisToUpdate;
            }
        }
    }
    public static void setMachineFieldsOnBundle(List<Bundle_Line_Item__c> records, Map<Id,Bundle_Line_Item__c> oldMap, Map<Id,Bundle_Line_Item__c> newMap){
        if(records == null){ return; }
        Set<Id> bundleIds = new Set<Id>();
        for(Bundle_Line_Item__c bli : records){
            // on insert
            if(newMap != null && oldMap == null){
                bundleIds.add(bli.Bundle__c);
            }
            // on update
            if(oldMap != null && (bli.Order_Line_Item__c != oldMap.get(bli.Id).Order_Line_Item__c || bli.Quantity__c != oldMap.get(bli.Id).Quantity__c)) {
                bundleIds.add(bli.Bundle__c);
            }
            // from another trigger
            if(newMap == null && oldMap == null){
                bundleIds.add(bli.Bundle__c);
            }
        }
        if(bundleIds.size() == 0){ return; }

        List<Bundle__c> bundleWithAllBLIS = new List<Bundle__c>([SELECT Id, Machine__c, Pre_Step_Machine__c, Total_Linear_Ft_Used__c,
                                                                    (SELECT Id, Quantity__c, Bundle__c, Order_Line_Item__c, Order_Line_Item__r.Total_Length_in_Inches__c, 
                                                                        Order_Line_Item__r.Work_Order_Number__c, Order_Line_Item__r.Work_Order_Number__r.Machine__c, 
                                                                        Order_Line_Item__r.Work_Order_Number__r.Pre_Step_Machine__c
                                                                    FROM Bundle_Line_Items__r WHERE isDeleted = False) 
                                                                    FROM Bundle__c WHERE Id IN :bundleIds]);
        if(bundleWithAllBLIS.isEmpty() || bundleWithAllBLIS.size() == 0){return;}

        for(Bundle__c bundle : bundleWithAllBLIS){
            bundle.Total_Linear_Ft_Used__c = 0;
            if(bundle.Bundle_Line_Items__r.isEmpty() || bundle.Bundle_Line_Items__r.size() == 0){ continue; }
            for(Bundle_Line_Item__c bli : bundle.Bundle_Line_Items__r){

                if(bli.Bundle__c == null || bli.Order_Line_Item__c == null){ continue; }
                bundle.Machine__c = bli.Order_Line_Item__r.Work_Order_Number__r.Machine__c;
                bundle.Pre_Step_Machine__c = bli.Order_Line_Item__r.Work_Order_Number__r.Pre_Step_Machine__c;

                if(bli.Order_Line_Item__c == null || bli.Order_Line_Item__r.Total_Length_in_Inches__c == null || bli.Quantity__c == null){ continue; }
                decimal totalLinearFtUsed = (bli.Quantity__c * bli.Order_Line_Item__r.Total_Length_in_Inches__c);
                bundle.Total_Linear_Ft_Used__c += totalLinearFtUsed;
            } 
        }

        //Divide by 12 to convert inches to feet
        for(Bundle__c bundle : bundleWithAllBLIS){
            if(bundle.Total_Linear_Ft_Used__c != null){
                bundle.Total_Linear_Ft_Used__c = bundle.Total_Linear_Ft_Used__c / 12;
            }
        }

        if(!bundleWithAllBLIS.isEmpty()){
            update bundleWithAllBLIS;
        }
    }
}