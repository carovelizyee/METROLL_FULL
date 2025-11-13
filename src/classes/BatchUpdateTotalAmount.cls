global class BatchUpdateTotalAmount implements Database.Batchable<sObject> {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT Id, Total_Amt_Invoiced__c, Order_Contact__c FROM Order';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope) {
        Map<Id, Order> orderMap = new Map<Id, Order>();
        Map<Id, Order> oldOrderMap = new Map<Id, Order>();
        
        for(sObject s : scope) {
            Order o = (Order)s;
            orderMap.put(o.Id, o);
            
        }

        // Call the method from the trigger handler class
        OrderTriggerHandler.orderTotalAmountUpdate(orderMap);
    }
    
    global void finish(Database.BatchableContext BC) {
    }
    
}