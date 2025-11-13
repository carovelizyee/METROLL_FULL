trigger WorkOrderTrigger on WorkOrder__c (before update,before insert,after update,after insert,after undelete, after delete) {

    if (Trigger.isBefore && !Boolean.valueOf(label.ShutDownTriggers)) {
        if (Trigger.isUpdate) {
            // for(WorkOrder__c wo : Trigger.new)
            WorkOrderTriggerHandler.UpdateWorkOrderStatus(Trigger.newMap,Trigger.oldMap);
           
            WorkOrderTriggerHandler.updateDeliveryArea(Trigger.new);
            
        }
        if (Trigger.isInsert) {
            WorkOrderTriggerHandler.updateDeliveryArea(Trigger.new);          
        }
        
    }
    if(Trigger.isDelete){
        WorkOrderTriggerHandler.RollUps(Trigger.old,null);
        WorkOrderTriggerHandler.processReshedulingOnDelete(Trigger.old);
    }
    
    if (Trigger.isAfter && !Boolean.valueOf(label.ShutDownTriggers)) {
        Id manufacturedRecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        Id nonManufacturedRecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Non-Manufactured').getRecordTypeId();
        Id outsourcedRecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Outsourced').getRecordTypeId();
        Id stockKeepingRecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Stock Keeping').getRecordTypeId();
        if (Trigger.isUpdate) {
            WorkOrderTriggerHandler.processReshedulingOnChangeStatusToCancelled(Trigger.new, Trigger.oldMap);
            WorkOrderTriggerHandler.processReshedulingOnDueDateChanged(Trigger.new, Trigger.oldMap);
            WorkOrderTriggerHandler.RollUps(Trigger.new, Trigger.oldMap);
            List<WorkOrder__c> wosToUpdate = new List<WorkOrder__c>();
            List<WorkOrder__c> wosKeepingInventory = new List<WorkOrder__c>();
            for (WorkOrder__c wo : Trigger.new) {
                if (wo.RecordTypeId == manufacturedRecordTypeId || wo.RecordTypeId == nonManufacturedRecordTypeId || wo.RecordTypeId == outsourcedRecordTypeId) {
                    if (wo.Status__c == 'Completed' && wo.Status__c != Trigger.oldMap.get(wo.Id).Status__c) {
                        wosToUpdate.add(wo);
                    } else if (wo.Date_Order_Released__c != null && wo.Date_Order_Released__c != Trigger.oldMap.get(wo.Id).Date_Order_Released__c) {
                        wosToUpdate.add(wo);
                    }
                } else if (wo.RecordTypeId == stockKeepingRecordTypeId) {
                    wosKeepingInventory.add(wo);
                }
            }

            if (!wosToUpdate.isEmpty()) {
                WorkOrderTriggerHandler.updateRelatedOLI(wosToUpdate);
            }
            if (!wosToUpdate.isEmpty()) {
                WorkOrderTriggerHandler.updateInventory(wosToUpdate);
            }
        }                     
        
        if(Trigger.isInsert){
            WorkOrderTriggerHandler.processReshedulingAfterInsert(Trigger.new);
            WorkOrderTriggerHandler.RollUps(Trigger.new,null);
            List<WorkOrder__c> wosToUpdate = new List<WorkOrder__c>();
            List<WorkOrder__c> wosKeepingInventory = new List<WorkOrder__c>();
            for (WorkOrder__c wo : Trigger.new) {
                if (wo.RecordTypeId == manufacturedRecordTypeId || wo.RecordTypeId == nonManufacturedRecordTypeId || wo.RecordTypeId == outsourcedRecordTypeId) {
                    if (wo.Status__c == 'Completed' && wo.Status__c != Trigger.oldMap.get(wo.Id).Status__c) {
                        wosToUpdate.add(wo);
                    } else if (wo.Date_Order_Released__c != null && wo.Date_Order_Released__c != Trigger.oldMap.get(wo.Id).Date_Order_Released__c) {
                        wosToUpdate.add(wo);
                    }
                } else if (wo.RecordTypeId == stockKeepingRecordTypeId) {
                    wosKeepingInventory.add(wo);
                }
            }

            if (!wosToUpdate.isEmpty()) {
                WorkOrderTriggerHandler.updateRelatedOLI(wosToUpdate);
            }
            if (!wosToUpdate.isEmpty()) {
                WorkOrderTriggerHandler.updateInventory(wosToUpdate);
            }
        }
        if(Trigger.isundelete){
            WorkOrderTriggerHandler.RollUps(Trigger.new,null);
        }
    }
}