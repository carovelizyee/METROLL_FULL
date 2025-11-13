({
    doInit : function(component, event, helper) {
        console.log('in doInit');
        helper.getDetailsOfOrder(component, event, helper);
        //helper.checkPickupDateTime(component, event, helper);
    },
    closeScheduleModal:function(component,event,helper){ 
        //console.log('in close schedule model');   
        //component.set('v.openSchedulePickup',false);
        component.set('v.enableTimeZone',false);
        component.set("v.timeHourList",[]);
        component.set("v.timeMinuteList",[]);
        //$.modal.close();
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
        //$('#modalwindow').modal('hide');
    },
	scriptsLoaded : function(component, event, helper) {
        console.log('in script');
        helper.showSpinner(component);

        helper.getOrderReadyDate(component, event, helper);
        helper.loadHolidays(component, event, helper); 

        //var listOfDateBlock = component.get("v.listOfHoliday");
        
        //console.log('listOfDateBlock',listOfDateBlock);
        
        //}
        helper.hideSpinner(component);
    },
	handleHourChange : function(component, event, helper) {

        var hour = component.get("v.selectedHour");
        const hourMap = component.get("v.timeSlotMap");
        var minuteList = [];
        for(var min in hourMap[hour]) {
            minuteList.push({ 'label':hourMap[hour][min], 'value':hourMap[hour][min].toString() });
        }
        component.set("v.timeMinuteList",minuteList);
        var selectedHourMinute= minuteList[0].value;
        component.set("v.selectedMinute",selectedHourMinute); 
        //component.set("v.selectedMinute","00");
    
    },
    
	handleTimeChange : function(component, event, helper) {
        //this.handleHourChange();

        var formattedValue;
        var hour = component.get("v.selectedHour");
        var minute = component.get("v.selectedMinute");
        
        /*if(component.get("v.selectedMeridiem") == 'PM') {
        if(hour != 12)
        hour = Number(hour) + 12;
        } else {
        if(hour == 12)
        hour = 0;
        }*/
        /*var timeForm = Number(hour) +'.'+ (Number(minute) / 0.6);
        var timeForm2 = Number(timeForm)*3600000;
        formattedValue = hour + ':' + minute + ':00';
        component.set('v.value', timeForm2);
        component.set('v.formattedValue', formattedValue);*/
    },

	onchangemodelfunction: function(component, event, helper) {
        console.log('in on onchangemodelfunction');
        component.set("v.timeHourList",[]);
        component.set("v.timeMinuteList",[]);
        component.set("v.selectedHour","00");
        component.set("v.selectedMinute","00");
        helper.showSpinner(component);

        var checkSelectedDate = component.get('v.datePickerSelectDate');
        if(checkSelectedDate != null && checkSelectedDate != ''){
            console.log('in enableTimeZone');
            component.set('v.enableTimeZone',true);
            helper.getBusinessHoursHlpr(component, event, helper);
        }
        else{
            helper.showToast(component, event, 'Warning!', 'Warning', 'Please Select Date First.');
            //helper.hideSpinner(component);
        }
        
        helper.hideSpinner(component);
    },

    updatePickupDateTime: function(component, event, helper) {  
    	helper.updatePickupDateTimeHlpr(component, event, helper);
    }
})