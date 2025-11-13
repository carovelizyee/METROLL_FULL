public class InternalPayments {

    public string redirectUrl {
        get {
            return Page.InternalStripePaymentResult.getUrl();
        }
    }

    public string publicKey {
        get {
            return StripeAPI.Settings.Public_Key__c;
        }
    }

    @AuraEnabled 
    public static List<FieldSetWrapper> getInvoiceFieldSet() {

        try {

            List<FieldSetWrapper> toReturn = new List<FieldSetWrapper>();
            for (Schema.FieldSetMember f : SObjectType.Invoice__c.FieldSets.Internal_Payment_Table_Columns.getFields()) {
                toReturn.add(new FieldSetWrapper(f.getFieldPath(), f.getLabel(), f.getType().name()));
            }

            return toReturn;

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static List<Invoice__c> getPayableInvoices(Id accountId) {
        try {
            if(String.valueof(accountId).startsWith('a0Y')){
                accountId = [SELECT id, Account_ID__c FROM Invoice__c WHERE id = :accountId].Account_ID__c;
            }
            string query = 'SELECT Id';
            for (Schema.FieldSetMember f : SObjectType.Invoice__c.FieldSets.Internal_Payment_Table_Columns.getFields()) {
                query += ', ' + f.getFieldPath();
            }
            query += ' FROM Invoice__c WHERE Account_ID__c = :accountId AND Invoice_Balance_Remaining__c > 0';

            return Database.query(query);

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static StripeHelper.PaymentResponse initiatePayment(Id accountId, string paymentType, List<InvoiceToPay> invoices, string checkNo) {
        try {
            if(String.valueof(accountId).startsWith('a0Y')){
                accountId = [SELECT id, Account_ID__c FROM Invoice__c WHERE id = :accountId].Account_ID__c;
            }
            Map<Id, Decimal> invoicesMap = new Map<Id, Decimal>();
            for (InvoiceToPay invObj : invoices) {
                if (invObj.invoiceId != null && invObj.invoiceId != '' && invObj.amount != null) {
                    invoicesMap.put(invObj.invoiceId, invObj.amount);
                }
            }
            return StripeHelper.InitiatePaymentProcess(accountId, paymentType, invoicesMap, checkNo);

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public class FieldSetWrapper {
        @AuraEnabled
        public string value { get; set; }
        @AuraEnabled
        public string label { get; set; }
        @AuraEnabled
        public string fieldType { get; set; }

        public FieldSetWrapper(string value, string label, string fieldType) {
            this.value = value;
            this.label = label;
            this.fieldType = fieldType;
        }
    }

    public class InvoiceToPay {
        @AuraEnabled
        public String invoiceId { get; set; }
        @AuraEnabled
        public Decimal amount { get; set; }
    }
}