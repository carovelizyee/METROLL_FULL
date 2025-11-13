trigger CoilRequirementTrigger on Coil_Requirement__c (before update,after insert, after update, after delete, after undelete) {
    
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            CoilRequirementTriggerHandler.forceWorkOrderUpdates(Trigger.newMap,null);
            CoilRequirementTriggerHandler.RollUps(Trigger.new);
        }
        if(Trigger.isUpdate){
            CoilRequirementTriggerHandler.forceWorkOrderUpdates(Trigger.newMap, Trigger.oldMap);
            CoilRequirementTriggerHandler.RollUps(Trigger.new);
        }
    }
    if(Trigger.isAfter){
        if(Trigger.isdelete){
            CoilRequirementTriggerHandler.forceWorkOrderUpdates(Trigger.oldMap, Trigger.oldMap);
            CoilRequirementTriggerHandler.RollUps(Trigger.old);
        }
    }
    if(trigger.isUndelete){
        CoilRequirementTriggerHandler.forceWorkOrderUpdates(Trigger.newMap,null);
        CoilRequirementTriggerHandler.RollUps(Trigger.new);
    }
    if(trigger.isBefore){
        if(trigger.isUpdate){
            CoilRequirementTriggerHandler.resetForceBooleanUpdate(trigger.new);
        }
    }

}