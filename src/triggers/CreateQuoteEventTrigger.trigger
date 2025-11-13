trigger CreateQuoteEventTrigger on CreateQuote__e (after insert) {
if(trigger.isAfter){
    if(trigger.isInsert)
        CreateQuoteEventTriggerHandler.quoteTriggerCreate(trigger.new);
        }
}