global class ClearQuoteOverrideDueDateScheduledBatch implements Schedulable, Database.Batchable<sObject> {

    global static void schedule() {
        System.schedule('Clear Override Due Date Hourly', '0 0 * * * ?', new ClearQuoteOverrideDueDateScheduledBatch());
    }
    
    global void execute(SchedulableContext SC) {
        Database.executeBatch(new ClearQuoteOverrideDueDateScheduledBatch());
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {

        DateTime stamped = DateTime.now().addHours(-24);
        return Database.getQueryLocator('SELECT Id, Previous_Due_Date__c, OwnerId FROM Quote ' +
                                            'WHERE Override_Due_Date__c != NULL AND Override_Due_DateTime_Stamped__c < :stamped ' +
                                                'AND Status != \'Order Generated\'');
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope) {

        List<Quote> quotes = (List<Quote>)scope;

        List<Task> newTasks = new List<Task>();

        for (Quote qu : quotes) {
            qu.Order_Due_Date__c = qu.Previous_Due_Date__c;
            qu.Override_Due_Date__c = null;
            qu.Previous_Due_Date__c = null;
            qu.Override_Due_DateTime_Stamped__c = null;

            Task t = new Task();
            t.WhatId = qu.Id;
            t.OwnerId = qu.OwnerId;
            t.Subject = 'Override Due Date has been cleared';
            t.Description = 'Override Due Date has been cleared out due to quote not being converted in 24 hours since this date was input.';
            newTasks.add(t);
        }

        update quotes;

        insert newTasks;
    }
    
    global void finish(Database.BatchableContext BC) {
    }
}