({
    doInit : function(component, event, helper) {

        // Get base URL
        var urlString = document.location.href;
        var baseURL = urlString.substring(0, urlString.indexOf("/s"));
        component.set("v.baseURL", baseURL + '/s');
        
        helper.getLineItem(component, event, helper);

    },

    CalculateTotals : function(component, event, helper) {
        helper.CalculateTotals(component, event, helper);
    },

    SaveItem : function(component, event, helper) {
        helper.saveLineItem(component, event, helper);
    },

    handleUploadFinished : function(component, event, helper) {
        var lineItem = component.get('v.lineItem');
        if (lineItem.Files == null) {
            lineItem.Files = [];
        }
        event.getParam('files').forEach(file => lineItem.Files.push(file));
        
        component.set('v.lineItem', lineItem);
    }
})