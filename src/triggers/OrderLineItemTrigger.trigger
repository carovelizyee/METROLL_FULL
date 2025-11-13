trigger OrderLineItemTrigger on Order_Line_Item__c (before insert, before update, before delete, after insert, after update,after delete, after undelete) {

    if (Trigger.isAfter && !Boolean.valueOf(label.ShutDownTriggers)) {
        if (Trigger.isInsert) {
            System.debug('OLI after insert');
            OrderLineItemHandler.RollUps(Trigger.new, null);
            OrderLineItemHandler.SortLineItems(Trigger.new, null);
            OrderLineItemHandler.OLIafterTrigger(Trigger.newMap,null);
            OrderLineItemHandler.requiredRoofPitch(Trigger.new,null);
            
            //Check OrderLine Item Status and Update Order Status
            OrderLineItemHandler.AfterInsertUpdateOrderStatus(trigger.new);
            //OrderLineItemHandler.ApplyBulkDiscounts(Trigger.new, null);

        }
        if(Trigger.isUpdate){
            System.debug('OLI after update');
            OrderLineItemHandler.aUpdate(Trigger.new,Trigger.oldMap);
            OrderLineItemHandler.RollUps(Trigger.new, trigger.oldmap);
            OrderLineItemHandler.SortLineItems(Trigger.new, trigger.oldmap);
            OrderLineItemHandler.OLIafterTrigger(Trigger.newMap,trigger.oldmap);
            OrderLineItemHandler.GenerateInvoice(Trigger.new, Trigger.oldMap);
            OrderLineItemHandler.requiredRoofPitch(Trigger.new,Trigger.oldMap);
            //Check OrderLine Item Status and Update Order Status
            OrderLineItemHandler.AfterUpdateUpdateOrderStatus(trigger.new,trigger.oldMap);
            //OrderLineItemHandler.ApplyBulkDiscounts(Trigger.new, Trigger.oldMap);
            OrderLineItemHandler.setFieldsOnBundleLineItems(Trigger.new, Trigger.oldMap);
        }
        
        if (Trigger.isUndelete) {
            System.debug('OLI after undelete');
            OrderLineItemHandler.RollUps(Trigger.new, null);
            OrderLineItemHandler.SortLineItems(Trigger.new, null);
            OrderLineItemHandler.OLIafterTrigger(Trigger.newMap,null);
        }
    }
    if(trigger.isBefore){
        if (Trigger.isInsert) {
            System.debug('OLI before insert');
            OrderLineItemHandler.OLIBeforeTriggerInsert(Trigger.new);
            //OrderLineItemHandler.PieceMarkUpdate(Trigger.new,null);

        }
        if(Trigger.isUpdate){
            System.debug('OLI before update');
            OrderLineItemHandler.OLIBeforeTriggerUpdate(Trigger.new);
            //OrderLineItemHandler.PieceMarkUpdate(Trigger.new,Trigger.oldMap);

        }
        if (Trigger.isUndelete) {
            System.debug('OLI before undelete');
        }
    }
    if(trigger.isAfter){
        if (Trigger.isDelete) {
            System.debug('OLI after delete');
            
            OrderLineItemHandler.SortLineItems(Trigger.old, null);
            OrderLineItemHandler.OLIafterTrigger(Trigger.oldMap,null);
            OrderLineItemHandler.RollUps(Trigger.old, null);
        }
    }
    if(trigger.isBefore){
        if (Trigger.isDelete) {
            // Check the OLI is not invoiced.
            for(Order_Line_Item__c oli : trigger.old){
                if(oli.Invoiced__c){
                    oli.addError('Cannot delete OLI as it has been invoiced.');
                }
            }
        }
    }
}