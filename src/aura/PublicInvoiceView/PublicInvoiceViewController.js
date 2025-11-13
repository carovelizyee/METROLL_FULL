({
    doInit : function(component, event, helper) {

        // Get base URL
        var urlString = document.location.href;
        var baseURL = urlString.substring(0, urlString.indexOf("/s"));
        component.set("v.baseURL", baseURL + '/s');

        helper.getInvoiceDetails(component, event, helper);
    },

    printInvoice : function(component, event, helper) {
        
        var recordId = component.get('v.recordId');
        
        var newUrl = component.get('v.baseURL') + '/public-invoice-print?invoiceId=' + recordId;
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": newUrl
        });
        urlEvent.fire();
    },

    makePayment : function(component, event, helper) {

        component.set("v.paymentTypeModal", true);
    },

    closePaymentTypeModal : function(component, event, helper) {

        component.set("v.paymentTypeModal", false);
    },

    makePaymentCard : function(component, event, helper) {

        var recordId = component.get('v.recordId');
        
        var newUrl = component.get('v.baseURL') + '/public-invoice-pay?paymentMethod=card&invoiceId=' + recordId;
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": newUrl
        });
        urlEvent.fire();
    },

    makePaymentACH : function(component, event, helper) {

        var recordId = component.get('v.recordId');
        
        var newUrl = component.get('v.baseURL') + '/public-invoice-pay?paymentMethod=us_bank_account&invoiceId=' + recordId;
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": newUrl
        });
        urlEvent.fire();
    }
})