trigger CoilInventoryTrigger on Coil_Inventory__c (after insert, after update, after delete) {

    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            CoilInventoryTriggerHandler.AfterInsert(Trigger.newMap,null);
            CoilInventoryTriggerHandler.SetCoilIdOnPOLineItem(Trigger.new, null);
        }
        if (Trigger.isUpdate) {
            CoilInventoryTriggerHandler.AfterUpdate(Trigger.new, Trigger.oldMap);
            CoilInventoryTriggerHandler.SetCoilIdOnPOLineItem(Trigger.new, Trigger.old);
        }
        if (Trigger.isDelete) {
            CoilInventoryTriggerHandler.SetCoilIdOnPOLineItem(null, Trigger.old);
        }
    }

}