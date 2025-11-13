public class InvoiceTriggerHandler {
    
    public static void RollUps (List<Invoice__c> newList){
        Set<Id> accIds = new Set<Id>();
        for(Invoice__c inv : newList){
            accIds.add(inv.Account_ID__c);
        }
        if (!System.isBatch() && !System.isFuture()) {
            forceUpdateAccount(accIds,'update');
        }
    }
    // Roll up TotalInvoiceBalanceDue: Sum the invoice balance remaining on invoices.
    @future(callout=true)
    public static void forceUpdateAccount(Set<ID> accIds, String updateType){
        List<Account> accountsToUpdate = [SELECT id,Total_Invoice_Balance_Due__c, 
                                                 (SELECT Invoice_Balance_Remaining__c FROM Invoices__r WHERE Invoice_Balance_Remaining__c > 0),
                                          (SELECT Net_Amt_Remaining_to_be_Invoiced__c FROM Orders WHERE Net_Amt_Remaining_to_be_Invoiced__c > 0)
                                                 FROM Account WHERE Id IN: accIds ];
        for(Account acc : accountsToUpdate){
            Decimal balance = 0;
            for(Invoice__c inv : acc.Invoices__r){
                if(inv.Invoice_Balance_Remaining__c != null)
                    balance = balance + inv.Invoice_Balance_Remaining__c;
            }
            acc.Total_Invoice_Balance_Due__c = balance;
            balance = 0;
            for(Order ord : acc.Orders){ 
                if(ord.Net_Amt_Remaining_to_be_Invoiced__c != null)  
                    balance = balance + ord.Net_Amt_Remaining_to_be_Invoiced__c;
            }
            acc.Total_Order_Balance_Due__c = balance;
        }
        if(accountsToUpdate.size()>0)
        	update accountsToUpdate;
    }

    public static void SetStatusPaid(List<Invoice__c> newList) {

        for (Invoice__c inv : newList) {
            if (inv.Invoice_Balance_Remaining__c < 0.02 && inv.ACH_Processing__c == 0) {
                inv.Invoice_Status__c = 'Paid';
            }
        }
    }
    public static void SetStatusPaidonOrder(List<Invoice__c> newList) {
        Set<Id> OrderIds = new Set<Id>();
        for (Invoice__c inv : newList) {
            if (inv.Invoice_Status__c == 'Paid') {
                OrderIds.add(inv.Customer_Order_ID__c);
            }
        }
        if(OrderIds.size()>0){
            if (!System.isBatch() && !System.isFuture()) {
                forceUpdateOrder(OrderIds);
            }
        }
    }
    @future(callout=true)
    public static void forceUpdateOrder(Set<ID> ordIds){
        List<Order> OrderList = new List<Order>();
        for (Id ordId : ordIds) {
            Order ord = new Order();
            ord.id = ordId;
            ord.Invoice_Status__c = 'Paid in Full';
            OrderList.add(ord);
        }
        if(OrderList.size()>0){
            update OrderList;
        }
    }

}