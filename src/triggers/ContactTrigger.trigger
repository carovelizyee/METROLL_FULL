trigger ContactTrigger on Contact (after insert, after update) {
    if (trigger.isafter){
        if (Trigger.isInsert || Trigger.isUpdate) {
            system.debug('in after contact trigger');
			ContactTriggerHandler.aInsertAndUpdate(trigger.new);
        }      
    }    
}