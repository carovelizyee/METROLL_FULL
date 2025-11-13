({
    getOrderDetails : function(component, event, helper) {

        var action = component.get("c.getOrderDetails");

        action.setParams({ orderId : component.get('v.recordId') });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.record', retValue);
                var items = [];
        var lineItems = component.get('v.record.lines');

        for (var i = 0; i < lineItems.length; i++) {
                if (lineItems[i].OLIDesc.includes('Utility')) {
                    lineItems[i].Clearance = true;
                }

                items.push(lineItems[i]);

        }
				component.set('v.record.lines', items);
                component.set('v.working', false);
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        
        component.set('v.working', true);
        $A.enqueueAction(action);
    },

    deleteOrderLine : function(component, event, helper, lineId) {
        
        var action = component.get("c.removeOrderLineItem");

        action.setParams({ lineItemId : lineId });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();

                if (retValue.success) {
                    helper.getOrderDetails(component, event, helper);
                } else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": retValue,
                        "type": "error",
                        "mode": "sticky"
                    });
                    toastEvent.fire();

                    component.set('v.working', false);
                }

            }
            else if (state === "INCOMPLETE") {
                // do something
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });

        component.set('v.working', true);
        $A.enqueueAction(action);
    },

    placeOrder : function(component, event, helper, invoiceId, paymentMethod) {

        var action = component.get("c.placeOrder");

        var record = component.get('v.record');
        record.lines = null;

        action.setParams({ orderW : record });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                if (retValue == 'OK') {
                    if (invoiceId) {
                        var urlEvent = $A.get("e.force:navigateToURL");
                        urlEvent.setParams({
                            "url": component.get('v.baseURL') + '/invoice-pay?paymentMethod=' + paymentMethod + '&invoiceId=' + invoiceId
                        });
                        urlEvent.fire();
                    } else {
                        var urlEvent = $A.get("e.force:navigateToURL");
                        urlEvent.setParams({
                            "url": component.get('v.baseURL') + '/order-confirmed?orderId=' + component.get('v.recordId')
                        });
                        urlEvent.fire();
                    }
                } else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": retValue,
                        "type": "error",
                        "mode": "sticky"
                    });
                    toastEvent.fire();
                }

                component.set('v.working', false);
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        
        component.set('v.working', true);
        $A.enqueueAction(action);
    },

    saveAddressOnOrder : function(component, event, helper) {

        var action = component.get("c.saveAddressOnOrder");

        var record = component.get('v.record');
        record.lines = null;

        action.setParams({ orderW : record });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                if (retValue == 'OK') {
                    component.set('v.addressChanged', false);
                    helper.getOrderDetails(component, event, helper);
                } else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": retValue,
                        "type": "error",
                        "mode": "sticky"
                    });
                    toastEvent.fire();
                }

                component.set('v.working', false);
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        
        component.set('v.working', true);
        $A.enqueueAction(action);
    },

    getQuoteDetails : function(component, event, helper) {

        var action = component.get("c.getQuoteDetails");

        action.setParams({ quoteId : component.get('v.recordId') });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.record', retValue);

                component.set('v.working', false);
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        
        component.set('v.working', true);
        $A.enqueueAction(action);
    },

    deleteQuoteLine : function(component, event, helper, lineId) {
        
        var action = component.get("c.removeQuoteLineItem");

        action.setParams({ lineItemId : lineId });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();

                if (retValue.success) {
                    helper.getQuoteDetails(component, event, helper);
                } else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": retValue,
                        "type": "error",
                        "mode": "sticky"
                    });
                    toastEvent.fire();
                    
                    component.set('v.working', false);
                }

            }
            else if (state === "INCOMPLETE") {
                // do something
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });

        component.set('v.working', true);
        $A.enqueueAction(action);
    },

    placeQuote : function(component, event, helper) {

        var refNo = component.get("v.record.refNo");
        if (!refNo || refNo.trim() === "") {
            $A.get("e.force:showToast").setParams({
                "title": "Error",
                "message": "Reference Number/Project is required.",
                "type": "error"
            }).fire();
            return;
        }

        var action = component.get("c.placeQuote");

        var record = component.get('v.record');
        record.lines = null;

        action.setParams({ quoteW : record });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                if (retValue == 'OK') {
                    var urlEvent = $A.get("e.force:navigateToURL");
                    urlEvent.setParams({
                        "url": component.get('v.baseURL') + '/quote-confirmed?quoteId=' + component.get('v.recordId')
                    });
                    urlEvent.fire();
                } else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": retValue,
                        "type": "error",
                        "mode": "sticky"
                    });
                    toastEvent.fire();
                }

                component.set('v.working', false);
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        
        component.set('v.working', true);
        $A.enqueueAction(action);
    },

    saveAddressOnQuote : function(component, event, helper) {

        var action = component.get("c.saveAddressOnQuote");

        var record = component.get('v.record');
        record.lines = null;

        action.setParams({ quoteW : record });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                if (retValue == 'OK') {
                    component.set('v.addressChanged', false);
                    helper.getQuoteDetails(component, event, helper);
                } else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": retValue,
                        "type": "error",
                        "mode": "sticky"
                    });
                    toastEvent.fire();
                }

                component.set('v.working', false);
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        
        component.set('v.working', true);
        $A.enqueueAction(action);
    },

    getStates : function(component, event, helper) {

        var action = component.get("c.getUSStates");

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();

                component.set('v.states', retValue);
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        
        $A.enqueueAction(action);
    },

    createInvoiceAndPay : function(component, event, helper, paymentMethod) {

        var action = component.get("c.createInvoiceToPay");

        action.setParams({ orderId : component.get("v.recordId") });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                if (retValue.success) {
                    helper.placeOrder(component, event, helper, retValue.recordId, paymentMethod);
                } else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": retValue,
                        "type": "error",
                        "mode": "sticky"
                    });
                    toastEvent.fire();

                    component.set('v.working', false);
                }
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        
        component.set('v.working', true);
        $A.enqueueAction(action);
    }
})