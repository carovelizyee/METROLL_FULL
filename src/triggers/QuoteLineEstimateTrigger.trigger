trigger QuoteLineEstimateTrigger on Quote_Line_Estimate__c (before Update, after insert, after update, after delete, after undelete) {
    
    if (Trigger.isAfter && !Boolean.valueOf(label.ShutDownTriggers)) {
        if (Trigger.isInsert) {
            QuoteLineEstimateHandler.SortLineItems(Trigger.new);
            QuoteLineEstimateHandler.ApplyBulkDiscounts(Trigger.new, null);
        }
        if(Trigger.isUpdate){
            QuoteLineEstimateHandler.SortLineItems(Trigger.new);
            QuoteLineEstimateHandler.ApplyBulkDiscounts(Trigger.new, Trigger.oldMap);
        }
        if (Trigger.isDelete) {
            QuoteLineEstimateHandler.SortLineItems(Trigger.old);
        }
        if (Trigger.isUndelete) {
            QuoteLineEstimateHandler.SortLineItems(Trigger.new);
        }
    }
    if(Trigger.isBefore){
        if(trigger.isUpdate){
            QuoteLineEstimateHandler.QLEBeforeTriggerUpdate(Trigger.new);
        }
        
    }

}