trigger ContentDocumentLinkTrigger on ContentDocumentLink (before insert) {

    if(Trigger.isBefore && Trigger.isInsert) {
        ContentDocumentLinkTriggerHandler.beforeInsert(Trigger.new);
    }


}