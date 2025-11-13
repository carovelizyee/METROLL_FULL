({
    getProductDetails : function(component, event, helper) {
        
        var action = component.get("c.getProductDetails");
        var clearanceProduct = component.get('v.clearanceProducts');
        
        action.setParams({ productId : component.get('v.productId'), clearanceString : clearanceProduct, clearanceCoil : component.get('v.clearanceCoil') });
        
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();;
                console.log('clearance product list::',retValue);
                component.set('v.productTotalLF', retValue.product.Total_LF__c);
                // Code to set the Display approximate LF available from the product2.Total_LF__c on date 27-05-2022
                if (retValue.product.Total_LF__c != null && retValue.product.Total_LF__c != '' && retValue.product.Total_LF__c > 0) {
                    console.log('in if ::');
                    var number = retValue.product.Total_LF__c % 1000;
                    console.log('number ::',number);
                    var reduceNumber;
                    if(number > 0 && number <= 250){
                        reduceNumber = number;                       
                    } else 
                        if (number > 250 && number <= 500){
                            reduceNumber = number - 250;
                        } else if (number > 500 && number <= 750){
                            reduceNumber = number - 500;
                        } else {
                            reduceNumber = number - 750;
                        }
                    console.log('reduceNumber ::',reduceNumber);
                    console.log('clearance product list::',retValue);
                    console.log('retValue.product.Total_LF__c::',retValue.product.Total_LF__c);
                    var approxValue = retValue.product.Total_LF__c - reduceNumber;
                    var dollarUSLocale = Intl.NumberFormat('en-US');
                    var approxFormatValue=dollarUSLocale.format(approxValue);
                    console.log('approxValue ::',approxValue);
                    
                    if (approxValue < 250){
                        retValue.product.Total_LF__c = 'Call for Availability';
                        component.set('v.textCSS','redtext');
                    }else{
                        if(approxValue<=2000){
                            retValue.product.Total_LF__c = 'Approx.'+approxFormatValue+' LF Available';
                            component.set('v.textCSS','greentext');
                            component.set('v.productTotalLF', approxFormatValue);
                        }else{
                            retValue.product.Total_LF__c = 'More than 2,000 LF available';
                            component.set('v.textCSS','greentext'); 
                            component.set('v.productTotalLF',2000);
                        }                       
                    }
                    
                } else {
                    retValue.product.Total_LF__c = 'Call for Availability';
                    component.set('v.textCSS','redtext');
                }
                //Code End
                
                component.set('v.product', retValue);
                var product = retValue;
                if (product.product.Punched__c == true || product.product.Work_Order_Attachment_Required__c == true || product.product.Requires_Roof_Pitch__c == true) {
                    component.set("v.requiresAttachment", true);
                }
                
                var lineItems = component.get('v.lineItems');
                var lineItem = {};
                lineItems.push(lineItem);
                component.set('v.lineItems', lineItems);
                if(component.get("v.clearanceCoil")==true){
                    var SingleLineItem = component.get('v.SingleLineItem');
                    var singlineItem = {};
                    SingleLineItem.push(singlineItem);
                    component.set('v.SingleLineItem', SingleLineItem);
                }
                
                helper.CalculateTotals(component, event, helper);
                helper.calculateDiscountMessage(component, event, helper);
                helper.getPortalProductUrlHelper(component, event, helper);
                
                if (component.get('v.forOrderOrQuote') == 'Order') {
                    document.title = 'Product Order : ' + retValue.product.Description;
                }
                if (component.get('v.forOrderOrQuote') == 'Quote') {
                    document.title = 'Product Quote : ' + retValue.product.Description;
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
    },

    getDiscountInfo : function(component, event, helper) {
        var action = component.get("c.GetBulkDiscountDetails");
        
        action.setParams({ orderOrQuoteId : component.get('v.recordId'), productId : component.get('v.productId') });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.discountInfo', retValue);
                helper.calculateDiscountMessage(component, event, helper);
            } else if (state === "ERROR") {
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

    calculateDiscountMessage : function(component, event, helper) {

        component.set('v.discountCurrentMessage', '');
        component.set('v.discountNextMessage', '');

        const discountInfo = component.get('v.discountInfo');

        if (discountInfo && discountInfo.levels.length > 0) {
            let totalUsed = parseFloat(discountInfo.alreadyUsed);

            const lineItems = component.get('v.lineItems');
            const singlineItems = component.get('v.SingleLineItem');

            for (let i = 0; i < lineItems.length; i++) {
                if (!lineItems[i].Deleted) {
                    if (!isNaN(parseFloat(lineItems[i].Quantity))) {
                        let feet = 0;
                        if (!isNaN(parseFloat(lineItems[i].Feet))) {
                            feet = parseFloat(lineItems[i].Feet);
                        }
                        if (!isNaN(parseFloat(lineItems[i].Inches))) {
                            feet += parseFloat(lineItems[i].Inches) / 12;
                        }
                        
                        switch (lineItems[i].Fraction) {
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
                        totalUsed += (parseFloat(lineItems[i].Quantity) * feet);
                    }
                }
            }
            if(component.get("v.clearanceCoil")==true){
                if(singlineItems != null){
                    if (!singlineItems[0].Deleted) {
                        if (!isNaN(parseFloat(singlineItems[0].Quantity))) {
                            let feet = 0;
                            if (!isNaN(parseFloat(singlineItems[0].Feet))) {
                                feet = parseFloat(singlineItems[0].Feet);
                            }
                            if (!isNaN(parseFloat(singlineItems[0].Inches))) {
                                feet += parseFloat(singlineItems[0].Inches) / 12;
                            }
                            
                            switch (singlineItems[0].Fraction) {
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
                            totalUsed +=  (parseFloat(singlineItems[0].Quantity) * feet);
                        }
                    }
                }
            }

            if (totalUsed > 0) {

                let currentDiscountToUse;
                let nextDiscountToUse;
                for (let i = 0; i < discountInfo.levels.length; i++) {
                    if (discountInfo.levels[i].feet <= totalUsed) {
                        if (!currentDiscountToUse || currentDiscountToUse.feet < discountInfo.levels[i].feet) {
                            currentDiscountToUse = discountInfo.levels[i];
                        }
                    }
                    if (discountInfo.levels[i].feet > totalUsed) {
                        if (!nextDiscountToUse || nextDiscountToUse.feet > discountInfo.levels[i].feet) {
                            nextDiscountToUse = discountInfo.levels[i];
                        }
                    }
                }
                let grandTotal = component.get('v.grandTotal');
                if (currentDiscountToUse && grandTotal) {
                    let message = $A.get("$Label.c.Bulk_Current_Discount_Message")
                                    .replace('{!AMOUNT}', (currentDiscountToUse.discount * grandTotal / 100).toFixed(2));
                    component.set('v.discountCurrentMessage', message);
                }
                if (nextDiscountToUse) {
                    let message = $A.get("$Label.c.Bulk_Discount_Message")
                                    .replace('{!FEET}', (nextDiscountToUse.feet - totalUsed).toFixed(0))
                                    .replace('{!DISCOUNT}', nextDiscountToUse.discount);
                    component.set('v.discountNextMessage', message);
                }
            }
        }
    },
    
    addToOrder : function(component, event, helper) {
        
        var action = component.get("c.addToOrder");
        var clearanceProduct = component.get('v.clearanceProducts');
        
        var items = [];
        var lineItems = component.get('v.lineItems');
        console.log(lineItems);
        for (var i = 0; i < lineItems.length; i++) {
            if (lineItems[i].Deleted != true) {
                if (isNaN(lineItems[i].Inches)) {
                    lineItems[i].Inches = 0;
                }
                if (lineItems[i].Fraction == null || lineItems[i].Fraction == '') {
                    lineItems[i].Fraction = '0';
                }
                lineItems[i].ProductId = component.get('v.productId');
                items.push(lineItems[i]);
            }
        }
        if(component.get("v.clearanceCoil")==true){
            console.log('clear coil is true');
            var SingleLineItem = component.get('v.SingleLineItem');
            for (var i = 0; i < SingleLineItem.length; i++) {
                if (SingleLineItem[i].Deleted != true) {
                    SingleLineItem[i].ProductId = component.get('v.productId');
                    SingleLineItem[i].isRunOff = true;
                    items.push(SingleLineItem[i]);
                }
            }
        }
        
        var orderId = component.get('v.recordId');
        if (orderId == '') {
            orderId = null;
        }
        var topsheet = component.get('v.topsheet');
        if (topsheet == '') {
            topsheet = false;
        }
        
        var bottomsheet = component.get('v.bottomsheet');
        if (bottomsheet == '') {
            bottomsheet = false;
        }
        
        var bottomforksheet = component.get('v.bottomforksheet');
        if (bottomforksheet == '') {
            bottomforksheet = false;
        }
        console.log('items is ');
        console.log(items[0]);
        action.setParams({ orderId : orderId, items : items, topsheet : topsheet, bottomsheet : bottomsheet, bottomforksheet : bottomforksheet, clearanceID : clearanceProduct });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                if (retValue.success) {
                    // Redirect to order page
                    var urlEvent = $A.get("e.force:navigateToURL");
                    urlEvent.setParams({
                        "url": component.get('v.baseURL') + '/order-details?orderId=' + retValue.recordId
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
    },
    
    addToQuote : function(component, event, helper) {
        
        var action = component.get("c.addToQuote");
        
        var items = [];
        var lineItems = component.get('v.lineItems');
        for (var i = 0; i < lineItems.length; i++) {
            if (lineItems[i].Deleted != true) {
                if (isNaN(lineItems[i].Inches)) {
                    lineItems[i].Inches = 0;
                }
                if (lineItems[i].Fraction == null || lineItems[i].Fraction == '') {
                    lineItems[i].Fraction = '0';
                }
                lineItems[i].ProductId = component.get('v.productId');
                items.push(lineItems[i]);
            }
        }
        
        var quoteId = component.get('v.recordId');
        if (quoteId == '') {
            quoteId = null;
        }
        
        var topsheet = component.get('v.topsheet');
        if (topsheet != true) {
            topsheet = false;
        }
        
        var bottomsheet = component.get('v.bottomsheet');
        if (bottomsheet != true) {
            bottomsheet = false;
        }
        
        var bottomforksheet = component.get('v.bottomforksheet');
        if (bottomforksheet == '') {
            bottomforksheet = false;
        }
        
        action.setParams({ quoteId : quoteId, items : items, topsheet : topsheet, bottomsheet : bottomsheet, bottomforksheet : bottomforksheet });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                if (retValue.success) {
                    // Redirect to quote page
                    var urlEvent = $A.get("e.force:navigateToURL");
                    urlEvent.setParams({
                        "url": component.get('v.baseURL') + '/quote-details?quoteId=' + retValue.recordId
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
    },
    
    CalculateTotals : function(component, event, helper) {
        
        var product = component.get('v.product');
        var lineItems = component.get('v.lineItems');
        var singlineItems = component.get('v.SingleLineItem');
        var totalOrder = 0;
        var totalLF = 0;
        
        for (var i = 0; i < lineItems.length; i++) {
            if (!lineItems[i].Deleted) {
                lineItems[i].TotalPrice = 0;
                if (!isNaN(parseFloat(lineItems[i].Quantity))) {
                    if (product.product.Material_Record_Type__c == 'PRODUCT' || product.product.Material_Record_Type__c == 'Not Applicable') {
                        lineItems[i].TotalPrice = parseFloat(lineItems[i].Quantity) * product.price;
                    } else {
                        var feet = 0;
                        if (!isNaN(parseFloat(lineItems[i].Feet))) {
                            feet = parseFloat(lineItems[i].Feet);
                        }
                        if (!isNaN(parseFloat(lineItems[i].Inches))) {
                            feet += parseFloat(lineItems[i].Inches / 12);
                        }
                        
                        switch (lineItems[i].Fraction) {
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
                        lineItems[i].TotalPrice = parseFloat(lineItems[i].Quantity) * feet * product.price;
                    }
                    totalLF +=  (parseFloat(lineItems[i].Quantity) * feet);
                }
                totalOrder += lineItems[i].TotalPrice;
            }
        }
        if(component.get("v.clearanceCoil")==true){
            if(singlineItems != null){
                if (!singlineItems[0].Deleted) {
                    singlineItems[0].TotalPrice = 0;
                    if (!isNaN(singlineItems[0].Quantity)) {
                        if (product.product.Material_Record_Type__c == 'PRODUCT' || product.product.Material_Record_Type__c == 'Not Applicable') {
                            singlineItems[0].TotalPrice = parseFloat(singlineItems[0].Quantity) * product.price;
                        } else {
                            var feet = 0;
                            if (!isNaN(parseFloat(singlineItems[0].Feet))) {
                                feet = parseFloat(singlineItems[0].Feet);
                            }
                            if (!isNaN(parseFloat(singlineItems[0].Inches))) {
                                feet += parseFloat(singlineItems[0].Inches / 12);
                            }
                            
                            switch (singlineItems[0].Fraction) {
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
                            singlineItems[0].TotalPrice = parseFloat(singlineItems[0].Quantity) * feet * product.price;
                        }
                        totalLF +=  (parseFloat(singlineItems[0].Quantity) * feet);
                    }
                    totalOrder += singlineItems[0].TotalPrice;
                }
            }
            totalOrder = product.price * product.lfAvailable;
        }
        
        component.set('v.lineItems', lineItems);
        component.set('v.SingleLineItem', singlineItems);
        component.set('v.grandTotal', totalOrder);
        
        var productTotalLF = component.get('v.product.lfAvailable');
        
        totalLF = productTotalLF - totalLF;
        component.set('v.grandtotalLF', totalLF);
        
        
    }
})