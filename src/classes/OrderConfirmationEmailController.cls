public class OrderConfirmationEmailController {
  
    public Id oId { get; set; }
    public Id cId { get; set; }
    private Order ordP {get;set;}
    public List<Order_Line_Item__c> OLIsP {get;set;}
    public Order ord {
        get {
            if (ordP == null) {
                ordP = [SELECT Id, Name, OrderNumber, Order_Due_Date__c, valCustomerPickupWillCall__c, Delivery_Area__c, Ship_or_Pick_Up_Date__c, Ship_to_Name__c, ShippingAddress,
                        EffectiveDate, Payment_Terms__c, OrderReferenceNumber, Bill_to_Name__c, Grand_Total__c, Freight_Type__c, Pick_Up_Time__c, ShippingCountry, ShippingPostalCode,
                        ShippingState, ShippingCity, ShippingStreet, 
                         (SELECT Id, Order_Line_Description__c, ProductID__c, Qty_Ordered__c, Line_Item_Total__c, Item_Ordered__c, Sales_Price__c, U_M__c,
                          Name, Sort_Order__c
                          FROM Order_Line_Items__r Order By Sort_Order__c ASC) 
                         FROM Order WHERE Id = :oId];
                OLIsP = new List<Order_Line_Item__c>();
                for(Order_Line_Item__c oli :  ordP.Order_Line_Items__r){
                    OLIsP.add(oli);
                    
                }
            }
            return ordP;
        }
    }
    private Contact conP {get;set;}
    public Contact con {
        get {
            if (conP == null) {
                conP = [SELECT Id, Name, firstname, Email, Account.name 
                            FROM Contact WHERE Id = :cId];
            }
            return conP;
        }
    }
}