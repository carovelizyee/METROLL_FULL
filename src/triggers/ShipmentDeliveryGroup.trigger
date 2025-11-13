trigger ShipmentDeliveryGroup on Shipment_Delivery_Group__c (after insert, after update, after delete) {
    if(trigger.isAfter){
        if(trigger.isInsert){
            ShipmentDeliveryGroupHandler.forceUpdatePOLineItem(trigger.new,null);
        } 
        if(trigger.isUpdate){
            ShipmentDeliveryGroupHandler.forceUpdatePOLineItem(trigger.new,trigger.oldmap);
        }
        if(trigger.isDelete){
            ShipmentDeliveryGroupHandler.forceUpdatePOLineItem(trigger.old,null);
        }
    }
}