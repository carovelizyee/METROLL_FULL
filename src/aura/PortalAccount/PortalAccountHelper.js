({
    loadDetails : function(component, event, helper) {
        // Check for Nulls
        var pageinvoicecurrently = component.get("v.currentPageInvoices");
        if(pageinvoicecurrently == null || pageinvoicecurrently == ''){
            component.set("v.currentPageInvoices",1);
        }

        var action = component.get("c.accountLists");
        action.setParams({ limitNo : component.get("v.limitNo"), orderBy : component.get("v.orderBy"), pageDraft : component.get("v.currentPageDraft"),
                          pageOpen : component.get("v.currentPageOpenQuotes"), pageInProgress : component.get("v.currentPageInprogress"), 
                          pageCompleted : component.get("v.currentPageCompleted"), pageClosed : component.get("v.currentPageClosed"), pageInvoice : component.get("v.currentPageInvoices"),
                          pagePayment: 1,
                          pagePickupDelivered: component.get("v.currentPagePickupDelivered")
                         });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.recordDetails', retValue);
                console.log('retValue',retValue);
                component.set('v.noPagesDraft', retValue.noPagesDraft);
                component.set('v.noPagesOpenQuotes', retValue.noPagesOpenQuotes);
                component.set('v.noPagesInprogress', retValue.noPagesInprogress);
                component.set('v.noPagesCompleted', retValue.noPagesCompleted);
                 component.set('v.noPagesPickupDelivered', retValue.noPagesPickupDelivered);
                component.set('v.noPagesClosed', retValue.noPagesClosed);
                component.set('v.noPagesInvoices', retValue.noPagesInvoices);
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
    
    updateClosedQuote : function(component, event, helper) {
        var quoteId = component.get("v.quoteId");
        var selectValues = component.get("v.values");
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
                $A.get('e.force:refreshView').fire();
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
    

    loadHolidays : function(component, event, helper) {
        helper.showSpinner(component); 
        console.log('in load hoildays');
        var action = component.get("c.getHolidayDates");
        //action.setParams();
            console.log('in 2');
            action.setCallback(this, function(response) {
                var state = response.getState();
                console.log('=======');
                console.log('state',state);
                if (state === "SUCCESS") {
                    var retValue = response.getReturnValue();
                    
                    component.set('v.listOfHoliday', retValue);
                    console.log('list of hoildays',retValue);   
                    
                    console.log('test point 1.0');
                    var dateCount = component.get("v.listOfHoliday").length;
                    console.log('test point 1.1');
                    
                    var listofhoilday2 = [];
                    var listOfHoliday =component.get("v.listOfHoliday");
                    console.log('test point 1.2', dateCount);
                    for (var i = 0; i < dateCount; i++) {
                        listofhoilday2.push(listOfHoliday[i].ActivityDate);
                        
                        //console.log('Holiday date::',listOfHoliday[i]);
                        //console.log('hasOwnProperty::',listOfHoliday[i].hasOwnProperty("ActivityDate"));
                    }
                    console.log('test point 1.3');
                    $(document).ready(function(){ 
                    //Restrict past date selection in date picker  
                        console.log('test point 1.4');
                        $( "#datepickerId" ).datepicker({
                            beforeShowDay: function(date) {   
                                
                                var today = new Date(); 
                                                      
                                //var today = $A.localizationService.formatDate(component.get("v.orderReadyDate"), "MMM DD YYYY, hh:mm:ss a");
                                console.log('orderReadyDate format',today);   
                                //console.log('date > today::', date > today);
                                //console.log('listOfHoliday.CONTAINS(ActivityDate, date)', listOfHoliday.CONTAINS(ActivityDate, date));
                                console.log('date format',date);                     
                                    if(date > today){
                                        console.log('date > today::', date > today);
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
            var formateDate = (month+1) + '/' + (day+1) + '/' + year;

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
                        //$A.get('e.force:refreshView').fire();
                        var urlEvent = $A.get("e.force:navigateToURL");
                        urlEvent.setParams({
                        "url": component.get("v.baseURL") + "/account"
                        });
                        urlEvent.fire();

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
        console.log('in showSpinner');
        // remove slds-hide class from mySpinner
        var spinner = component.find("mySpinner");
        console.log('spinner',spinner);
        $A.util.removeClass(spinner, "slds-hide");
    },
     
    // function automatic called by aura:doneWaiting event 
    hideSpinner : function(component,event,helper){
        console.log('in hideSpinner');
        // add slds-hide class from mySpinner    
        var spinner = component.find("mySpinner");
        console.log('spinner',spinner);
        $A.util.addClass(spinner, "slds-hide");
    }
    
    
 })