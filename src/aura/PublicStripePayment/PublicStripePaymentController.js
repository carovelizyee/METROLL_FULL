({
    doInit : function(component, event, helper) {

        // Get base URL
        var urlString = document.location.href;
        var baseURL = urlString.substring(0, urlString.indexOf("/s"));
        component.set("v.baseURL", baseURL + '/s');

        if (component.get('v.redirect_status') != null)
            component.set("v.translatedStatus", "Payment succeeded!");
        else if (component.get('v.redirect_status') == "processing")
            component.set("v.translatedStatus", "Your payment is processing.");
        else if (component.get('v.redirect_status') == "requires_payment_method")
            component.set("v.translatedStatus", "Your payment was not successful, please try again.");
        else
            component.set("v.translatedStatus", "Something went wrong: " + component.get('v.redirect_status'));

        helper.getInvoiceDetails(component, event, helper);
    },

    confirmAmount : function(component, event, helper) {
        component.set('v.amountToPayNowConfirmed', true);
    }
})