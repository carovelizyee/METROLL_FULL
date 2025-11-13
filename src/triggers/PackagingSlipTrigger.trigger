trigger PackagingSlipTrigger on Packing_Slip__c (before insert, after insert, before update, after update) {
     
    if (trigger.isAfter) {
        
        if (Trigger.isInsert) {
            PackagingSlipTriggerHandler.AfterInsertUpdateOrderStatus(trigger.new);
        }
        
        if (Trigger.isUpdate) {
            PackagingSlipTriggerHandler.AfterUpdateUpdateOrderStatus(trigger.new,trigger.oldMap);
        }
        
      
    }
}