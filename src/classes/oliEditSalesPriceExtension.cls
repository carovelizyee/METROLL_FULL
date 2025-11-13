public class oliEditSalesPriceExtension {
    
    public boolean showEditSalesPrice {get; set;}

    public oliEditSalesPriceExtension(ApexPages.StandardSetController controller) {
        controller.setPageSize(30);

        showEditSalesPrice = false;
        List<Order_Line_Item__c>  oli = (List<Order_Line_Item__c>) controller.getSelected();

        oli = [SELECT Id, Order_Invoice_Status__c, Item_Ordered__c, Order_Line_Description__c, 
                Sales_Price__c, Qty_Ordered__c, Subtotal__c, Discount__c, Line_Item_Total__c 
                FROM Order_Line_Item__c 
                WHERE Id IN :oli];
        
        if(oli.size() > 0 && oli[0].Order_Invoice_Status__c == 'Invoice Not Created'){
            showEditSalesPrice = true;
        }
    }

}