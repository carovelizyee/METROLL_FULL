({
    doInit : function(component, event, helper) {

        var invoice = component.get("v.invoice");
        var field = component.get("v.field");
        var displayValue = invoice[field.value];
        component.set("v.displayValue", displayValue);
    }
})