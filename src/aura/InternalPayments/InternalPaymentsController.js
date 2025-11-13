({
    doInit : function(component, event, helper) {

        helper.loadFieldSet(component, event, helper);
        helper.loadPayableInvoices(component, event, helper);
    },

    paymentTypeChanged: function(component, event, helper) {
        var selectCmp = component.find("paymentTypeSelector");
        component.set("v.paymentType", selectCmp.get("v.value"));
        component.set("v.checkNo", null);
    },

    checkedChanged : function(component, event, helper) {
        helper.calculateTotals(component, event, helper);
    },

    paymentChanged : function(component, event, helper) {
        helper.calculateTotals(component, event, helper);
    },

    step1Continue : function(component, event, helper) {
        // Verify amount
        if (component.get("v.selectedTotal") == 0) {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Error",
                "message": "Please select at least one invoice, with a payment amount larger than 0.",
                "type" : "error"
            });
            toastEvent.fire();
            return;
        }

        component.set("v.step", 2);
    },

    step2Continue : function(component, event, helper) {

        helper.initiatePayment(component, event, helper);
    }
})