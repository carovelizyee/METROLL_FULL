({
    doInit : function(component, event, helper) {

        // Get base URL
        var urlString = document.location.href;
        var baseURL = urlString.substring(0, urlString.indexOf("/s"));
        component.set("v.baseURL", baseURL + '/s');

        if (component.get('v.forOrderOrQuote') == 'Order') {
            helper.getOrderDetails(component, event, helper);
        } else {
            helper.getQuoteDetails(component, event, helper);
        }
    }
})