({
    loadFieldSet : function(component, event, helper) {
        
        var action = component.get("c.getInvoiceFieldSet");
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.fieldSet', retValue);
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

    loadPayableInvoices : function(component, event, helper) {
        
        var action = component.get("c.getPayableInvoices");
        action.setParams({ accountId : component.get("v.recordId") });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                for (var i = 0; i < retValue.length; i++) {
                    retValue[i].selected = false;
                    retValue[i].payment = retValue[i].Invoice_Balance_Remaining__c;
                }
                component.set('v.invoices', retValue);
                component.set('v.step', 1);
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
        
        $A.enqueueAction(action);
    },

    calculateTotals : function(component, event, helper) {
        var invoices = component.get("v.invoices");
        var total = 0;
        var feePercent = $A.get("$Label.c.Stripe_Card_Fee_Percent")
        for (var i = 0; i < invoices.length; i++) {
            if (invoices[i].selected) {
                total += invoices[i].payment;
            }
        }
        component.set("v.selectedTotal", total);
        component.set("v.creditCardFee", (total / (1 - feePercent / 100)) - total);
    },

    initiatePayment : function(component, event, helper) {
        
        var invoicesList = [];
        var invoices = component.get("v.invoices");
        for (var i = 0; i < invoices.length; i++) {
            if (invoices[i].selected) {
                invoicesList.push({ invoiceId : invoices[i].Id, amount : invoices[i].payment });
            }
        }

        var action = component.get("c.initiatePayment");
        action.setParams({ accountId : component.get("v.recordId"),
                           paymentType : component.get("v.paymentType"),
                           invoices : invoicesList,
                          checkNo : component.get("v.checkNo")
                         });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                
                if (retValue.success) {
                    if (retValue.secret == null) {
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Success!",
                            "message": "Payment records created successfully!",
                            "type" : "success"
                        });
                        toastEvent.fire();

                        $A.get("e.force:closeQuickAction").fire();
                    } else {

                        component.set('v.paymentSecret', retValue.secret);
                        component.set('v.step', 3);
                    }
                } else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error",
                        "message": retValue.error,
                        "type" : "error",
                        "mode" : "sticky"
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
    }
})