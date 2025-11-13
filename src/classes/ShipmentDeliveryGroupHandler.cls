public class ShipmentDeliveryGroupHandler {
    
    public static void forceUpdatePOLineItem(List<Shipment_Delivery_Group__c> newList,Map<Id,Shipment_Delivery_Group__c> oldMap){
        Set<Id> PoLineItemIds = new Set<Id>();
        Set<Id> RFQIds = new Set<Id>();
        for(Shipment_Delivery_Group__c sdg : newList){
            if(sdg.Other_PO_Line__c != null ){
                PoLineItemIds.add(sdg.Other_PO_Line__c);
            }
            if(sdg.Shipment__c != null ){
                RFQIds.add(sdg.Shipment__c);
            }
        }
        if(PoLineItemIds.size()>0){
            List<Other_PO_Line__c> toUpdateList = [SELECT id, Total_Weight__c, Longest_Length__c,
                                                   (SELECT id, Other_PO_Line__c, Longest_Length_in_This_Group__c,Drop_Group_Weight__c FROM Shipment_Delivery_Groups__r) 
                                                   FROM Other_PO_Line__c WHERE id IN : PoLineItemIds];
            for(Other_PO_Line__c othPOLineItem : toUpdateList){
                Decimal length = 0;
                Decimal weight = 0;
                for(Shipment_Delivery_Group__C sdg : othPOLineItem.Shipment_Delivery_Groups__r){
                    if(sdg.Drop_Group_Weight__c != null){
                        weight= weight + sdg.Drop_Group_Weight__c;
                    }
                    if(sdg.Longest_Length_in_This_Group__c != null && sdg.Longest_Length_in_This_Group__c > length ){
                        length = sdg.Longest_Length_in_This_Group__c;
                    }
                }
                othPOLineItem.Longest_Length__c = length;
                othPOLineItem.Total_Weight__c = weight;
            }
            if(toUpdateList.size()>0){
                update toUpdateList;
            }
        }
        if(RFQIds.size()>0){
            List<Shipment__c> toUpdateList = [SELECT id, Total_Weight_of_the_Load__c, Longest_Length_Item_Inches__c, Longest_Length_Item_Feet__c,
                                                   (SELECT id, Shipment__c, Longest_Length_in_This_Group__c,Drop_Group_Weight__c FROM Shipment_Delivery_Groups__r) 
                                                   FROM Shipment__c WHERE id IN : RFQIds];
            for(Shipment__c ship : toUpdateList){
                Decimal length = 0;
                Decimal weight = 0;
                for(Shipment_Delivery_Group__C sdg : ship.Shipment_Delivery_Groups__r){
                    if(sdg.Drop_Group_Weight__c != null){
                        weight= weight + sdg.Drop_Group_Weight__c;
                    }
                    if(sdg.Longest_Length_in_This_Group__c != null && sdg.Longest_Length_in_This_Group__c > length ){
                        length = sdg.Longest_Length_in_This_Group__c;
                    }
                }
                ship.Longest_Length_Item_Inches__c = length;
                ship.Longest_Length_Item_Feet__c = length/12;
                ship.Total_Weight_of_the_Load__c = weight;
            }
            if(toUpdateList.size()>0){
                update toUpdateList;
            }
        }
        
    }
}