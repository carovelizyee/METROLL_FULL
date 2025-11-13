public class AccountStatementTemplate {
    
    public Id aId { get; set; }

    private Account accountP;
    public Account account {
        get {
            if (accountP == null) {
                accountP = [SELECT Id, Name, Default_Bill_to_Contact__c, Default_Bill_to_Contact__r.FirstName,
                                (SELECT Id, Name, Order_Number__c, Order_Reference_Number__c, Invoice_Due_Date__c, Aging__c, Invoice_Balance_Remaining__c
                                 FROM Invoices__r WHERE (Invoice_Status__c = 'Sent' OR Invoice_Status__c = 'Created') AND Invoice_Balance_Remaining__c > 0.02) 
                            FROM Account WHERE Id = :aId];
            }
            return accountP;
        }
    }

    public decimal grandTotal {
        get {
            decimal toReturn = 0;
            Account acc = account;
            if (acc != null && acc.Invoices__r != null) {
                for (Invoice__c inv : acc.Invoices__r) {
                    if (inv.Invoice_Balance_Remaining__c != null) {
                        toReturn += inv.Invoice_Balance_Remaining__c;
                    }
                }
            }
            return toReturn;
        }
    }

}