({
    getDetailsOfOrder : function(component, event, helper) {
        console.log('in getDetailsOfOrder');
        var orderId = component.get("v.recordId");
        console.log('orderId',orderId);
        var action = component.get("c.getOrderDetails");
        action.setParams({
            "orderId" : orderId
        });
        console.log('in 2');

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                
                var retValue = response.getReturnValue();
                component.set('v.orderRecord', retValue);
                console.log('order data retValue',component.get("v.orderRecord"));
                helper.hideSpinner(component); 
                helper.checkPickupDateTime(component, event, helper);               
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
        $A.enqueueAction(action);
    },

    checkPickupDateTime:function(component, event, helper) {
        var pickupdate = component.get("{!v.orderRecord.shipPickupDate}");
        var pickupTime = component.get("{!v.orderRecord.pickupTime}");
        var orderSchedule = component.get("{!v.orderRecord.orderSchedule}");
        console.log('pickupdate',pickupdate);
        console.log('pickupTime',pickupTime);
        //component.set("v.setScheduleDate",pickupdate);
        //component.set("v.setScheduleTime",pickupTime);

        if(pickupdate != null){
            var dates = new Date(pickupdate);            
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
            //console.log('setScheduleTime',component.get("v.setScheduleTime"));
            component.set("v.setScheduleDate",formateDate);
            }
    
            let seconds;
            let minutes;
            let hours;
            
            if(pickupTime != null){
            seconds = Math.floor(pickupTime / 1000);
            minutes = Math.floor(seconds / 60);
            hours = Math.floor(minutes / 60);
          
            seconds = seconds % 60;
            
            minutes = seconds >= 30 ? minutes + 1 : minutes;
          
            minutes = minutes % 60;
    
            hours = hours % 24;
    
            console.log('hours :',hours);
            console.log('minutes :',minutes);
            }

            if((pickupdate!=null || pickupdate!=undefined) && (pickupTime!=null || pickupTime!=undefined) && orderSchedule==true){
                component.set("v.setScheduleDate",formateDate);
                console.log('checked pickup date and time');
                component.set('v.enableTimeZone',true);
                console.log('checked pickup date and time v1.0');
                component.set("v.selectedHour",hours);
                console.log('checked pickup date and time v2.0');
                console.log('checked selectedHour',component.get("v.selectedHour"));
                component.set("v.selectedMinute",minutes);
                console.log('checked pickup date and time v3.0');
                console.log('checked selectedMinute',component.get("v.selectedMinute"));
            }
    },

    loadHolidays : function(component, event, helper) {
        console.log('in load hoildays');
        helper.showSpinner(component);
        var action = component.get("c.getHolidayDates");
        //action.setParams();
            //console.log('in 2');
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var retValue = response.getReturnValue();
                    component.set('v.listOfHoliday', retValue);
                    //console.log('list of hoildays',retValue);   
                    
                    console.log('test point 1.0');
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
                                console.log('test point 1.4');  
                                var date1 = new Date(component.get("v.orderReadyDate"));
                                //console.log('date1',date1);
                                var date2 = new Date();
                                var today;
                                if(date1.getTime() > date2.getTime()){
                                    //date 1 is newer
                                    //console.log('date 1');
                                    today = new Date(component.get("v.orderReadyDate"));
                                }
                                else{
                                    //console.log('date 2');
                                    today = new Date();
                                }
                                //var today = new Date(component.get("v.orderReadyDate"));                     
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
                            helper.hideSpinner(component);
                            console.log("Error message: " + errors[0].message);
                        }
                    } else {
                        helper.hideSpinner(component);
                        console.log("Unknown error");
                    }
                }
            });   
            helper.hideSpinner(component);    
        $A.enqueueAction(action);
    },
    getOrderReadyDate : function(component, event, helper) {
        console.log('in getOrderReadyDate');
        helper.showSpinner(component);
        console.log('orderid_1',component.get("v.recordId"));
        var orderId = component.get("v.recordId");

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
        $A.enqueueAction(action);
    },

    getBusinessHoursHlpr : function(component, event, helper) {
        console.log('in getBusinessHoursHlpr');
        helper.showSpinner(component);
        //var selectDate = component.find("DateId").get("v.value");
        var selectDate =  component.get("v.datePickerSelectDate");
        var orderID =  component.get("v.recordId");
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
        $A.enqueueAction(getBusinessHoursAction);
    },
    
    updatePickupDateTimeHlpr : function(component, event, helper) {
        console.log('in updatePickupDateTimeHlpr');
        var orderId =  component.get("v.recordId");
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
                //console.log('selectdate',selectdate);
                console.log('in 2.0');
                helper.showSpinner(component);
                updatePickupDateTimeAction.setCallback(this, function(response) {
                    console.log('in set call back of updatePickupDateTimeHlpr');
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        console.log('in SUCCESS');
                        var retValue = response.getReturnValue();  
                        this.showToast(component, event, 'Success!', 'success', 'Schedule Pickup Date and Time Save Successfully.');
                        //component.set('v.openSchedulePickup',false);
                        var dismissActionPanel = $A.get("e.force:closeQuickAction");
                        dismissActionPanel.fire();
                        $A.get('e.force:refreshView').fire();
                        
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