({
    doInit : function(component, event, helper) {

        helper.loadPayment(component, event, helper);
    },

    step1Continue : function(component, event, helper) {

        helper.startRefund(component, event, helper);
    }
})