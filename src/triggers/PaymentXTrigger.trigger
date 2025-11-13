trigger PaymentXTrigger on pymt__PaymentX__c (after insert, after update, after delete, after undelete) {
    if(trigger.isAfter){
        if(trigger.isInsert){
            PaymentXTriggerHandler.RollUps(trigger.new);
        }
        if(trigger.isUpdate){
            PaymentXTriggerHandler.RollUps(trigger.new);
        }
    }
    if(trigger.isDelete){
        PaymentXTriggerHandler.RollUps(trigger.old);
    }
    if(trigger.isUndelete){
        PaymentXTriggerHandler.RollUps(trigger.new);
    }
}