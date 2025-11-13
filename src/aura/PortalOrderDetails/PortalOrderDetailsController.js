({
    doInit : function(component, event, helper) {

        // Get base URL
        var urlString = document.location.href;
        var baseURL = urlString.substring(0, urlString.indexOf("/s"));
        component.set("v.baseURL", baseURL + '/s');

        helper.getStates(component, event, helper);

        if (component.get('v.forOrderOrQuote') == 'Order') {
            helper.getOrderDetails(component, event, helper);
        } else {
            helper.getQuoteDetails(component, event, helper);
        }
    },

    deleteLine : function(component, event, helper) {

        var itemId = event.currentTarget.dataset.index;

        if (component.get('v.forOrderOrQuote') == 'Order') {
            helper.deleteOrderLine(component, event, helper, itemId);
        } else {
            helper.deleteQuoteLine(component, event, helper, itemId);
        }
    },

    pickupChanged : function(component, event, helper) {

        var record = component.get('v.record');
        record.delivery = !record.delivery;
        record.pickup = !record.pickup;
        component.set('v.record', record);

        component.set('v.addressChanged', true);
    },

    acceptChanged : function(component, event, helper) {

        component.set('v.accept', !component.get('v.accept'));
    },

    placeOrderClicked : function(component, event, helper) {

        if (component.get('v.accept') != true) {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Error!",
                "message": "You need to accept before continuing",
                "type": "error"
            });
            toastEvent.fire();
            return;
        }

        let record = component.get("v.record");
        if (record.paymentTerms.toLowerCase().indexOf('prepay') > -1 || record.paymentTerms.toLowerCase().indexOf('pre-pay') > -1 || record.paymentTerms === 'C.O.D.') {
            component.set("v.paymentTypeModal", true);
        } else {
            helper.placeOrder(component, event, helper);
        }

    },

    placeQuoteClicked : function(component, event, helper) {

        helper.placeQuote(component, event, helper);
    },

    addressChanged : function(component, event, helper) {

        component.set('v.addressChanged', true);
    },

    saveAddress : function(component, event, helper) {

        if (component.get('v.forOrderOrQuote') == 'Order') {
            helper.saveAddressOnOrder(component, event, helper);
        } else {
            helper.saveAddressOnQuote(component, event, helper);
        }
        
    },

    closePaymentTypeModal : function(component, event, helper) {

        component.set("v.paymentTypeModal", false);
    },

    makePaymentCard : function(component, event, helper) {

        component.set("v.paymentTypeModal", false);
        helper.createInvoiceAndPay(component, event, helper, 'card');
    },

    makePaymentACH : function(component, event, helper) {

        component.set("v.paymentTypeModal", false);
        helper.createInvoiceAndPay(component, event, helper, 'us_bank_account');
    },

    makePaymentArrival : function(component, event, helper) {

        component.set("v.paymentTypeModal", false);
        helper.placeOrder(component, event, helper);
    }
})