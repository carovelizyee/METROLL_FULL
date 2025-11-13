trigger ProductsTrigger on Product2 (before insert, before update) {
    
    if(Trigger.isBefore){
        if(Trigger.isInsert ){
            System.debug('Product after insert');         // helper text used for debugging purposes.
            ProductTriggerHandler.beforeInsert(Trigger.new);
            ProductTriggerHandler.calcualteProductWeightPerUM(Trigger.new, null);
        }
        if(Trigger.isUpdate){
            System.debug('Product after update');         // helper text used for debugging purposes.
            ProductTriggerHandler.beforeUpdate(Trigger.new, Trigger.oldMap);
            ProductTriggerHandler.calcualteProductWeightPerUM(Trigger.new,Trigger.oldMap);
        }
    }
}