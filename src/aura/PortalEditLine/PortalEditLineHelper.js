({
    getLineItem : function(component, event, helper) {

        var action = component.get("c.getLineItem");

        action.setParams({ itemId : component.get('v.itemId') });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.lineItem', retValue);
                component.set('v.productId', retValue.ProductId);

                component.set('v.working', false);

                helper.getProductDetails(component, event, helper);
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
    },

    getProductDetails : function(component, event, helper) {

        var action = component.get("c.getProductDetails");

        action.setParams({ productId : component.get('v.productId') });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.product', retValue);

                helper.CalculateTotals(component, event, helper);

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
    },

    CalculateTotals : function(component, event, helper) {

        var product = component.get('v.product');
        var lineItem = component.get('v.lineItem');
        var totalOrder = 0;

        lineItem.TotalPrice = 0;
        if (!isNaN(lineItem.Quantity)) {
            if (product.product.Material_Record_Type__c == 'PRODUCT' || product.product.Material_Record_Type__c == 'Not Applicable') {
                lineItem.TotalPrice = lineItem.Quantity * product.price;
            } else {
                var feet = 0;
                if (!isNaN(lineItem.Feet)) {
                    feet = parseFloat(lineItem.Feet);
                }
                if (!isNaN(lineItem.Inches)) {
                    feet += lineItem.Inches / 12;
                }
                switch (lineItem.Fraction) {
                    case '1/16':
                        feet += (1.0 / 16) / 12;
                        break;
                    case '1/8':
                        feet += (2.0 / 16) / 12;
                        break;
                    case '3/16':
                        feet += (3.0 / 16) / 12;
                        break;
                    case '1/4':
                        feet += (4.0 / 16) / 12;
                        break;
                    case '5/16':
                        feet += (5.0 / 16) / 12;
                        break;
                    case '3/8':
                        feet += (6.0 / 16) / 12;
                        break;
                    case '7/16':
                        feet += (7.0 / 16) / 12;
                        break;
                    case '1/2':
                        feet += (8.0 / 16) / 12;
                        break;
                    case '9/16':
                        feet += (9.0 / 16) / 12;
                        break;
                    case '5/8':
                        feet += (10.0 / 16) / 12;
                        break;
                    case '11/16':
                        feet += (11.0 / 16) / 12;
                        break;
                    case '3/4':
                        feet += (12.0 / 16) / 12;
                        break;
                    case '13/16':
                        feet += (13.0 / 16) / 12;
                        break;
                    case '7/8':
                        feet += (14.0 / 16) / 12;
                        break;
                    case '15/16':
                        feet += (15.0 / 16) / 12;
                        break;
                }
                lineItem.TotalPrice = lineItem.Quantity * feet * product.price;
            }
        }
        totalOrder += lineItem.TotalPrice;
        

        component.set('v.lineItem', lineItem);
        component.set('v.grandTotal', totalOrder);
    },

    saveLineItem : function(component, event, helper) {

        var action = component.get("c.saveLineItem");

        action.setParams({ item : component.get('v.lineItem') });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                if (retValue.success) {
                    // Redirect to order page
                    var newUrl = '';
                    if (component.get('v.forOrderOrQuote') == 'Order') {
                        newUrl = component.get('v.baseURL') + '/order-details?orderId=' + component.get('v.lineItem').ParentId;
                    } else {
                        newUrl = component.get('v.baseURL') + '/quote-details?quoteId=' + component.get('v.lineItem').ParentId;
                    }
                    var urlEvent = $A.get("e.force:navigateToURL");
                    urlEvent.setParams({
                        "url": newUrl
                    });
                    urlEvent.fire();
                } else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": retValue.error,
                        "type": "error",
                        "mode": "sticky"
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