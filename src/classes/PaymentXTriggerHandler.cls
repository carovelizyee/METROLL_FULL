public class PaymentXTriggerHandler {

    public static void RollUps (List<pymt__PaymentX__c> newList){
        Set<Id> invIds = new Set<Id>();
        for(pymt__PaymentX__c pay : newList){
            invIds.add(pay.sh_Invoice__c);
        }
        forceUpdateInvoice(invIds,'update');
    }
    // Roll up TotalInvoicePaymentReceived: Sum the total payment received on the invoice
    public static void forceUpdateInvoice(Set<ID> invIds, String updateType){
        List<Invoice__c> invoicesToUpdate = [SELECT id,Total_Payment_Received__c, 
                                             (SELECT pymt__Amount__c FROM Payments__r WHERE pymt__Status__c = 'Completed') 
                                             FROM Invoice__c WHERE Id IN: invIds ];
        for(Invoice__c inv : invoicesToUpdate){
            Decimal balance = 0;
            for(pymt__PaymentX__c pay : inv.Payments__r){
                if(pay.pymt__Amount__c != null)
                    balance = balance + pay.pymt__Amount__c;
            }
            inv.Total_Payment_Received__c = balance;
        }
        if(invoicesToUpdate.size()>0)
            update invoicesToUpdate;
    }
}