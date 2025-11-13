({
    getInvoiceDetails : function(component, event, helper) {

        var action = component.get("c.getInvoiceDetails");

        action.setParams({ invoiceId : component.get('v.recordId') });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.record', JSON.parse(JSON.stringify(retValue)));
                let paymentMethod = component.get('v.paymentMethod');
                component.set('v.amountToPayNow', retValue.balanceRemaining + (paymentMethod.toLowerCase() == 'card' ? retValue.ccFee : 0));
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
    }
})