({
    doInit : function(component, event, helper) {

        // Get base URL
        var urlString = document.location.href;
        var baseURL = urlString.substring(0, urlString.indexOf("/s"));
        component.set("v.baseURL", baseURL + '/s');

        helper.getProducts(component, event, helper);
        helper.getContactRecord(component, event, helper);
    }
})