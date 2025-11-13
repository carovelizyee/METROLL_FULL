({
    loadPayment : function(component, event, helper) {
        
        var action = component.get("c.getPayment");
        action.setParams({ recordId : component.get("v.recordId") });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.payment', retValue);
                component.set('v.refundAmount', parseFloat(retValue.Amount__c) + parseFloat(retValue.Credit_Card_Fee__c));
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

    startRefund : function(component, event, helper) {
        
        var action = component.get("c.startRefund");
        action.setParams({ recordId : component.get("v.recordId") });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                if (retValue.success) {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Success!",
                        "message": "Refund created successfully!",
                        "type" : "success"
                    });
                    toastEvent.fire();

                    $A.get('e.force:refreshView').fire();

                    $A.get("e.force:closeQuickAction").fire();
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