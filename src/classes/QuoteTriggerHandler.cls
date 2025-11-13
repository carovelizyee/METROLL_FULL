public without sharing class QuoteTriggerHandler {
    public static void quoteTriggerBeforeInsert(List<Quote> quotes) {
        setWillCallAddress(quotes, null);
    }
    public static void quoteTriggerBeforeUpdate(List<Quote> quotes, Map<Id, Quote> oldMap) {
        for(Quote quote : quotes) {
            Quote oldQuote = oldMap.get(quote.Id);
            if (oldQuote != null && quote.Status != oldQuote.Status && quote.Status == 'Presented' ) {
                quote.DateIsPresented__c = System.today();
            }
        }
        setWillCallAddress(quotes, oldMap);
        throwErrorForAddress(quotes, oldMap);
    }
    public static void quoteTriggerUpdate(List<Quote> newList, Map<Id,Quote> oldMap) {
        // Roll up to contact - latest quote date
        Set<Id> contactIds = new Set<Id>();
        for(Quote qu : newList){
            if(oldMap == null && qu.ContactId != null){
                contactIds.add(qu.ContactId);
            } else if(oldMap != null && qu.ContactId != oldMap.get(qu.Id).ContactId){
                contactIds.add(qu.ContactId);
                contactIds.add(oldMap.get(qu.Id).ContactId);
            }
        }
        if(contactIds.size()>0){
            List<Contact> toCheck = [SELECT Id, Last_Quote_on_Contact__c, (SELECT Id, CreatedDate FROM Quotes Order By CreatedDate DESC LIMIT 1) FROM Contact Where Id IN :  contactIds ];
            List<Contact> toUpdate = new List<Contact>();
            for(Contact con : toCheck){
                if(con.Quotes != null && con.Quotes.size()>0 && con.Last_Quote_on_Contact__c != con.Quotes[0].CreatedDate){
                    con.Last_Quote_on_Contact__c = con.Quotes[0].CreatedDate;
                    toUpdate.add(con);
                }
            }
            if(toUpdate.size()>0){
                update toUpdate;
            }
        }
    }
    

    public static void SetOverrideDueDate(List<Quote> newList, Map<Id, Quote> oldMap) {

        for (Quote newQuote : newList) {
            Quote oldQuote = oldMap.get(newQuote.Id);

            if (oldQuote.Override_Due_Date__c == null && newQuote.Override_Due_Date__c != null) {
                newQuote.Previous_Due_Date__c = newQuote.Order_Due_Date__c;
                newQuote.Order_Due_Date__c = newQuote.Override_Due_Date__c;
                newQuote.Override_Due_DateTime_Stamped__c = Datetime.now();
            }
        }
    }

    public static void setWillCallAddress(List<Quote> quotes, Map<Id, Quote> oldMap) {
    
        List<Quote> relevantQuotes = new List<Quote>();
        for(Quote q : quotes){
            if((oldMap == null && q.Customer_Pickup_Will_Call__c) ||
               (oldMap != null && !oldMap.get(q.Id).Customer_Pickup_Will_Call__c && q.Customer_Pickup_Will_Call__c)) {
                   relevantQuotes.add(q);
            }
        }
        if(relevantQuotes == null || relevantQuotes.isEmpty()) { return; }
        
        List<Will_Call_Address__mdt> address = Will_Call_Address__mdt.getAll().values();
        if(address.isEmpty()) { return; }
        
        for(Quote quote : relevantQuotes){
            if(oldMap == null || 
               (oldMap != null && (quote.ShippingName != address[0].Ship_To_Name__c ||
                                   quote.ShippingStreet != address[0].Street__c ||
                                   quote.ShippingCity != address[0].City__c ||
                                   quote.ShippingState != address[0].State__c ||
                                   quote.ShippingPostalCode != address[0].Zip_Code__c))) {

            
                quote.ShippingName = address[0].Ship_To_Name__c;
                quote.ShippingStreet = address[0].Street__c;
                quote.ShippingCity = address[0].City__c;
                quote.ShippingState = address[0].State__c;
                quote.ShippingPostalCode = address[0].Zip_Code__c;
            }
        }
    }

    public static void throwErrorForAddress(List<Quote> quotes, Map<Id, Quote> oldMap) {
        if (Label.enablethrowErrorForAddress_Orders!= 'true') {
            return;
        }
            List<Quote> relevantQuotes = new List<Quote>();
        for(Quote q : quotes){
            if(q.Customer_Pickup_Will_Call__c && oldMap != null &&
                (q.ShippingName != oldMap.get(q.Id).ShippingName ||
                q.ShippingStreet != oldMap.get(q.Id).ShippingStreet || 
                q.ShippingCity != oldMap.get(q.Id).ShippingCity ||
                q.ShippingState != oldMap.get(q.Id).ShippingState ||
                q.ShippingPostalCode != oldMap.get(q.Id).ShippingPostalCode)) {
                relevantQuotes.add(q);
            }
        }
        if(relevantQuotes.isEmpty()) { return; }
        List<Will_Call_Address__mdt> address = Will_Call_Address__mdt.getAll().values();
        if(address.isEmpty()) { return; }

        for(Quote quote : relevantQuotes){
            if(quote.ShippingName != address[0].Ship_To_Name__c ||
               quote.ShippingStreet != address[0].Street__c ||
               quote.ShippingCity != address[0].City__c ||
               quote.ShippingState != address[0].State__c ||
               quote.ShippingPostalCode != address[0].Zip_Code__c) {
                quote.addError('Address cannot be changed if the quote is Will-Call.');
            }
        }

    }
   
}