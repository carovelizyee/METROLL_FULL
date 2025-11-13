global class OrderInvoiceScheEmailPDF implements Schedulable{
    global static String scheduleMe() {
        String hour = String.valueOf(Datetime.now().hour());
        String min = String.valueOf(Datetime.now().minute() + 1); 
        String ss = String.valueOf(Datetime.now().second());
        String nextFireTime = ss + ' ' + min + ' ' + hour + ' * * ?';
        OrderInvoiceScheEmailPDF SC = new OrderInvoiceScheEmailPDF(); 
        if(Test.isRunningTest())
            return System.schedule('PDF and Email Invoice Test', nextFireTime, SC);
        return System.schedule('PDF and Email Invoice ' + ss + ' ' + min + ' ' + hour, nextFireTime, SC);
    }
    global void execute (SchedulableContext SC){
        List<Invoice__c> invoicesInserted = new List<Invoice__c>();
            invoicesInserted = [SELECT Id, 
                                (SELECT id, Order_Line_Item__c, Order_Line_Item__r.Packing_Slip__c 
                                 FROM Invoice_Line_Items__r)
                                FROM Invoice__c WHERE SendEmail__c = true];
        Set<Id> invoiceIds = new set<Id>();
        Set<Id> packingSlipIds = new set<Id>();
        for (Invoice__c inv : invoicesInserted) {
            invoiceIds.add(inv.id); inv.SendEmail__c = false;
            for(Invoice_Line_Item__c ILI :inv.Invoice_Line_Items__r){
                if(ILI.Order_Line_Item__c != null && ILI.Order_Line_Item__r.Packing_Slip__c != null){ packingSlipIds.add(ILI.Order_Line_Item__r.Packing_Slip__c);
                }
            }
        }
        if(invoiceIds.size()>0) OrderLineItemHandler.SaveAndSendInvoices(invoiceIds,packingSlipIds);
        if(invoicesInserted.size()>0) update invoicesInserted;
        
        system.abortJob(SC.getTriggerID());
    }
    
}