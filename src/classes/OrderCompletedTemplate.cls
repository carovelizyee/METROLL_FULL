public class OrderCompletedTemplate {
    
    public Id oId { get; set; }
    public boolean displayPickup {get;set;}
    private Order orderP;
    public Order order {
        get {
            
            if (orderP == null) {
                displayPickup = false;
                orderP = [SELECT Id, OrderNumber, Account.Name, Account_Phone__c, OrderReferenceNumber, Status,Order_Contact__c,Order_Contact__r.Portal_User__c,valCustomerPickupWillCall__c,Estimated_Total_Order_Weight__c,
                                (SELECT Id, Order_Line_Description__c, Num_Qty_of_Pieces__c, Length_Dimensions__c,ProductID__r.Description,ProductID__r.Name,Total_Estimated_Weight__c,Calculated_Quote_Quantity__c,Qty_Ordered__c, RecordType.DeveloperName FROM Order_Line_Items__r ORDER BY Sort_Order__c ASC)
                            FROM Order WHERE Id = :oId];
                if(orderP.Order_Contact__r.Portal_User__c == true && orderP.valCustomerPickupWillCall__c == true){
                    displayPickup = true;
                }
                
            }
            return orderP;
        }
    }
}