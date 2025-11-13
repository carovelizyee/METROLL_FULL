({
    doInit : function(component, event, helper) {

        // Get base URL
        var urlString = document.location.href;
        var baseURL = urlString.substring(0, urlString.indexOf("/s"));
        component.set("v.baseURL", baseURL + '/s');
        var device = $A.get("$Browser.formFactor");
        if(device == 'PHONE'){
            component.set("v.isMobile", true);
        }
        if(component.get("v.clearanceProducts") != null && component.get("v.clearanceProducts") != ''){
            var staticLabel = $A.get("$Label.c.Clearance_Product_Starting_ID");
            let work = component.get("v.clearanceProducts"), sequenceToCheck = staticLabel;
            if (work.indexOf(sequenceToCheck) > -1) {
                component.set("v.clearanceCoil", true);
            } 
            
            if (work.includes(sequenceToCheck)) {
                component.set("v.clearanceCoil", true);
            } 
        }
        
        
        helper.getProductDetails(component, event, helper);
      
    }
    
})