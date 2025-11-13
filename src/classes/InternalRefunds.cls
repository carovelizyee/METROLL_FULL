public class InternalRefunds {
    
    @AuraEnabled
    public static Stripe_Payment__c getPayment(Id recordId) {
        try {

            return [SELECT Id, Stripe_Payment_Intent_Id__c, Amount__c, Status__c, Refunded__c, Credit_Card_Fee__c FROM Stripe_Payment__c WHERE Id = :recordId];

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static StripeHelper.RefundResponse startRefund(Id recordId) {
        try {

            return StripeHelper.InitiateRefund(recordId);

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}