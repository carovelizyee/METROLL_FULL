public class StripeHelper {

    public static List<CardWrapper> GetCards(Id accId) {
        
        Map<String, CardWrapper> toReturn = new Map<String, CardWrapper>();

        Account acc = [SELECT Id, Name, Email__c, Stripe_Customer_Id__c FROM Account WHERE Id = :accId];
        if (acc.Stripe_Customer_Id__c == null || acc.Stripe_Customer_Id__c == '') {
            return toReturn.values();
        }

        StripeAPI.GetPaymentMethodsResponse res = StripeAPI.GetPaymentMethods(acc.Stripe_Customer_Id__c);

        if (res.success) {
            for (StripeAPI.PaymentMethodWrapper pmw : res.data) {
                CardWrapper currentCard = new CardWrapper(pmw);
                if (currentCard.id != null && currentCard.last4 != null) {
                    if (!toReturn.containsKey(currentCard.last4) || toReturn.get(currentCard.last4).created < currentCard.created) {
                        toReturn.put(pmw.card.last4, currentCard);
                    }
                }
            }
        }

        return toReturn.values();
    }

    public static boolean RemoveCard(String paymentMethodId) {

        StripeAPI.DetachPaymentMethodResponse resp = StripeAPI.DetachPaymentMethod(paymentMethodId);

        return resp.success;
    }

    // Used for portal payments: one invoice
    public static string InitiatePaymentProcess(Id invoiceId, string paymentType, decimal toPay, string cardId, boolean saveCard) {

        // Create Customer if not already created
        Id accId = PortalController.CurrentUser.AccountId;
        if (accId == null) {
            try {
                accId = [SELECT Account_ID__c FROM Invoice__c WHERE Id = :invoiceId].Account_ID__c;
            } catch(Exception ex) {}
        }
        Account acc;
        Boolean accNeedsUpdate = false;
        if (accId != null) {
            acc = [SELECT Id, Name, Email__c, Stripe_Customer_Id__c FROM Account WHERE Id = :accId];
            if (acc.Stripe_Customer_Id__c == null || acc.Stripe_Customer_Id__c == '') {
                StripeAPI.CreateCustomerResponse custRes = StripeAPI.CreateCustomer(acc.Name, acc.Email__c);
                if (custRes.success) {
                    acc.Stripe_Customer_Id__c = custRes.id;
                    accNeedsUpdate = true;
                }
            }
        }

        Invoice__c inv = [SELECT Invoice_Balance_Remaining__c, Remaining_Balance_With_Stripe_Fee__c FROM Invoice__c WHERE Id = :invoiceId];

        if (toPay == null || toPay == 0) {
            toPay = paymentType == 'card' ? inv.Remaining_Balance_With_Stripe_Fee__c : inv.Invoice_Balance_Remaining__c;
        }
        decimal amount = paymentType == 'card' ? (toPay * (1 - Decimal.valueOf(Label.Stripe_Card_Fee_Percent) / 100)) : toPay;

        StripeAPI.CreatePaymentIntentResponse response = StripeAPI.CreatePaymentIntent((integer)(toPay * 100), paymentType, acc.Stripe_Customer_Id__c, cardId, saveCard);

        StripeAPI.SaveLogs();

        if (accNeedsUpdate) {
            update acc;
        }

        if (response.success) {

            Stripe_Payment__c newPayment = new Stripe_Payment__c();
            newPayment.Invoice__c = invoiceId;
            newPayment.Amount__c = amount;
            newPayment.Status__c = response.status;
            newPayment.Stripe_Payment_Intent_Id__c = response.id;
            newPayment.Stripe_Payment_Secret__c = response.client_secret;
            newPayment.Payment_Method__c = paymentType == 'card' ? 'Card' : 'ACH';
            newPayment.Credit_Card_Fee__c = toPay - amount;
            insert newPayment;
            
            return response.client_secret;
        }

        return null;
    }

    // This one is for internal payments: multiple invoices, one payment
    public static PaymentResponse InitiatePaymentProcess(Id accountId, string paymentType, Map<Id, Decimal> invoices, string CheckNo) {

        // Create Customer if not already created
        Account acc;
        Boolean accNeedsUpdate = false;
        if (paymentType == 'Card' || paymentType == 'ACH') {
            acc = [SELECT Id, Name, Email__c, Stripe_Customer_Id__c FROM Account WHERE Id = :accountId];
            if (acc.Stripe_Customer_Id__c == null || acc.Stripe_Customer_Id__c == '') {
                StripeAPI.CreateCustomerResponse custRes = StripeAPI.CreateCustomer(acc.Name, acc.Email__c);
                if (custRes.success) {
                    acc.Stripe_Customer_Id__c = custRes.id;
                    accNeedsUpdate = true;
                }
            }
        }

        decimal totalAmount = 0;
        for (Id invoiceId : invoices.keyset()) {
            totalAmount += invoices.get(invoiceId);
        }
        decimal totalToPay = paymentType == 'Card' ? (totalAmount / (1 - Decimal.valueOf(Label.Stripe_Card_Fee_Percent) / 100)) : totalAmount;

        string paymentId = null;
        string paymentSecret = null;
        string paymentStatus = 'succeeded';
        if (paymentType == 'Card' || paymentType == 'ACH') {
            string stripePaymentType = paymentType == 'Card' ? 'card' : 'us_bank_account';
            StripeAPI.CreatePaymentIntentResponse response = StripeAPI.CreatePaymentIntent((integer)(totalToPay * 100), stripePaymentType, acc.Stripe_Customer_Id__c, null, false);
        
            StripeAPI.SaveLogs();

            if (response.success) {
                paymentId = response.id;
                paymentSecret = response.client_secret;
                paymentStatus = response.status;
            } else {
                return new PaymentResponse(false, response.error);
            }
        }

        if (accNeedsUpdate && acc != null) {
            update acc;
        }

        List<Stripe_Payment__c> newPayments = new List<Stripe_Payment__c>();
        for (Id invoiceId : invoices.keyset()) {
        
            decimal amount = invoices.get(invoiceId);
            decimal toPay = paymentType == 'Card' ? (amount / (1 - Decimal.valueOf(Label.Stripe_Card_Fee_Percent) / 100)) : amount;

            Stripe_Payment__c newPayment = new Stripe_Payment__c();
            newPayment.Invoice__c = invoiceId;
            if(CheckNo != null && CheckNo != '')
                newPayment.Check_Number__c = CheckNo;
            newPayment.Amount__c = amount;
            newPayment.Status__c = paymentStatus;
            newPayment.Stripe_Payment_Intent_Id__c = paymentId;
            newPayment.Stripe_Payment_Secret__c = paymentSecret;
            newPayment.Payment_Method__c = paymentType;
            newPayment.Credit_Card_Fee__c = toPay - amount;
            newPayments.add(newPayment);
        }
        insert newPayments;
        
        return new PaymentResponse(true, paymentSecret);
    }

    public static RefundResponse InitiateRefund(Id stripePaymentId) {

        Stripe_Payment__c payment = [SELECT Refunded__c, Amount__c, Stripe_Payment_Intent_Id__c, Credit_Card_Fee__c 
                                        FROM Stripe_Payment__c WHERE Id = :stripePaymentId];

        if (payment.Stripe_Payment_Intent_Id__c == null || payment.Stripe_Payment_Intent_Id__c == '') {
            return new RefundResponse(false, 'This payment was not created using Stripe.');
        }
        if (payment.Refunded__C == true) {
            return new RefundResponse(false, 'This payment was already refunded.');
        }
        if (payment.Stripe_Payment_Intent_Id__c == null || payment.Stripe_Payment_Intent_Id__c == '') {
            return new RefundResponse(false, 'This payment was not created using Stripe.');
        }

        decimal amount = payment.Amount__c + (payment.Credit_Card_Fee__c == null ? 0 : payment.Credit_Card_Fee__c);

        StripeAPI.InitiateRefundResponse resp = StripeAPI.InitiateRefund(payment.Stripe_Payment_Intent_Id__c, (integer)(amount * 100));

        StripeAPI.SaveLogs();

        if (!resp.success) {
            string resStr = resp.error.substring(12).trim();
            StripeAPI.StripeError errorObj = (StripeAPI.StripeError)JSON.deserialize(resStr, StripeAPI.StripeError.class);
            return new RefundResponse(false, (errorObj?.error?.message == null) ? resp.error : errorObj.error.message);
        }

        payment.Refunded__c = true;
        update payment;

        return new RefundResponse(true, null);
    }

    public static void HandlePaymentChange(Map<String, Object> objectMap) {

        string paymentIntentId = (String)objectMap.get('id');

        List<Stripe_Payment__c> payments = [SELECT Id FROM Stripe_Payment__c WHERE Stripe_Payment_Intent_Id__c = :paymentIntentId];

        if (payments.size() > 0) {
            for (Stripe_Payment__c payment : payments) {
                payment.Status__c = (String)objectMap.get('status');
            }
            update payments;
        }
    }

    public class PaymentResponse {
        @AuraEnabled
        public boolean success { get; set; }
        @AuraEnabled
        public string error { get; set; }
        @AuraEnabled
        public string secret { get; set; }

        public PaymentResponse(boolean success, string message) {
            this.success = success;
            if (success) {
                this.secret = message;
            } else {
                this.error = message;
            }
        }
    }

    public class RefundResponse {
        @AuraEnabled
        public boolean success { get; set; }
        @AuraEnabled
        public string error { get; set; }

        public RefundResponse(boolean success, string message) {
            this.success = success;
            if (!success) {
                this.error = message;
            }
        }
    }

    public class CardWrapper {
        public string id { get; set; }
        public string last4 { get; set; }
        public long created { get; set; }
        public string zip { get; set; }
        public boolean needsConfirmation {
            get {
                return zip != null && zip != '';
            }
        }

        public CardWrapper() {
        }

        public CardWrapper(StripeAPI.PaymentMethodWrapper pmw) {
            id = pmw.id;
            last4 = pmw.card?.last4;
            created = pmw.created;
            zip = pmw.billing_details?.address?.postal_code;
        }
    }
}