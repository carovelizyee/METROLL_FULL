public class EmailMessageTriggerHandler {

    public static void UpdateQuoteStatus(List<EmailMessage> newList) {
        
        Set<Id> eligibleQuoteIds = new Set<Id>();
        for (EmailMessage em : newList) {
            if (em.RelatedToId != null && String.valueof(em.RelatedToId).startsWith('0Q0')) {
                eligibleQuoteIds.add(em.RelatedToId);
            }
        }
        
        if (eligibleQuoteIds.size() > 0) {
            List<Quote> quotes = [SELECT Id, Status, (SELECT Id FROM QuoteDocuments) FROM Quote WHERE Id IN :eligibleQuoteIds];

            for (Quote q : quotes) {
                q.Send_First_Follow_Up_Email__c = System.now().addHours(24);
                if (q.Status == 'Draft') {
                    q.Status = 'Presented';
                }
            }

            update quotes;
        }
    }

}