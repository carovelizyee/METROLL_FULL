/**
 * Created by cveli on 2/19/2025.
 */

public with sharing class PurchaseOrderItemsController {

    @AuraEnabled(Cacheable=true)
    public static List<Product_PO_Line__c> getOrderLineItems(String purchaseOrderId) {
        System.debug('getOrderLineItems');
        System.debug('purchaseOrderId: ' + purchaseOrderId);
        /*try {*/
            Set<Id> orderLineItemsIds = new Set<Id>();
            List<Product_PO_Line__c> items = [SELECT Id, Name, Material_Name__c, Material_Name_fx__c, Qty_Ordered__c, NET_Qty_on_Order__c, Unit_Price__c, U_M__c,  Line_Item_Total__c, PO_Line_Status__c,
                    Description__c, OLI_Id__c
            FROM Product_PO_Line__c
            WHERE Metroll_PO_Number__c = :purchaseOrderId
            //AND PO_Line_Status__c = 'Ordered'
            //AND OLI_Id__c != NULL
            AND NET_Qty_on_Order__c >0
            ORDER BY Name
            LIMIT 20 ];


            for(Product_PO_Line__c productPOLine:  items) {
                if(String.isNotBlank(productPOLine.OLI_Id__c)) {
                    orderLineItemsIds.add(productPOLine.OLI_Id__c);
                }
            }

            List<Order_Line_Item__c> orderLineItems = [SELECT Id, Name, Order_Line_Description__c, Sort_Order__c,
                                                                valMaterial_Name__c, Qty_Ordered__c, Sales_Price__c, Line_Item_Total__c, Num_Qty_of_Pieces__c, Outsourced_Product__c,
                                                                U_M__c
                                                        FROM Order_Line_Item__c
                                                        WHERE Id IN :orderLineItemsIds];
            Set<Id> validOrderLineItemsIds = new Set<Id>();
            for(Product_PO_Line__c productPOLine:  items){
                for(Order_Line_Item__c orderLineItem: orderLineItems) {
                    if(productPOLine.OLI_Id__c == orderLineItem.Id) {
                        validOrderLineItemsIds.add(productPOLine.OLI_Id__c);
                        orderLineItemsIds.add(productPOLine.OLI_Id__c);

                        if (orderLineItem.Outsourced_Product__c == true && orderLineItem.Num_Qty_of_Pieces__c != null) {
                            productPOLine.UseNumOfPieces__c = true;
                            productPOLine.NumOfPiecesToReceive__c = productPOLine.NET_Qty_on_Order__c / (productPOLine.Qty_Ordered__c / orderLineItem.Num_Qty_of_Pieces__c);
                            productPOLine.NumOfPiecesToReceive__c = Math.round(productPOLine.NumOfPiecesToReceive__c);
                            productPOLine.OriginalNumOfPiecesToReceive__c = orderLineItem.Num_Qty_of_Pieces__c;
                        }
                        else if(orderLineItem.U_M__c == 'LF' && orderLineItem.Num_Qty_of_Pieces__c != null) {
                            productPOLine.UseNumOfPieces__c = true;
                            productPOLine.NumOfPiecesToReceive__c = productPOLine.NET_Qty_on_Order__c / (productPOLine.Qty_Ordered__c / orderLineItem.Num_Qty_of_Pieces__c);
                            productPOLine.NumOfPiecesToReceive__c = Math.round(productPOLine.NumOfPiecesToReceive__c);
                            productPOLine.OriginalNumOfPiecesToReceive__c = orderLineItem.Num_Qty_of_Pieces__c;
                        }
                        else{
                            productPOLine.UseNumOfPieces__c = false;
                            productPOLine.OriginalNumOfPiecesToReceive__c = null;
                        }
                    }
                }
            }
            for(Product_PO_Line__c productPOLine:  items){
                productPOLine.OLIIsInvalid__c = false;
                if(String.isNotBlank(productPOLine.OLI_Id__c) && !validOrderLineItemsIds.contains(productPOLine.OLI_Id__c)){
                    productPOLine.OLI_Id__c = '';
                    productPOLine.OLIIsInvalid__c = true;
                }
            }
            System.debug('returned items');
            System.debug(items);
            return items;
        /*} catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }*/
    }

    @AuraEnabled(Cacheable=true)
    public static List<PurchaseOrderDraftValues> getOrderLineItems2(String purchaseOrderId) {
        System.debug('getOrderLineItems');
        System.debug('purchaseOrderId: ' + purchaseOrderId);
        List<PurchaseOrderDraftValues> productPOLines = new List<PurchaseOrderDraftValues>();
        Set<Id> orderLineItemsIds = new Set<Id>();

        try {
            for(Product_PO_Line__c productPOLine: [SELECT Id, Name, Material_Name__c, Material_Name_fx__c, Qty_Ordered__c, NET_Qty_on_Order__c, Unit_Price__c, U_M__c,  Line_Item_Total__c, PO_Line_Status__c,
                                                        Description__c, OLI_Id__c
                                                    FROM Product_PO_Line__c
                                                    WHERE Metroll_PO_Number__c = :purchaseOrderId
                                                    //AND PO_Line_Status__c = 'Ordered'
                                                    AND NET_Qty_on_Order__c >0
                                                    ORDER BY Name]) {
                PurchaseOrderDraftValues item = new PurchaseOrderDraftValues( productPOLine );
                productPOLines.add(item);
                if(String.isNotBlank(productPOLine.OLI_Id__c)) {
                    orderLineItemsIds.add(productPOLine.OLI_Id__c);
                }
            }
            List<Order_Line_Item__c> orderLineItems = [SELECT Id, Name, Order_Line_Description__c, Sort_Order__c,
                                                        valMaterial_Name__c, Qty_Ordered__c, Sales_Price__c, Line_Item_Total__c, Num_Qty_of_Pieces__c, Outsourced_Product__c
                                                    FROM Order_Line_Item__c
                                                    WHERE Id IN :orderLineItemsIds];
            for(PurchaseOrderDraftValues productPOLine: productPOLines) {
                for(Order_Line_Item__c orderLineItem: orderLineItems) {
                    if(productPOLine.OLI_Id == orderLineItem.Id) {
                        productPOLine.isOutsourced = orderLineItem.Outsourced_Product__c;
                        if (orderLineItem.Outsourced_Product__c == true) {
                            productPOLine.numOfPieces = orderLineItem.Num_Qty_of_Pieces__c;
                        }
                    }
                }
            }

            return productPOLines;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }




    public static List<Product_PO_Line__c> getOLI(String purchaseOrderId) {
        return getOrderLineItems(purchaseOrderId);
    }

   /* public class ProductPOLine {
        @AuraEnabled public String Id { get; set; }
        @AuraEnabled public String OLI_Id { get; set; }
        @AuraEnabled public String Name { get; set; }
        @AuraEnabled public Id Material_Name { get; set; }
        @AuraEnabled public String Material_Name_fx { get; set; }
        @AuraEnabled public Decimal Qty_Ordered { get; set; }
        @AuraEnabled public Decimal NET_Qty_on_Order { get; set; }
        @AuraEnabled public Decimal Unit_Price { get; set; }
        @AuraEnabled public String U_M { get; set; }
        @AuraEnabled public Decimal Line_Item_Total { get; set; }
        @AuraEnabled public String PO_Line_Status { get; set; }
        @AuraEnabled public String Description { get; set; }
        @AuraEnabled public Decimal numOfPieces { get; set; }
        @AuraEnabled public Boolean isOutsourced { get; set; }

        public ProductPOLine(Product_PO_Line__c poLine){
            this.Id = poLine.Id;
            this.OLI_Id = poLine.OLI_Id__c;
            this.Name = poLine.Name;
            this.Material_Name = poLine.Material_Name__c;
            this.Material_Name_fx = poLine.Material_Name_fx__c;
            this.Qty_Ordered = poLine.Qty_Ordered__c;
            this.NET_Qty_on_Order = poLine.NET_Qty_on_Order__c;
            this.Unit_Price = poLine.Unit_Price__c;
            this.U_M = poLine.U_M__c;
            this.Line_Item_Total = poLine.Line_Item_Total__c;
            this.PO_Line_Status = poLine.PO_Line_Status__c;
            this.Description = poLine.Description__c;
            //this.numOfPieces = poLine.Qty_Ordered__c / poLine.Material_Name__c.Pieces_per_Unit__c;
        }
    }*/
}