global class BundleLineItemBackfillBatch implements Database.Batchable<sObject>, Database.Stateful {
    global Map<Id, String> orderItemIdToDescriptionMap = new Map<Id, String>();
    global List<Bundle_Line_Item__c> blisToUpdate = new List<Bundle_Line_Item__c>();

    global Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id, Order_Line_Item__c, Order_Line_Item_Description__c FROM Bundle_Line_Item__c WHERE Order_Line_Item__c != null';
        if(!Test.isRunningTest()){
            query += ' AND CreatedDate >= ' + Label.BundleLineItemBackfillBatch_CreatedDate_Start;
        	query += ' AND CreatedDate <= ' + Label.BundleLineItemBackfillBatch_CreatedDate_End;
        }
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext bc, List<Bundle_Line_Item__c> scope) {
        Set<Id> orderItemIds = new Set<Id>();
        for (Bundle_Line_Item__c bli : scope) {
            orderItemIds.add(bli.Order_Line_Item__c);
        }
        
        // Query order line items in bulk
        List<Order_Line_Item__c> orderLineItems = [SELECT Id, Order_Line_Description__c FROM Order_Line_Item__c WHERE Id IN :orderItemIds];
        for (Order_Line_Item__c oli : orderLineItems) {
            orderItemIdToDescriptionMap.put(oli.Id, oli.Order_Line_Description__c);
        }
        
        for (Bundle_Line_Item__c bli : scope) {
            String description = orderItemIdToDescriptionMap.get(bli.Order_Line_Item__c);
            if (description != null) {
                Integer result = description.indexOf('Number of Pieces:');
                bli.Order_Line_Item_Description__c = (result != -1) ? description.substring(0, result) : description;
                blisToUpdate.add(bli);
            }
        }
        if (!blisToUpdate.isEmpty()) {
            update blisToUpdate;
        }
        System.debug('Updated ' + blisToUpdate.size() + ' Bundle Line Items');
    }

    global void finish(Database.BatchableContext bc) {
    }
}