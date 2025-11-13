public class QuoteLineEstimateHandler {
    
    public static void SortLineItems(List<Quote_Line_Estimate__c> olisList) {
        
        Set<Id> quoteIds = new Set<Id>();
        for (Quote_Line_Estimate__c qle : olisList) {
            quoteIds.add(qle.Quote__c);
        }
        
        SortLineItems(quoteIds);
    }
    
    public static void SortLineItems(Set<Id> quoteIds) {
        
        List<Quote> Quotes = [SELECT Id, 
                              (SELECT Id, Product__r.Family, Total_Length_in_Inches__c,Item_Ordered__c, valQty__c, Sort_Order__c 
                               FROM Quote_Line_Estimates__r ORDER BY Item_Ordered__c) 
                              FROM Quote WHERE Id IN :quoteIds AND Disable_Automatic_Line_Sorting__c = false];
        if(Quotes.size()>0){
            
            List<Quote_Line_Estimate__c> toUpdate = new List<Quote_Line_Estimate__c>();
            
            for (Quote quo : Quotes) {
                List<OLIWrapper> items = new List<OLIWrapper>();
                for (Quote_Line_Estimate__c ole : quo.Quote_Line_Estimates__r) {
                    items.add(new OLIWrapper(ole));
                }
                items.sort();
                integer i = 1;
                for (OLIWrapper item : items) {
                    if (item.ole.Sort_Order__c != i) {
                        item.ole.Sort_Order__c = i;
                        toUpdate.add(item.ole);
                    }
                    i++;
                }
            }
            
            if (toUpdate.size() > 0)
                update toUpdate;
        }
        List<Quote> quotesSortOff = [SELECT Id, 
                              (SELECT Id, Product__r.Family, Total_Length_in_Inches__c,Item_Ordered__c, valQty__c, Sort_Order__c 
                               FROM Quote_Line_Estimates__r ORDER BY Item_Ordered__c) 
                              FROM Quote WHERE Id IN :quoteIds AND Disable_Automatic_Line_Sorting__c = true];
        if(quotesSortOff.size()>0){
            List<Quote_Line_Estimate__c> toUpdate = new List<Quote_Line_Estimate__c>();
            
            for(Quote ord : quotesSortOff){
                Decimal sortOrderNumber = 0;
                for (Quote_Line_Estimate__c ole : ord.Quote_Line_Estimates__r) {
                    if(sortOrderNumber<ole.Sort_Order__c){
                        sortOrderNumber = ole.Sort_Order__c;
                    }
                }
                sortOrderNumber++;
                for (Quote_Line_Estimate__c ole : ord.Quote_Line_Estimates__r) {
                    if(ole.Sort_Order__c == null){
                        ole.Sort_Order__c = sortOrderNumber;
                        sortOrderNumber++;
                        toUpdate.add(ole);
                    }
                }
            }
            if (toUpdate.size() > 0)
                update toUpdate;
        }
    }
    
    private static Map<String, decimal> familyOrderPrivate;
    public static Map<String, decimal> familyOrder {
        get {
            if (familyOrderPrivate == null) {
                familyOrderPrivate = new Map<String, decimal>();
                for (Product_Family_Order__mdt mdt : [SELECT Family__c, Order__c FROM Product_Family_Order__mdt]) {
                    familyOrderPrivate.put(mdt.Family__c, mdt.Order__c);
                }
            }
            return familyOrderPrivate;
        }
    }
    
    private class OLIWrapper implements Comparable {
        public Quote_Line_Estimate__c ole { get; set; }
        
        public OLIWrapper(Quote_Line_Estimate__c ole) {
            this.ole = ole;
        }
        
        public Integer compareTo(Object compareTo) {
            OLIWrapper comp = (OLIWrapper)compareTo;
            
            decimal thisFamilyOrder = familyOrder.containsKey(this.ole.Product__r.Family) ? familyOrder.get(this.ole.Product__r.Family) : 1000;
            decimal compFamilyOrder = familyOrder.containsKey(comp.ole.Product__r.Family) ? familyOrder.get(comp.ole.Product__r.Family) : 1000;
            if (thisFamilyOrder > compFamilyOrder) return 1;
            if (thisFamilyOrder < compFamilyOrder) return -1;
            
            
            String thisColor = this.ole.Item_Ordered__c != null  ? this.ole.Item_Ordered__c : 'a';
            String compColor = comp.ole.Item_Ordered__c != null  ? comp.ole.Item_Ordered__c : 'a';
            Integer comparisonResult = thisColor.compareTo(compColor);
            if (comparisonResult < 0) return -1;
            if (comparisonResult > 0) return 1;
        
            
            decimal thisLength = this.ole.Total_Length_in_Inches__c != null && this.ole.Total_Length_in_Inches__c != 0 ? this.ole.Total_Length_in_Inches__c : this.ole.valQty__c;
            decimal compLength = comp.ole.Total_Length_in_Inches__c != null && comp.ole.Total_Length_in_Inches__c != 0 ? comp.ole.Total_Length_in_Inches__c : comp.ole.valQty__c;
            if (thisLength > compLength) return -1;
            if (thisLength < compLength) return 1;
            
            return 0;
        }
        
    }
    private static final ID CUSTOMTRIM = Schema.SObjectType.Quote_Line_Estimate__c.getRecordTypeInfosByName().get('CUSTOMTRIM').getRecordTypeId();
    public static void QLEBeforeTriggerUpdate(List<Quote_Line_Estimate__c> newList) {
        Set<Id> quoteIds = new Set<Id>();
        Set<Id> prdIds = new Set<Id>();
        for(Quote_Line_Estimate__c qle : newList){
            if(qle.Sales_Price__c != null && qle.Quote__c != null && qle.Product__c != null && qle.OneTimeUpdate__c && qle.Sales_Price__c != 0){
                quoteIds.add(qle.Quote__c);
            }
            if(qle.RecordTypeId == CUSTOMTRIM){
                prdIds.add(qle.Product__c);
            }
        }
        if(quoteIds.size()>0){
            List<Quote> quoteList = [SELECT id, AccountId FROM Quote WHERE Id IN: quoteIds];
            Set<Id> AccIds = new Set<Id>();
            Map<Id,Id> quotoAccIds = new Map<Id,Id>();
            for(Quote quo : quoteList){
                if(quo.AccountId != null){
                    AccIds.add(quo.AccountId);
                    quotoAccIds.put(quo.id,quo.AccountId);
                }
            }
            if(AccIds.size()>0){
                Map<Id,Account> mapAccounts = new Map<Id,Account>([SELECT id,(SELECT id, Account__c, Product_Name__c, Reduce_Price_by__c FROM Price_Product_Overrides__r) FROM Account WHERE Id IN: Accids]);
                for(Quote_Line_Estimate__c qle : newList){
                    if(qle.Sales_Price__c != null && qle.Sales_Price__c != 0 && qle.Quote__c != null && qle.Product__c != null ){
                        if(mapAccounts != null && qle.Quote__c != null && quotoAccIds != null && quotoAccIds.get(qle.Quote__c) != null && mapAccounts.get(quotoAccIds.get(qle.Quote__c)) != null){
                            Account acc = mapAccounts.get(quotoAccIds.get(qle.Quote__c));
                            if(acc.Price_Product_Overrides__r != null && acc.Price_Product_Overrides__r.size()>0){
                                for(Product_Price_Override__c ppo : acc.Price_Product_Overrides__r){
                                    if(ppo.Product_Name__c == qle.Product__c){
                                        if(qle.Sales_Price__c != null && qle.OneTimeUpdate__c){
                                            qle.Sales_Price__c = qle.Sales_Price__c - (qle.Sales_Price__c * ppo.Reduce_Price_by__c/100);
                                            
                                        }
                                    }
                                }
                            }
                            qle.OneTimeUpdate__c = false;
                        }
                    }
                    
                }
            }
            
        }
        if(prdIds.size()>0){
                Map<Id,Product2> mapProducts = new Map<Id,Product2>([SELECT id, Raw_Material_Assigned__c,Raw_Material_Assigned__r.Coil_Gauge__c FROM Product2 WHERE Id IN: prdIds]);
                Map<String,Gauge_Thickness__c> gaugeThicknessMasterMap = new Map<String,Gauge_Thickness__c>();
                for(Gauge_Thickness__c gauge: [SELECT id, Name, Thickness_In_Inch__c FROM Gauge_Thickness__c]){
                    gaugeThicknessMasterMap.put(gauge.name,gauge);
                }
                for(Quote_Line_Estimate__c qle : newList){
                    if(qle.RecordTypeId == CUSTOMTRIM && mapProducts.get(qle.Product__c) != null && mapProducts.get(qle.Product__c).Raw_Material_Assigned__c != null){
                        Gauge_Thickness__c gaugeThick = new Gauge_Thickness__c();
                        if(gaugeThicknessMasterMap != null && mapProducts.get(qle.Product__c).Raw_Material_Assigned__r.Coil_Gauge__c != null 
                           && gaugeThicknessMasterMap.get(mapProducts.get(qle.Product__c).Raw_Material_Assigned__r.Coil_Gauge__c) != null){
                               gaugeThick = gaugeThicknessMasterMap.get(mapProducts.get(qle.Product__c).Raw_Material_Assigned__r.Coil_Gauge__c);
                               qle.Weight_per_UM__c = gaugeThick.Thickness_In_Inch__c * 40.8 * (Decimal.ValueOf(qle.Custom_Trim_Girth__c) / 12 ) ;
                           }
                    }
                }
            }
    }

    public static void ApplyBulkDiscounts(List<Quote_Line_Estimate__c> newList, Map<Id, Quote_Line_Estimate__c> oldMap) {

        Set<Id> quoteIds = new Set<Id>();
        for (Quote_Line_Estimate__c newQLE : newList) {
            if (oldMap == null) {
                if (newQLE.Total_Length_in_Inches__c != null && newQLE.Num_Qty_of_Pieces__c != null && newQLE.Product__c != null) {
                    quoteIds.add(newQLE.Quote__c);
                }
            } else {
                Quote_Line_Estimate__c oldQLE = oldMap.get(newQLE.Id);
                Boolean somethingChanged = newQLE.Total_Length_in_Inches__c != oldQLE.Total_Length_in_Inches__c || 
                                           newQLE.Num_Qty_of_Pieces__c != oldQLE.Num_Qty_of_Pieces__c || 
                                           newQLE.Product__c != oldQLE.Product__c;
                if (somethingChanged) {
                    quoteIds.add(newQLE.Quote__c);
                }
            }
        }

        if (quoteIds.size() > 0) {
            ApplyBulkDiscounts(quoteIds);
        }
    }

    public static void ApplyBulkDiscounts(Set<Id> quoteIds) {
                            
        // Extract discount metadata
        Map<String, List<Bulk_Discount__mdt>> discountsMap = new Map<String, List<Bulk_Discount__mdt>>();
        for (Bulk_Discount__mdt mdt : Bulk_Discount__mdt.getAll().values()) {
            if (!discountsMap.containsKey(mdt.Product_Family__c)) {
                discountsMap.put(mdt.Product_Family__c, new List<Bulk_Discount__mdt>());
            }
            discountsMap.get(mdt.Product_Family__c).add(mdt);
        }

        // Extract quotes with line items
        List<Quote> quotes = [SELECT Id, CreatedBy.ContactId,
                                    (SELECT Id, Total_Length_in_Inches__c, Num_Qty_of_Pieces__c, Discount__c,
                                            Product__r.Family, Product__r.Raw_Material_Assigned__c
                                        FROM Quote_Line_Estimates__r)
                                FROM Quote WHERE Id IN :quoteIds];

        // List of line items we will update
        List<Quote_Line_Estimate__c> qlesToUpdate = new List<Quote_Line_Estimate__c>();

        for (Quote quote : quotes) {

            if (quote.CreatedBy.ContactId != null || Test.isRunningTest()) {
                // Group the items by material
                Map<Id, List<Quote_Line_Estimate__c>> lineItemsMap = new Map<Id, List<Quote_Line_Estimate__c>>();

                for (Quote_Line_Estimate__c qle : quote.Quote_Line_Estimates__r) {
                    if (qle.Product__r?.Family != null && qle.Product__r?.Raw_Material_Assigned__c != null) {
                        if (!lineItemsMap.containsKey(qle.Product__r.Raw_Material_Assigned__c)) {
                            lineItemsMap.put(qle.Product__r.Raw_Material_Assigned__c, new List<Quote_Line_Estimate__c>());
                        }
                        lineItemsMap.get(qle.Product__r.Raw_Material_Assigned__c).add(qle);
                    }
                }

                // For each material
                for (Id materialId : lineItemsMap.keySet()) {

                    string family = lineItemsMap.get(materialId)[0].Product__r.Family;
                    system.debug(family);
                    // If there are discounts for this family
                    if (discountsMap.containsKey(family)) {

                        // Calculate the total number of feet
                        decimal total = 0;
                        for (Quote_Line_Estimate__c qle : lineItemsMap.get(materialId)) {
                            decimal current = (qle.Num_Qty_of_Pieces__c == null ? 0 : qle.Num_Qty_of_Pieces__c) *
                                            (qle.Total_Length_in_Inches__c == null ? 0 : qle.Total_Length_in_Inches__c / 12);
                            total += current;
                        }
                        System.debug(total);
                        // Find a discount percent to use
                        Bulk_Discount__mdt discountUsed = null;
                        for (Bulk_Discount__mdt mdt : discountsMap.get(family)) {
                            if (mdt.Linear_Feet__c <= total) {
                                if (discountUsed == null || mdt.Linear_Feet__c > discountUsed.Linear_Feet__c) {
                                    discountUsed = mdt;
                                }
                            }
                        }
                        system.debug(discountUsed);
                        // Which line items need to be updated?
                        if (discountUsed != null) {
                            for (Quote_Line_Estimate__c qle : lineItemsMap.get(materialId)) {
                                if (qle.Discount__c != discountUsed.Discount__c) {
                                    qle.Discount__c = discountUsed.Discount__c;
                                    qlesToUpdate.add(qle);
                                }
                            }
                        }
                    }
                }
            }
        }

        if (qlesToUpdate.size() > 0) {
            update qlesToUpdate;
        }
    }
}