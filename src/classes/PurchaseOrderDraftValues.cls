/**
 * Created by cveli on 2/28/2025.
 */

public with sharing class PurchaseOrderDraftValues {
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
    @AuraEnabled public Decimal value_QtyReceived { get; set; }

    public PurchaseOrderDraftValues(Product_PO_Line__c poLine){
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
}