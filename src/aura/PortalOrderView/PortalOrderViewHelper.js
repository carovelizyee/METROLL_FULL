({
    getOrderDetails : function(component, event, helper) {

        var action = component.get("c.getOrderDetails");

        action.setParams({ orderId : component.get('v.recordId') });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.record', JSON.parse( JSON.stringify(retValue)));
				var items = [];
        		var lineItems = component.get('v.record.lines');
        		for (var i = 0; i < lineItems.length; i++) {
                	if (lineItems[i].OLIDesc.includes('Utility')) {
                    	lineItems[i].Clearance = true;
                	}
                	items.push(lineItems[i]);
        		}
				component.set('v.record.lines', items);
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

    getQuoteDetails : function(component, event, helper) {

        var action = component.get("c.getQuoteDetails");

        action.setParams({ quoteId : component.get('v.recordId') });
	
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.record', retValue);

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

    displayInvoicesToPayMessage : function(component, event, helper, orderId) {

        var action = component.get("c.getInvoicesToPayMessage");
        action.setParams({ orderId : orderId });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.invoicesToPayMessage', retValue);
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

    displayInvoicesToPay : function(component, event, helper, orderId) {

        var action = component.get("c.getInvoicesToPay");
        action.setParams({ orderId : orderId });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.invoicesToPay', retValue);
                component.set('v.invoicesToPayModal', true);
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

    convertToOrder : function(component, event, helper) {
         var action = component.get("c.CheckAllowQuoteConversion");

        action.setParams({ quoteId : component.get('v.recordId') });

        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('CheckAllowQuoteConversion',state)
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                console.log('CheckAllowQuoteConversion',retValue)
                if (retValue) {
                  
                    this.convertQuoteToOrder(component, event, helper);
                } else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": "You can not convert this quote ",
                        "type": "error",
                        "mode": "sticky"
                    });
                    toastEvent.fire();
                }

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
    
    createInvoiceAndPay: function(component, event, helper, orderId) {

        var action = component.get("c.createInvoiceToPay");

        action.setParams({ orderId : orderId });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                if (retValue.success) {
                    var urlEvent = $A.get("e.force:navigateToURL");
                    urlEvent.setParams({
                        "url": component.get('v.baseURL') + '/invoice-pay?paymentMethod=' + component.get('v.paymentType') + '&invoiceId=' + retValue.recordId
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

                    component.set('v.working', false);
                }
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

    createPayOnArrivalTask : function(component, event, helper, orderId) {

        var action = component.get("c.createPayOnArrivalTask");

        action.setParams({ orderId : orderId });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                if (retValue.success) {
                    // Redirect to order page
                    var urlEvent = $A.get("e.force:navigateToURL");
                    urlEvent.setParams({
                        "url": component.get('v.baseURL') + '/order-view?orderId=' + orderId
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

                    component.set('v.working', false);
                }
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
    
    convertQuoteToOrder: function(component, event, helper){
        var action = component.get("c.convertToOrder");
        var record = component.get('v.record');

        action.setParams({ quoteId : component.get('v.recordId'), quotePO : record.refPO });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();

                if (retValue.success) {

                    let paymentType = component.get('v.paymentType');
                    if (paymentType == 'us_bank_account' || paymentType == 'card') {
                        helper.createInvoiceAndPay(component, event, helper, retValue.recordId);
                    } else {
                        // Redirect to order page
                        var urlEvent = $A.get("e.force:navigateToURL");
                        urlEvent.setParams({
                            "url": component.get('v.baseURL') + '/order-confirmed?orderId=' + retValue.recordId
                        });
                        urlEvent.fire();
                    }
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
    
    quoteLineEstimateUpdatePrice : function(component, event, helper) {
        var action = component.get("c.quoteLineEstimateUpdatePrice");
        action.setParams({ quoteId : component.get('v.recordId') });
        var recId = component.get('v.recordId');
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
            console.log("Mass Update Helper success");
				 
                var retValue = response.getReturnValue();
                 console.log("return value New_Sales_Price__c"+retValue[0].New_Sales_Price__c);
                 console.log("return value Base_Cost_Price__c"+retValue[0].Base_Cost_Price__c);
                 console.log("return value Overwrite_System_Price__c"+retValue[0].Overwrite_System_Price__c);
                console.log("return value Sales_Price__c"+retValue[0].Sales_Price__c);


                    // Redirect to quote view page
                    var urlEvent = $A.get("e.force:navigateToURL");
                    urlEvent.setParams({
                        "url": component.get('v.baseURL') + '/quote-view?quoteId=' + recId
                    });
                    urlEvent.fire();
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

    showMessage : function(message,isSuccess) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": isSuccess?"Success!":"Error!",
            "type":isSuccess?"success":"error",
            "message": message
        });
        toastEvent.fire();
    },
    
  
     saveFileIntoContentDocument:function(component){
         console.log('SaveFileIntoContentDocument');
         var lineItemFileList=component.get("v.lineItemFileList");
         
         var jsonString=JSON.stringify(lineItemFileList); 
         console.log('jsonString',jsonString);
         console.log('SaveFileIntoContentDocument List',JSON.parse(JSON.stringify(lineItemFileList)));
         
         var action = component.get("c.saveFileInContentDocument");
         
         action.setParams({ fileJsonString :jsonString });
         
         action.setCallback(this, function(response) {
             var state = response.getState();
             if (state === "SUCCESS") {
                 var retValue = response.getReturnValue();
                 console.log("retValue"+retValue);
                 component.set("v.isModalOpen", false);
                 $A.get('e.force:refreshView').fire();  
                  var toastEvent = $A.get("e.force:showToast");
                  toastEvent.setParams({
                    "title": "Success!",
                    "message":'Files Uploaded Successfully',
                    "type": "success",
                    "mode": "sticky"
                });
                toastEvent.fire();
             }
             else if (state === "INCOMPLETE") {
                 // do something
                  component.set("v.isModalOpen", false);
                  var toastEvent = $A.get("e.force:showToast");
                  toastEvent.setParams({
                    "title": "Error!",
                    "message":'Please upload file for all quote Item',
                    "type": "error",
                    "mode": "sticky"
                });
                toastEvent.fire();
                $A.get('e.force:refreshView').fire(); 
             }
                 else if (state === "ERROR") {
                     var errors = response.getError();
                     if (errors) {
                         if (errors[0] && errors[0].message) {
                             console.log("Error message: " + errors[0].message);
                             component.set("v.isModalOpen", false);
                             $A.get('e.force:refreshView').fire();
                         }
                     } else {
                         console.log("Unknown error");
                         component.set("v.isModalOpen", false);
                         $A.get('e.force:refreshView').fire();
                     }
                 }
         });
         
         $A.enqueueAction(action);
     },
    
   
    
    checkQuoteLIRoofPitch:function(component, event, helper){
        var self=this;
        console.log("doCheckQuoteLIRoofPitch.");
        var action = component.get("c.doCheckQuoteLIRoofPitch");
        action.setParams({ quoteRecordId : component.get('v.recordId') });
        
        action.setCallback(this, function(response) {
            console.log("in set callback.");
            component.set('v.working', false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                console.log("Response Value: "+JSON.stringify(response.getReturnValue()));
                if (retValue.isRoofPitchRequired){                   
                    console.log("Covert Into to Order"); 
                    self.convertToOrder(component, event, helper);                               
                } else{
                    component.set("v.roofPitchReqLineItems", retValue.quoteLineEstimateList);               
                    
                    component.set("v.isRoofPitchModalOpen", true);
                    /*  var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Error!",
                            "message": "Products Roof Pitch required",
                            "type": "error"
                        });
                        toastEvent.fire();*/
                        return;
                    }
                }
                else if (state === "INCOMPLETE") {
                    console.log('in INCOMPLETE.')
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
        console.log("above else stmt.");
        component.set('v.working', true);
        $A.enqueueAction(action);
    },
    
  saveRoofPitchForQuoteLineItem:function(component){
    console.log('saveRoofPitchForQuoteLineItem');
    var roofPitchReqLIList=component.get("v.roofPitchReqLIList");
    
    var jsonString=JSON.stringify(roofPitchReqLIList); 
    console.log('jsonString',jsonString);
    console.log('saveRoofPitchForQuoteLineItem List',JSON.parse(JSON.stringify(roofPitchReqLIList)));
    
    var action = component.get("c.saveRoofPitchForQuoteLineItem");
    
    action.setParams({ roofPitchJsonString :jsonString });

    action.setCallback(this, function(response) {
        var state = response.getState();
        if (state === "SUCCESS") {
            var retValue = response.getReturnValue();
           
            console.log("retValue"+retValue);
            component.set("v.isRoofPitchModalOpen", false);
            $A.get('e.force:refreshView').fire();  
         
            if(retValue==true){
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Success!",
                    "message":'Roof Pitch Updated Successfully',
                    "type": "success",
                    "mode": "sticky"
                });
                toastEvent.fire();
            }
        }
        else if (state === "INCOMPLETE") {
            // do something
            component.set("v.isRoofPitchModalOpen", false);
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Error!",
                "message":'Please upload file for all quote Item',
                "type": "error",
                "mode": "sticky"
            });
            toastEvent.fire();
            $A.get('e.force:refreshView').fire(); 
        }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                        component.set("v.isRoofPitchModalOpen", false);
                        $A.get('e.force:refreshView').fire();
                    }
                } else {
                    console.log("Unknown error");
                    component.set("v.isRoofPitchModalOpen", false);
                    $A.get('e.force:refreshView').fire();
                }
            }
    });

   $A.enqueueAction(action);
},

    loadHolidays : function(component, event, helper) {
        helper.showSpinner(component); 
        console.log('in load hoildays');
        var action = component.get("c.getHolidayDates");
        //action.setParams();
            console.log('in 2');
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var retValue = response.getReturnValue();
                    component.set('v.listOfHoliday', retValue);
                    console.log('list of hoildays',retValue);   
                    
                    //console.log('test point 1.0');
                    var dateCount = component.get("v.listOfHoliday").length;
                    //console.log('test point 1.1');
                    
                    var listofhoilday2 = [];
                    var listOfHoliday =component.get("v.listOfHoliday");
                    //console.log('test point 1.2', dateCount);
                    for (var i = 0; i < dateCount; i++) {
                        listofhoilday2.push(listOfHoliday[i].ActivityDate);
                        //console.log('test point 1.3');
                        //console.log('Holiday date::',listOfHoliday[i]);
                        //console.log('hasOwnProperty::',listOfHoliday[i].hasOwnProperty("ActivityDate"));
                    }
                    $(document).ready(function(){ 
                    //Restrict past date selection in date picker  
                        $( "#datepickerId" ).datepicker({
                            beforeShowDay: function(date) {  
                                console.log('in date picker'); 
                                /*var scheduleDate = component.get("v.record.shipPickupDate");
                                var scheduleTime = component.get("v.record.pickupTime");
                                var scheduleCheckbox = component.get("v.record.orderSchedule");
                                if(scheduleDate!=null && scheduleTime!=null && scheduleCheckbox ==true){
                                    var today = new Date(); 
                                }
                                else{
                                    var today = new Date(component.get("v.orderReadyDate"));  
                                } */ 
                                var today = new Date();
                               
                                //var today = $A.localizationService.formatDate(component.get("v.orderReadyDate"), "MMM DD YYYY, hh:mm:ss a");
                                //console.log('orderReadyDate format',today);   
                                //console.log('date > today::', date > today);
                                //console.log('listOfHoliday.CONTAINS(ActivityDate, date)', listOfHoliday.CONTAINS(ActivityDate, date));
                                //console.log('date format',date);                     
                                    if(date > today){
                                        //console.log('date > today::', date > today);
                                        let mm = date.getMonth() + 1; 
                                        let dd = date.getDate();

                                        if (dd < 10) dd = '0' + dd;
                                        if (mm < 10) mm = '0' + mm;
                                        const yyyy = today.getFullYear();

                                        var strdate =  yyyy+'-'+ mm + '-' +dd;
                                        if(listofhoilday2.indexOf(strdate) > -1){
                                            return [false];
                                        }
                                        else{
                                            var noWeekend = $.datepicker.noWeekends(date);
                                            if (noWeekend[0]) {
                                                return [true];
                                            } else {
                                                return [false];
                                            }
                                        }                            
                                    }                                   
                                    else{
                                        //console.log('else');
                                        return [false];
                                    }                      
                            },
                            //beforeShowDay: $.datepicker.noWeekends,
                            onSelect: function(date) {
                                console.log('date selected',date);
                                component.set('v.datePickerSelectDate',date);
                                component.set('v.enableTimeZone',false);
                                //component.set('v.enableTimeZone',true);
                                    
                                    /*var enableTimeZone = component.get('v.enableTimeZone',true);
                                    console.log('enableTimeZone::',enableTimeZone);
                                    if(enableTimeZone == true){
                                        console.log('in enableTimeZone');
                                    //setTimeout(function(){ helper.getBusinessHoursHlpr(component, event, helper);}, 2000);
                                    
                                }*/
                                component.set("v.timeHourList",[]);
                                component.set("v.timeMinuteList",[]);
                                
                            }
                        });                       

                    });
                }            
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            helper.showSpinner(component);
                            console.log("Error message: " + errors[0].message);
                        }
                    } else {
                        helper.showSpinner(component);
                        console.log("Unknown error");
                    }
                }
            });  
            helper.hideSpinner(component);      
        $A.enqueueAction(action);

    },

    getOrderReadyDate : function(component, event, helper) {
        helper.showSpinner(component); 
        console.log('in getOrderReadyDate');
        console.log('orderid_1',component.get("v.recOrderId"));
        var orderId = component.get("v.recOrderId");

        var action = component.get("c.getOrderReadyDate");
        action.setParams({
                orderId : orderId
        });
        console.log('in 2');

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                
                var retValue = response.getReturnValue();
                component.set('v.orderReadyDate', retValue);
                console.log('order ready date',component.get("v.orderReadyDate"));   
                helper.hideSpinner(component);             
            }            
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showSpinner(component);
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    helper.showSpinner(component);
                    console.log("Unknown error");
                }
            }
        });       
        helper.hideSpinner(component); 
        $A.enqueueAction(action);
    },

    getBusinessHoursHlpr : function(component, event, helper) {
        helper.showSpinner(component); 
        console.log('in getBusinessHoursHlpr');
        //var selectDate = component.find("DateId").get("v.value");
        var selectDate =  component.get("v.datePickerSelectDate");
        var orderID =  component.get("v.recOrderId");
        //let selectDate = $A.localizationService.formatDate(new Date(), component.get("v.datePickerSelectDate"));
        console.log('selectDate',selectDate);
        //alert(selectDate);
        var getBusinessHoursAction = component.get("c.getBusinessHours");
        getBusinessHoursAction.setParams({
            inputDateStr : selectDate.trim(),
            orderId : orderID
        });
        console.log('in 2.0');

        getBusinessHoursAction.setCallback(this, function(response) {
            console.log('in set call back of getBusinessHours');
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log('in SUCCESS');
                var retValue = response.getReturnValue();
                component.set('v.timeSlotMap', retValue);
                console.log('get Business Hours :: ',component.get("v.timeSlotMap"));   
                            
                //time picker 
                var hourList = [];
                var minuteList = [];
                //alert(JSON.stringify(retValue));
                /*retValue.forEach((value, key) => {
                    //console.log(value, key); // 👉️ Chile country, 30 age
                    hourList.push(key);
                });*/
                for (var m in response.getReturnValue()){
                    hourList.push({ 'label':m, 'value':m.toString() });
                }
                /*for(var i = 0; i <= 59; i++) {
                    var x = (i + '').length == 1 ? ('0' + i) : i;
                    if(x > 0 && x <= 12)
                    hourList.push({ 'label':x, 'value':x.toString() });
                    if((Number(x) % 10) == 0)
                    minuteList.push({ 'label':x, 'value':x.toString() });
                }*/
                console.log('hourList :: ',hourList);   
                //component.set("v.timeHourList",hourList);
                
                if(hourList.length > 0){
                    console.log('in if');
                    component.set("v.timeHourList",hourList);
                }
                else{
                    helper.showToast(component, event, 'Warning!', 'Warning', 'All Slot booked for '+ selectDate);
                }
                helper.hideSpinner(component);
                //component.set("v.timeMinuteList",minuteList);        
                //var value = component.get('v.value');
            }            
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showSpinner(component);
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    helper.showSpinner(component);
                    console.log("Unknown error");
                }
            }
        });      
        helper.hideSpinner(component);  
        $A.enqueueAction(getBusinessHoursAction);
    },

    updatePickupDateTimeHlpr : function(component, event, helper) {
        helper.showSpinner(component);
        console.log('in updatePickupDateTimeHlpr');
        var orderId =  component.get("v.recOrderId");
        console.log('orderId',orderId);
        var selectDate =  component.get("v.datePickerSelectDate");
        console.log('selectDate',selectDate);
        var hour = component.get("v.selectedHour");
        console.log('hour',hour);
        var minute = component.get("v.selectedMinute");
        console.log('minute',minute);

        if(selectDate != null){
            var dates = new Date(selectDate);            
            var year = dates.getFullYear();
            var month = dates.getMonth();
            var day = dates.getDate();
            var date = new Date(Date.UTC(year, month, day, 0, 0, 0, 0));   
            console.log(date.toUTCString());
            
            var pstScheduledate = new Date(date.toUTCString());
            var year = pstScheduledate.getFullYear();
            var month = pstScheduledate.getMonth();
            var day = pstScheduledate.getDate();
            var formateDate = (month+1) + '/' + day + '/' + year;
            console.log('formateDate', formateDate);

            if(hour != null && minute !=null && hour != '00' && minute != '00'){
                var updatePickupDateTimeAction = component.get("c.updateOrderPickupDateTime");
                updatePickupDateTimeAction.setParams({
                    orderId : orderId,
                    selectdate : formateDate.trim(),
                    selectTime: hour +':'+ minute
                });
                console.log('in 2.0 of update');

                helper.showSpinner(component);
                updatePickupDateTimeAction.setCallback(this, function(response) {
                    console.log('in set call back of updatePickupDateTimeHlpr');
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        console.log('in SUCCESS');
                        var retValue = response.getReturnValue();  
                        this.showToast(component, event, 'Success!', 'success', 'Schedule Pickup Date and Time Save Successfully.');
                        //$A.get('e.force:refreshView').fire();
                        component.set('v.openSchedulePickup',false);
                        component.set('v.enableTimeZone',false);
                        component.set("v.timeHourList",[]);
                        component.set("v.timeMinuteList",[]);
                        component.set('v.datePickerSelectDate',"");                      

                        component.set("v.selectedHour","00");
                        component.set("v.selectedMinute","00");
                        helper.hideSpinner(component);
                        $A.get('e.force:refreshView').fire();
                        /*var urlEvent = $A.get("e.force:navigateToURL");
                        urlEvent.setParams({
                        "url": component.get("v.baseURL") + "/account"
                        });
                        urlEvent.fire();*/
                    }            
                    else if (state === "ERROR") {
                        var errors = response.getError();
                        if (errors) {
                            if (errors[0] && errors[0].message) {
                                console.log("Error message: " + errors[0].message);
                                helper.hideSpinner(component);
                            }
                        } else {
                            console.log("Unknown error");
                            helper.hideSpinner(component);
                        }
                    }
                });    
                helper.hideSpinner(component);   
                $A.enqueueAction(updatePickupDateTimeAction);
            }
            else{
                helper.hideSpinner(component);
                helper.showToast(component, event, 'Warning!', 'Warning', 'Please Select Time First.');
            }
        }
        else{
            helper.hideSpinner(component);
            helper.showToast(component, event, 'Warning!', 'Warning', 'Please Select Date First.');
        }
        
        
    },

    updateClosedQuote : function(component, event, helper) {
        console.log('updateClosedQuote called from portalOrderViewHelper');
        var quoteId = component.get("v.quoteId");
        var selectValues = component.get("v.isSelectedValuesFromEvent");
        var otherValue = component.get("v.quoteOtherResoan");
        selectValues = selectValues.toString();
        selectValues= selectValues.replaceAll(',', ';');       
        component.set('v.working', true);
        var action = component.get("c.closeQuote");	
        console.log('quoteId::',quoteId);
        console.log('selectvalue::',selectValues);
        console.log('otherValue::',otherValue);
        action.setParams({
            qouteId : quoteId,
            reasonValue : selectValues,
            qouteOtherValue : otherValue
        });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            component.set('v.working', false);
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.openmodel',false);
                component.set('v.values','');
                component.set('v.quoteOtherResoan','');
                //$A.get('e.force:refreshView').fire();

                var urlEvent = $A.get("e.force:navigateToURL");
                urlEvent.setParams({
                "url": component.get("v.baseURL") + "/account"
                });
                urlEvent.fire();

               this.showToast(component, event, 'Success!', 'success', 'Quote Closed Successfully.');
            }
            else if (state === "INCOMPLETE") {
                $A.get('e.force:refreshView').fire();
                this.showToast(component, event, 'Error!', 'error', 'State is INCOMPLETE Quote not Close.');
                /*var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Error!",
                    "message":"State is INCOMPLETE Quote not Close.",
                    "type": "error"
                });
                toastEvent.fire();*/
            }
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            console.log("Error message: " + errors[0].message);
                            $A.get('e.force:refreshView').fire();
                            this.showToast(component, event, 'Error!', 'error', 'State is INCOMPLETE Quote not Close.');
                            /*var toastEvent = $A.get("e.force:showToast");
                            toastEvent.setParams({
                                "title": "Error!",
                                "message":"State is INCOMPLETE Quote not Close.",
                                "type": "error"
                            });
                            toastEvent.fire();*/
                        }
                    } else {
                        console.log("Unknown error");
                    }
                }
        });
        
        $A.enqueueAction(action);
        
    },

    showToast : function(component, event, title, type, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : title,
            message: message,
            //duration:' 5000',
            //key: 'info_alt',
            type: type,
            mode: 'pester'
        });
        toastEvent.fire();
    },
    // function automatic called by aura:waiting event  
    showSpinner: function(component, event, helper) {
        //console.log('in showSpinner');
        // remove slds-hide class from mySpinner
        var spinner = component.find("mySpinner");
        $A.util.removeClass(spinner, "slds-hide");
    },
    
    // function automatic called by aura:doneWaiting event 
    hideSpinner : function(component,event,helper){
        //console.log('in hideSpinner');
        // add slds-hide class from mySpinner    
        var spinner = component.find("mySpinner");
        $A.util.addClass(spinner, "slds-hide");
    }   
    
})