public class QuoteLineEstimateButton {
    @InvocableMethod(category='Quote')
    public static void sendQuoteLineEstimate(List<Id> quoteId){
        
        Set<Id> quoteIds = new Set<Id>();
        for(ID ids : quoteId){
            quoteIds.add(ids);
        }
        QuoteLineEstimateHandler.SortLineItems(quoteIds);
        
    }

}