/**
 * Created by cveli on 2/19/2025.
 */

public with sharing class OrderItemController {
    @AuraEnabled (cacheable=true)
    public static List<Account> retrieveAccounts() {
        return [
                SELECT Id, Name, Type, BillingCountry, Industry, Email__c
                FROM Account
                LIMIT 2000
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<Order_Line_Item__c> getOrderLineItems(String orderId, String productType, Integer limitRows) {
        Boolean isOutsource = String.isBlank(productType) || productType == 'outsource';
        if(limitRows == 0 || limitRows == null) {
            limitRows = 20;
        }
        System.debug('limitrows');
        System.debug(limitRows);

        try {

            List<Order_Line_Item__c> items;
            if( isOutsource ) {
                items = [
                        SELECT Id, Name, Order_Line_Description__c, Sort_Order__c,
                                valMaterial_Name__c, Qty_Ordered__c, Sales_Price__c, Line_Item_Total__c, ProductID__r.Family, Product_Family__c
                        FROM Order_Line_Item__c
                        WHERE Order__c = :orderId
                        //AND Create_PO__c = TRUE
                        AND PO_Created__c = FALSE
                        AND Order_Line_WO_Status__c = 'Pending Work Order'
                        AND (ProductID__r.Outsourced_Product__c = :isOutsource OR ProductID__r.Family = 'ACCESSORIES')
                        ORDER BY Sort_Order__c
                        //LIMIT :limitRows
                ];
            }
            else{
                items = [
                        SELECT Id, Name, Order_Line_Description__c, Sort_Order__c,
                                valMaterial_Name__c, Qty_Ordered__c, Sales_Price__c, Line_Item_Total__c, ProductID__r.Family, Product_Family__c
                        FROM Order_Line_Item__c
                        WHERE Order__c = :orderId
                        //AND Create_PO__c = TRUE
                        AND PO_Created__c = FALSE
                        AND Order_Line_WO_Status__c = 'Pending Work Order'
                        AND (ProductID__r.Outsourced_Product__c = :isOutsource AND ProductID__r.Family != 'ACCESSORIES')
                        ORDER BY Sort_Order__c
                        //LIMIT :limitRows
                ];
            }

            System.debug('items');
            System.debug(items);
            return items;
            //return new OrderItemResult(items, totalRecords);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}