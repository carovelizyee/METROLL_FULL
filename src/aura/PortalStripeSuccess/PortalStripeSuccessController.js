({
    doInit : function(component, event, helper) {

        // Get base URL
        var urlString = document.location.href;
        var baseURL = urlString.substring(0, urlString.indexOf("/s"));
        component.set("v.baseURL", baseURL + '/s');

        if (component.get('v.redirect_status') == "succeeded") {
            component.set("v.translatedStatus", "Payment succeeded!");
            component.set("v.successful", true);
        } else if (component.get('v.redirect_status') == "processing") {
            component.set("v.translatedStatus", "Your payment is processing.");
            component.set("v.successful", true);
        } else if (component.get('v.redirect_status') == "requires_payment_method") {
            component.set("v.translatedStatus", "Your payment was not successful, please try again.");
            component.set("v.successful", false);
        } else {
            component.set("v.translatedStatus", "Something went wrong: " + component.get('v.redirect_status'));
            component.set("v.successful", false);
        }
        
        helper.getInvoiceDetails(component, event, helper);

        component.set("v.working", false);
    }
})