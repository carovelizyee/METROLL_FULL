global class BatchToUpdateCapaignMember implements Database.Batchable<sObject>{
	global Database.QueryLocator start(Database.BatchableContext BC) {
        if(Test.isRunningTest())
            return Database.getQueryLocator([SELECT Id, Name FROM Contact LIMIT 1]);
         return Database.getQueryLocator([SELECT Id, Name FROM Contact]);
    }
    global void execute(Database.BatchableContext BC, List<Contact> ContactList) {
        ContactTriggerHandler.aInsertAndUpdate(ContactList);
    }
    global void finish(Database.BatchableContext BC) { 
    }
}