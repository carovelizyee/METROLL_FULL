({
    getProductDetails : function(component, event, helper) {
        
        var action = component.get("c.getProductDetails");
        var clearanceProduct = component.get('v.clearanceProducts');
        
        action.setParams({ productId : component.get('v.productId'), clearanceString : clearanceProduct, clearanceCoil : component.get('v.clearanceCoil') });
        
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                
                component.set('v.product', retValue);
                
                helper.getPortalProductUrlHelper(component, event, helper);
                
                document.title = 'Product : ' + retValue.product.Description;
                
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
    
    getPortalProductUrlHelper : function(component, event) {
        var action1 = component.get("c.getProductsURL");
        var protalProduct = component.get('v.product');
        
        console.log('protalProduct:', protalProduct.product.Products__c);
        action1.setParams({ productTitle : protalProduct.product.Products__c});
        if (protalProduct.product.Products__c == 'Nestable' || protalProduct.product.Products__c == 'Interlock'){
            action1.setParams({ productTitle : 'B-Deck'});
        }
        
        
        
        action1.setCallback(this, function(response) {
            var state = response.getState();
            console.log('response:',response.getReturnValue());
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                console.log('retValue:',retValue.Help_URL__c);
                if(retValue.Help_URL__c != undefined){
                    console.log('retValue:',retValue.Help_URL__c);
                    component.set('v.helpUrl', retValue.Help_URL__c); 
                } else {
                    console.log("URL not found.");
                }
                
            }else if (state === "ERROR") {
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
        
        $A.enqueueAction(action1);
    }
})