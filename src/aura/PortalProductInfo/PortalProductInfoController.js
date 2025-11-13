({
    doInit : function(component, event, helper) {

        // Get base URL
        var urlString = document.location.href;
        var baseURL = urlString.substring(0, urlString.indexOf("/s"));
        component.set("v.baseURL", baseURL + '/s');
        var device = $A.get("$Browser.formFactor");
        // alert("clearanceProducts ID " + component.get('v.clearanceProducts') + " productId ID " + component.get('v.productId'));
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
        if (component.get("v.clearanceProducts") == null || component.get("v.clearanceProducts") == '') {
            helper.getDiscountInfo(component, event, helper);
        }
      
    },

    AddItem : function(component, event, helper) {
        var existinglineItems = component.get('v.lineItems');

        var newlineItem = {};

        existinglineItems.push(newlineItem);
        
        component.set('v.lineItems', JSON.parse(JSON.stringify(existinglineItems)));

        helper.CalculateTotals(component, event, helper);
        helper.calculateDiscountMessage(component, event, helper);
    },
    
    topSheetChange : function(component, event, helper) {
        component.set('v.topsheet', !component.get('v.topsheet'));
    },
    bottomSheetChange : function(component, event, helper) {
        component.set('v.bottomsheet', !component.get('v.bottomsheet'));
    },
    bottomForkSheetChange : function(component, event, helper) {
        component.set('v.bottomforksheet', !component.get('v.bottomforksheet'));
    },

    panFlatChanged : function(component, event, helper) {
        var indexNo = event.target.dataset.index;
        console.log('indexNo is ');
        console.log(indexNo);
        var lineItems = component.get('v.lineItems');
        lineItems[indexNo].Flat = event.getSource().get('v.checked');
        console.log('lineItems is ');
        console.log(lineItems);
        console.log('lineItems[indexNo].Flat is ');
        console.log(lineItems[indexNo].Flat);
        if(event.getSource().get('v.checked'))      
            console.log('panFlat was checks.');                                           
        	lineItems[indexNo].Striated = !event.getSource().get('v.checked');
        component.set('v.lineItems', lineItems);
    },
    panStriatedChanged : function(component, event, helper) {
        var indexNo = event.target.dataset.index;
        var lineItems = component.get('v.lineItems');
        lineItems[indexNo].Striated = event.getSource().get('v.checked');

        if(event.getSource().get('v.checked')) 
            console.log('Striated was checks.');  
            !event.getSource().get('v.checked');
        	lineItems[indexNo].Flat = !event.getSource().get('v.checked');
        component.set('v.lineItems', lineItems);
    },
    radioChanged : function(component, event, helper) {
        var indexNo = event.target.dataset.index;
        var lineItems = component.get('v.lineItems');
        console.log(lineItems);
        component.set('v.lineItems', lineItems);
    },

    RemoveItem : function(component, event, helper) {
        console.log('RemoveItem clicked');
        var indexNo = event.currentTarget.dataset.index;
        var lineItems = component.get('v.lineItems');
        console.log('RemoveItem clicked',indexNo,lineItems);
        lineItems[indexNo].Deleted = true;
        component.set('v.lineItems', lineItems);

        helper.CalculateTotals(component, event, helper);
        helper.calculateDiscountMessage(component, event, helper);
    },

    AddItemsToOrder : function(component, event, helper) {

        var product = component.get('v.product');
        var clearance = component.get('v.clearanceProducts');
        var clearanceCoil = component.get('v.clearanceCoil');
        var passesValidations = true;
        
        if((clearance == null || clearance == '') || (clearance != null && clearance != '' && clearanceCoil == true)){
            var lineItems = component.get('v.lineItems');
            if (product.product.Punched__c == true || product.product.Work_Order_Attachment_Required__c == true) {
                for (var i = 0; i < lineItems.length; i++) {
                    if (lineItems[i].Deleted != true) {
                        if (lineItems[i].Files != null && lineItems[i].Files.length != 0) {
                        } else {
                            passesValidations = false;
                            var toastEvent = $A.get("e.force:showToast");
                            toastEvent.setParams({
                                "title": "Error!",
                                "message": "This product requires attachments",
                                "type": "error"
                            });
                            toastEvent.fire();
                            return;
                        }
                    }
                }
            }
            if (product.product.Requires_Roof_Pitch__c == true) {
                for (var i = 0; i < lineItems.length; i++) {
                    if (lineItems[i].Deleted != true) {
                        if (lineItems[i].RoofPitch != null) {
                        } else {
                            passesValidations = false;
                            var toastEvent = $A.get("e.force:showToast");
                            toastEvent.setParams({
                                "title": "Error!",
                                "message": "This product requires a roof pitch",
                                "type": "error"
                            });
                            toastEvent.fire();
                            return;
                        }
                    }
                }
            }
            if (product.product.Sub_Profile_2__c == 'Flat Or Striated') {
                for (var i = 0; i < lineItems.length; i++) {
                    if (lineItems[i].FlatOrStriated == null) {
                        passesValidations = false;
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Error!",
                            "message": "This product requires to choose either Flat or Striated",
                            "type": "error"
                        });
                        toastEvent.fire();
                        return;
                    }
                }
            }
            // Check quantity and length
            for (var i = 0; i < lineItems.length; i++) {
                if (lineItems[i].Quantity == null || lineItems[i].Quantity == 0) {
                    passesValidations = false;
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": "Quantity is required",
                        "type": "error"
                    });
                    toastEvent.fire();
                    return;
                }
                if(product.product.Products__c != 'Accessories' && product.product.Products__c != 'Sheds'){
                    if ((lineItems[i].Feet == null || lineItems[i].Feet == 0) && (lineItems[i].Inches == null || lineItems[i].Inches == 0)) {
                        passesValidations = false;
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Error!",
                            "message": "Length is required",
                            "type": "error"
                        });
                        toastEvent.fire();
                        return;
                    }
                }
            }
            if (clearanceCoil == true) {
                var qtyOrdered = 0;
                var secondaryCoilRunOff = false;
                for (var i = 0; i < lineItems.length; i++) {
                    if (lineItems[i].Deleted != true) {
                        
                        var qty = lineItems[i].Quantity;
                        if(qty != null || qty != ''){
                            var feet = 0;
                            if (!isNaN(lineItems[i].Feet)) {
                                feet = parseFloat(lineItems[i].Feet);
                            }
                            if (!isNaN(lineItems[i].Inches)) {
                                feet += lineItems[i].Inches / 12;
                            }
                            qtyOrdered = qtyOrdered + (qty * (feet));
                        }
                    }
                }
                if(component.get("v.clearanceCoil")==true){
                    var SingleLineItem = component.get('v.SingleLineItem');
                    if (SingleLineItem[0].Deleted != true) {
                        
                        secondaryCoilRunOff = true;    
                        var feet = 0;
                        if (!isNaN(SingleLineItem[0].Feet)) {
                            feet = parseFloat(SingleLineItem[0].Feet);
                        } else {
                            passesValidations = false;
                            var toastEvent = $A.get("e.force:showToast");
                            toastEvent.setParams({
                                "title": "Error!",
                                "message": "Remaining coil to be made must be filled in for secondary coils.",
                                "type": "error"
                            });
                            toastEvent.fire();
                            return;
                        }
                        if (isNaN(SingleLineItem[0].Inches)) {
                            SingleLineItem[0].Inches = 0;
                        }
                        
                    }
                }
                if((qtyOrdered - product.lfAvailable) > 0){
                    
                    passesValidations = false;
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": "This clearance product cannot exceed the inventory available. Available: " + product.lfAvailable +"LF. Total LF on order: " + qtyOrdered,
                        "type": "error"
                    });
                    toastEvent.fire();
                    return;
                    
                }
                if((qtyOrdered - product.lfAvailable) < -100 && secondaryCoilRunOff == false){
                    
                    passesValidations = false;
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": "For this clearance coil, cost is for the entire coil, any unused coil will still be charged. Available: " + product.lfAvailable +"LF. Total LF on order: " + qtyOrdered,
                        "type": "error"
                    });
                    toastEvent.fire();
                    return;
                    
                }
            }
        }
        if(passesValidations == true){
        	helper.addToOrder(component, event, helper);
        }
    },

    AddItemsToQuote : function(component, event, helper) {
        
        var product = component.get('v.product');
        var passesValidations = true;
        var lineItems = component.get('v.lineItems');
        if (product.product.Punched__c == true || product.product.Work_Order_Attachment_Required__c == true) {
            for (var i = 0; i < lineItems.length; i++) {
                if (lineItems[i].Deleted != true) {
                    if (lineItems[i].Files == null || lineItems[i].Files.length == 0) {
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Error!",
                            "message": "This product requires attachments",
                            "type": "error"
                        });
                        toastEvent.fire();
                        return;
                    }
                }
            }
        }
        if (product.product.Requires_Roof_Pitch__c == true) {
            for (var i = 0; i < lineItems.length; i++) {
                if (lineItems[i].Deleted != true) {
                    if (lineItems[i].RoofPitch != null) {
                    } else {
                        passesValidations = false;
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Error!",
                            "message": "This product requires a roof pitch",
                            "type": "error"
                        });
                        toastEvent.fire();
                        return;
                    }
                }
            }
        }
        if (product.product.Sub_Profile_2__c == 'Flat Or Striated') {
            for (var i = 0; i < lineItems.length; i++) {
                if (lineItems[i].FlatOrStriated == null) {
                    passesValidations = false;
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": "This product requires to choose either Flat or Striated",
                        "type": "error"
                    });
                    toastEvent.fire();
                    return;
                }
            }
        }
        // Check quantity and length
        for (var i = 0; i < lineItems.length; i++) {
            if (lineItems[i].Quantity == null || lineItems[i].Quantity == 0) {
                passesValidations = false;
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Error!",
                    "message": "Quantity is required",
                    "type": "error"
                });
                toastEvent.fire();
                return;
            }
            if(product.product.Products__c != 'Accessories' && product.product.Products__c != 'Sheds'){
                if ((lineItems[i].Feet == null || lineItems[i].Feet == 0) && (lineItems[i].Inches == null || lineItems[i].Inches == 0)) {
                    passesValidations = false;
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": "Length is required",
                        "type": "error"
                    });
                    toastEvent.fire();
                    return;
                }
            }
        }
        if(passesValidations == true){
            helper.addToQuote(component, event, helper);
        }
    },

    CalculateTotals : function(component, event, helper) {
        helper.CalculateTotals(component, event, helper);
        helper.calculateDiscountMessage(component, event, helper);
    },

    handleUploadFinished : function(component, event, helper) {
        var indexForUpload = event.getSource().get('v.name');
        indexForUpload = parseInt(indexForUpload.substring(11));
        
        var lineItems = component.get('v.lineItems');

        if (lineItems[indexForUpload].Files == null) {
            lineItems[indexForUpload].Files = [];
        }
        event.getParam('files').forEach(file => lineItems[indexForUpload].Files.push(file));
        console.log(lineItems[indexForUpload].Files);
        
        component.set('v.lineItems', lineItems);
    },
    
    onclickButton : function(component, event, helper) {
       // helper.getPortalProductUrlHelper(component, event, helper);
    }
    
})