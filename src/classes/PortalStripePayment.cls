public class PortalStripePayment {
    
    public Id invoiceId { get; set; }
    public string paymentMethod { get; set; }
    public string paymentSecret { get; set; }
    public string publicKey { get; set; }
    public decimal amount { get; set; }
    public List<StripeHelper.CardWrapper> cards { get; set; }
    public String selectedCard { get; set; }
    public String selectedCardZip { get; set; }
    public String selectedCardZipError { get; set; }
    public String removeCardMessage { get; set; }
    public integer step { get; set; }

    public PortalStripePayment() {
        invoiceId = ApexPages.currentPage().getParameters().get('invoiceId');
        paymentMethod = ApexPages.currentPage().getParameters().get('paymentMethod');
        try {
            amount = Decimal.valueOf(ApexPages.currentPage().getParameters().get('amount'));
        } catch(Exception ex) {}

        step = 1;
        cards = new List<StripeHelper.CardWrapper>();
    }

    public void InitializePayment() {

        if (invoiceId != null && paymentMethod != null) {
            
            if (paymentMethod == 'card') {
                Invoice__c invoice = [SELECT Account_Id__c FROM Invoice__c WHERE Id = :invoiceId];
                cards = StripeHelper.GetCards(invoice.Account_ID__c);
            }
        
            if (cards.size() > 0) {
                StripeAPI.SaveLogs();
            } else {
                if (paymentMethod == 'card') {  step = 11;
                } else {
                    paymentSecret = StripeHelper.InitiatePaymentProcess(invoiceId, paymentMethod, amount, null, false);
                    publicKey = StripeAPI.Settings.Public_Key__c;

                    step = 12;
                }
            }
        }
    }

    public void RemoveCard() {

        String remCard = ApexPages.currentPage().getParameters().get('cardId');
        if (remCard != null && remCard != '') {
            boolean remCardResult = StripeHelper.RemoveCard(remCard);

            if (remCardResult) {
                Invoice__c invoice = [SELECT Account_Id__c FROM Invoice__c WHERE Id = :invoiceId];
                cards = StripeHelper.GetCards(invoice.Account_ID__c);

                removeCardMessage = 'Card was removed successfully!';
            } else {
                StripeAPI.SaveLogs();
                
                removeCardMessage = 'Error removing the card';
            }
        }
    }

    public void NewCard() {

        step = 11;
    }

    public void NewCardSave() {

        paymentSecret = StripeHelper.InitiatePaymentProcess(invoiceId, paymentMethod, amount, null, true);
        publicKey = StripeAPI.Settings.Public_Key__c;

        step = 12;
    }

    public void NewCardDontSave() {

        paymentSecret = StripeHelper.InitiatePaymentProcess(invoiceId, paymentMethod, amount, null, false);
        publicKey = StripeAPI.Settings.Public_Key__c;

        step = 12;
    }

    public void ExistingCard() {

        selectedCard = ApexPages.currentPage().getParameters().get('cardId');
        if (selectedCard == '') {  selectedCard = null;
        }

        if (selectedCard != null) {
            for (StripeHelper.CardWrapper cw : cards) {
                if (cw.id == selectedCard) {
                    if (cw.needsConfirmation) {
                        selectedCardZip = '';
                        step = 21;
                        return;
                    }
                }
            }

            paymentSecret = StripeHelper.InitiatePaymentProcess(invoiceId, paymentMethod, amount, selectedCard, false);
            publicKey = StripeAPI.Settings.Public_Key__c;

            step = 22;
        }
    }

    public void ExistingCardConfirm() {

        selectedCardZipError = '';

        if (selectedCard != null) {
            for (StripeHelper.CardWrapper cw : cards) {
                if (cw.id == selectedCard) {
                    if (cw.needsConfirmation) {
                        if (cw.zip != selectedCardZip) {
                            selectedCardZipError = 'Postal code mismatch';
                            step = 21;  return;
                        }
                    }
                }
            }

            paymentSecret = StripeHelper.InitiatePaymentProcess(invoiceId, paymentMethod, amount, selectedCard, false);
            publicKey = StripeAPI.Settings.Public_Key__c;

            step = 22;
        }
    }
}