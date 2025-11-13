trigger AccountTrigger on Account (before insert,before update) {
    if(Trigger.isbefore && !Boolean.valueOf(label.ShutDownTriggers)){
        if(Trigger.isInsert){
            System.debug('Account before insert');
            AccountTriggerHandler.UpdateAccountStatus(Trigger.new,null);
        }
        if(Trigger.isUpdate){
            System.debug('Account before update');
            AccountTriggerHandler.UpdateAccountStatus(Trigger.new,Trigger.oldMap);
        }
    }
    if(Trigger.isAfter && !Boolean.valueOf(label.ShutDownTriggers)){
        if(Trigger.isInsert){
            
        }
        if(Trigger.isUpdate){
            
        }
    }

}