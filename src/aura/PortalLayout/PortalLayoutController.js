({
    doInit : function(component, event, helper) {

        // Get base URL
        var urlString = document.location.href;
        var baseURL = urlString.substring(0, urlString.indexOf("/s"));
        component.set("v.baseURL", baseURL + '/s');

        helper.getMenuItems(component, event, helper);
    },
    logout : function(component, event, helper) {
        $A.get("e.force:logout").fire();
    }
})