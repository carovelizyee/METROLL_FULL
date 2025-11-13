({
    doInit : function(component, event, helper) {
        
        // Get base URL
        var urlString = document.location.href;
        var baseURL = urlString.substring(0, urlString.indexOf("/s"));
        component.set("v.baseURL", baseURL + '/s');
        //var UserName =  $A.get("$SObjectType.CurrentUser.Name");
        //cmp.set("v.UserName",(UserName));
        helper.loadDetails(component, event, helper);
    },
    
    scriptsLoaded : function(component, event, helper) {
        console.log('in script');
        //helper.showSpinner(component);

        helper.getOrderReadyDate(component, event, helper);
        helper.loadHolidays(component, event, helper); 

        //var listOfDateBlock = component.get("v.listOfHoliday");
        
        //console.log('listOfDateBlock',listOfDateBlock);
        
        //}
        //helper.hideSpinner(component);
    },
    
    filtersChanged : function(component, event, helper) {
        component.set('v.currentPageDraft', 1);
        component.set('v.currentPageOpenQuotes', 1);
        component.set('v.currentPageInprogress', 1);
        component.set('v.currentPageCompleted', 1);
        component.set('v.currentPagePickupDelivered', 1);
        component.set('v.currentPageClosed', 1);
        component.set('v.currentPageInvoices', 1);
        helper.loadDetails(component, event, helper);
        
    },
    prevPageDraft : function(component, event, helper) {
        
        if (component.get('v.currentPageDraft') > 1) {
            component.set('v.currentPageDraft', component.get('v.currentPageDraft') - 1);
            helper.loadDetails(component, event, helper);
        }
    },
    
    nextPageDraft : function(component, event, helper) {
        
        if (component.get('v.currentPageDraft') < component.get('v.noPagesDraft')) {
            component.set('v.currentPageDraft', component.get('v.currentPageDraft') + 1);
            helper.loadDetails(component, event, helper);
        }
    },
    loadMorePageDraft : function(component, event, helper) {
        
        if (component.get('v.currentPageDraft') < component.get('v.noPagesDraft')) {
            component.set('v.currentPageDraft', component.get('v.currentPageDraft') + 1);
            helper.loadDetails(component, event, helper);
        }
        var scrollOptions = {
            left: 0,
            top: 0,
            behavior: 'smooth'
        }
        window.scrollTo(scrollOptions);
    },
    prevPageOpenQuotes : function(component, event, helper) {
        
        if (component.get('v.currentPageOpenQuotes') > 1) {
            component.set('v.currentPageOpenQuotes', component.get('v.currentPageOpenQuotes') - 1);
            helper.loadDetails(component, event, helper);
        }
    },
    
    nextPageOpenQuotes : function(component, event, helper) {
        
        if (component.get('v.currentPageOpenQuotes') < component.get('v.noPagesOpenQuotes')) {
            component.set('v.currentPageOpenQuotes', component.get('v.currentPageOpenQuotes') + 1);
            helper.loadDetails(component, event, helper);
        }
    },
    loadMorePageOpenQuotes : function(component, event, helper) {
        
        if (component.get('v.currentPageOpenQuotes') < component.get('v.noPagesOpenQuotes')) {
            component.set('v.currentPageOpenQuotes', component.get('v.currentPageOpenQuotes') + 1);
            helper.loadDetails(component, event, helper);
        }
        var scrollOptions = {
            left: 0,
            top: 0,
            behavior: 'smooth'
        }
        window.scrollTo(scrollOptions);
    },
    prevPageInprogress : function(component, event, helper) {
        
        if (component.get('v.currentPageInprogress') > 1) {
            component.set('v.currentPageInprogress', component.get('v.currentPageInprogress') - 1);
            helper.loadDetails(component, event, helper);
        }
    },
    
    nextPageInprogress : function(component, event, helper) {
        
        if (component.get('v.currentPageInprogress') < component.get('v.noPagesInprogress')) {
            component.set('v.currentPageInprogress', component.get('v.currentPageInprogress') + 1);
            helper.loadDetails(component, event, helper);
        }
    },
    loadMorePageInprogress : function(component, event, helper) {
        
        if (component.get('v.currentPageInprogress') < component.get('v.noPagesInprogress')) {
            component.set('v.currentPageInprogress', component.get('v.currentPageInprogress') + 1);
            helper.loadDetails(component, event, helper);
        }
        var scrollOptions = {
            left: 0,
            top: 0,
            behavior: 'smooth'
        }
        window.scrollTo(scrollOptions);
    },
    prevPageCompleted : function(component, event, helper) {
        
        if (component.get('v.currentPageCompleted') > 1) {
            component.set('v.currentPageCompleted', component.get('v.currentPageCompleted') - 1);
            helper.loadDetails(component, event, helper);
        }
    },
    
    nextPageCompleted : function(component, event, helper) {
        
        if (component.get('v.currentPageCompleted') < component.get('v.noPagesCompleted')) {
            component.set('v.currentPageCompleted', component.get('v.currentPageCompleted') + 1);
            helper.loadDetails(component, event, helper);
        }
    },
    loadMorePageCompleted : function(component, event, helper) {
        
        if (component.get('v.currentPageCompleted') < component.get('v.noPagesCompleted')) {
            component.set('v.currentPageCompleted', component.get('v.currentPageCompleted') + 1);
            helper.loadDetails(component, event, helper);
        }
        var scrollOptions = {
            left: 0,
            top: 0,
            behavior: 'smooth'
        }
        window.scrollTo(scrollOptions);
    },
    
    prevPagePickupDelivered : function(component, event, helper) {
        
        if (component.get('v.currentPagePickupDelivered') > 1) {
            component.set('v.currentPagePickupDelivered', component.get('v.currentPagePickupDelivered') - 1);
            helper.loadDetails(component, event, helper);
        }
    },
    
    nextPagePickupDelivered : function(component, event, helper) {
        
        if (component.get('v.currentPagePickupDelivered') < component.get('v.noPagesPickupDelivered')) {
            component.set('v.currentPagePickupDelivered', component.get('v.currentPagePickupDelivered') + 1);
            helper.loadDetails(component, event, helper);
        }
    },
    loadMorePagePickupDelivered : function(component, event, helper) {
        
        if (component.get('v.currentPagePickupDelivered') < component.get('v.noPagesPickupDelivered')) {
            component.set('v.currentPagePickupDelivered', component.get('v.currentPagePickupDelivered') + 1);
            helper.loadDetails(component, event, helper);
        }
        var scrollOptions = {
            left: 0,
            top: 0,
            behavior: 'smooth'
        }
        window.scrollTo(scrollOptions);
    },
    prevPageClosed : function(component, event, helper) {
        
        if (component.get('v.currentPageClosed') > 1) {
            component.set('v.currentPageClosed', component.get('v.currentPageClosed') - 1);
            helper.loadDetails(component, event, helper);
        }
    },
    nextPageClosed : function(component, event, helper) {
        
        if (component.get('v.currentPageClosed') < component.get('v.noPagesClosed')) {
            component.set('v.currentPageClosed', component.get('v.currentPageClosed') + 1);
            helper.loadDetails(component, event, helper);
        }
    },
    loadMorePageClosed : function(component, event, helper) {
        
        if (component.get('v.currentPageClosed') < component.get('v.noPagesClosed')) {
            component.set('v.currentPageClosed', component.get('v.currentPageClosed') + 1);
            helper.loadDetails(component, event, helper);
        }
        var scrollOptions = {
            left: 0,
            top: 0,
            behavior: 'smooth'
        }
        window.scrollTo(scrollOptions);
    },
    prevPageInvoices : function(component, event, helper) {
        
        if (component.get('v.currentPageInvoices') > 1) {
            component.set('v.currentPageInvoices', component.get('v.currentPageInvoices') - 1);
            helper.loadDetails(component, event, helper);
        }
    },
    nextPageInvoices : function(component, event, helper) {
        
        if (component.get('v.currentPageInvoices') < component.get('v.noPagesInvoices')) {
            component.set('v.currentPageInvoices', component.get('v.currentPageInvoices') + 1);
            helper.loadDetails(component, event, helper);
        }
    },
    loadMorePageInvoices : function(component, event, helper) {
        
        if (component.get('v.currentPageInvoices') < component.get('v.noPagesInvoices')) {
            component.set('v.currentPageInvoices', component.get('v.currentPageInvoices') + 1);
            helper.loadDetails(component, event, helper);
        }
        var scrollOptions = {
            left: 0,
            top: 0,
            behavior: 'smooth'
        }
        window.scrollTo(scrollOptions);
    },
    prevPagePayments : function(component, event, helper) {
        
        if (component.get('v.currentPagePayments') > 1) {
            component.set('v.currentPagePayments', component.get('v.currentPagePayments') - 1);
            helper.loadDetails(component, event, helper);
        }
    },
    nextPagePayments : function(component, event, helper) {
        
        if (component.get('v.currentPagePayments') < component.get('v.noPagesPayments')) {
            component.set('v.currentPagePayments', component.get('v.currentPagePayments') + 1);
            helper.loadDetails(component, event, helper);
        }
    },
    loadMorePagePayments : function(component, event, helper) {
        
        if (component.get('v.currentPagePayments') < component.get('v.noPagesPayments')) {
            component.set('v.currentPagePayments', component.get('v.currentPagePayments') + 1);
            helper.loadDetails(component, event, helper);
        }
        var scrollOptions = {
            left: 0,
            top: 0,
            behavior: 'smooth'
        }
        window.scrollTo(scrollOptions);
    },
    //closeQuotePopup window
    closeQuotePopup: function(component, event, helper) {
        let items = [
            {label: 'The price was too high', value: 'The price was too high'},
            {label: 'The lead time was too long', value: 'The lead time was too long'},
            {label: 'My customer is no longer interested', value: 'My customer is no longer interested'},
            {label: 'The material was not what I was looking for', value: 'The material was not what I was looking for'},
             {label: 'Other', value: 'Other'}   
        ];
        component.set("v.options", items);
        var recid = event.target.id;
        console.log('recid',recid);
        component.set("v.quoteId",recid)
        component.set("v.openmodel",true);
    },
    
    handleChangeMultiPicklist : function(component, event, helper) {
         var SelectedValue = component.get("v.values");
        let flag =0;
        for (let element of SelectedValue) {
            if(element == 'Other'){
                flag=1;
            }
        }
        if(flag==1){
             console.log('option1::',"true");
                component.set("v.option1",true); //break;
        }else{
             console.log('option1::',"false");
                component.set("v.option1",false); //break;
        }
    },
    
    //get table record QuoteId using button
    rowAction: function(component, event, helper) {
        console.log('in row Action');
        var target = component.get("rowId");
    },
    closeModal:function(component,event,helper){    
        var cmpTarget = component.find('editDialog');
        var cmpBack = component.find('overlay');
        $A.util.removeClass(cmpBack,'slds-backdrop--open');
        $A.util.removeClass(cmpTarget, 'slds-fade-in-open');
        component.set('v.openmodel',false);
        component.set('v.values','');
        component.set('v.quoteOtherResoan','');
        component.set('v.option1',false);
    },
    
    searchChange : function(component, event, helper) {
        
        if (event.getParams().keyCode == 13) {
            var searchText = component.get('v.searchText');
            if (searchText != null && searchText != '') {
                var urlEvent = $A.get("e.force:navigateToURL");
                urlEvent.setParams({
                    "url": component.get('v.baseURL') + '/global-search/' + encodeURIComponent(searchText)
                });
                urlEvent.fire();
            }
        }
    },
    //get all fields for update
    getAllFields : function(component, event, helper) {
        var quoteId = component.get("v.quoteId");
        var selectValue = component.get("v.values");
        console.log('selectValue::',selectValue);
        var otherValue = component.get("v.quoteOtherResoan");
        var otherValue = otherValue.trim();
        console.log('Other value length :', otherValue.length);
        if(selectValue != '' && selectValue != null &&  selectValue != 'undefined')
        {
            if(selectValue.includes('Other')){
                if(otherValue != '' && otherValue != null &&  otherValue != 'undefined' && otherValue != ' ' && otherValue.length > 0){
                    if(otherValue.length <= 255){
                       helper.updateClosedQuote(component, event);
                    }
                    else{
                        helper.showToast(component, event, 'Warning!', 'warning', 'Other reason must be less than 255 characters');
                    }
                } else{
                    helper.showToast(component, event, 'Warning!', 'warning', 'Please enter other Reason');
                   // alert('Please enter other value');
                }
                
            } else {
                helper.updateClosedQuote(component, event);
            }
            
        } else {
            helper.showToast(component, event, 'Warning!', 'warning', 'Please select option');
            //alert('Please select option');
        }
    },
    
    
    
    //SchedulPichupDatePopup window
    SchedulPichupDatePopup: function(component, event, helper) {

        let orderid1 = event.target.id;
        let recordDetails = component.get("v.recordDetails");
        let record;
        for (let i = 0; i < recordDetails.completedOrders.length; i++) {
            if (recordDetails.completedOrders[i].Id == orderid1) {
                record = recordDetails.completedOrders[i];
            }
        }

        if (record) {
            //if (record.Account_Status__c == 'In Good Standing') {
                // Can schedule
               
                var pickupdate = event.target.getAttribute('title');
                var pickupTime = event.target.getAttribute('aria-label');
                var orderSchedule = record.Order_Schedule__c;
        
                component.set("v.setScheduleDate", pickupdate);
                component.set("v.setScheduleTime", pickupTime);
                
                if (pickupdate != null) {
                    var dates = new Date(pickupdate);
                    var year = dates.getFullYear();
                    var month = dates.getMonth();
                    var day = dates.getDate();
                    var date = new Date(Date.UTC(year, month, day, 0, 0, 0, 0));
                    
                    var formateDate = (month + 1) + '/' + (day + 1) + '/' + year;
                    component.set("v.setScheduleDate",formateDate);
                }
        
                let seconds;
                let minutes;
                let hours;
                
                if (pickupTime != null) {
                    seconds = Math.floor(pickupTime / 1000);
                    minutes = Math.floor(seconds / 60);
                    hours = Math.floor(minutes / 60);
                    seconds = seconds % 60;
                    minutes = seconds >= 30 ? minutes + 1 : minutes;
                    minutes = minutes % 60;
                    hours = hours % 24;
                }
        
                component.set("v.recOrderId",orderid1);
                component.set("v.openSchedulePickup",true);
        
                if ((pickupdate!=null || pickupdate!=undefined) && (pickupTime!=null || pickupTime!=undefined) && orderSchedule==true) {
                    component.set('v.enableTimeZone',true);
                    component.set("v.selectedHour",hours);
                    component.set("v.selectedMinute",minutes);
                }
            //} else {
                // Can't schedule
               // helper.displayInvoicesToPay(component, event, helper, orderid1);
               // helper.displayInvoicesToPayMessage(component, event, helper, orderid1);
            //}
        }
    },

    closeInvoicesToPayModal : function(component, event, helper) {
        component.set('v.invoicesToPayModal', false);
    },

    /*convertMsToHM: function (milliseconds) {
        console.log('in 1.0');
        let seconds = Math.floor(milliseconds / 1000);
        let minutes = Math.floor(seconds / 60);
        let hours = Math.floor(minutes / 60);
      
        seconds = seconds % 60;
        
        minutes = seconds >= 30 ? minutes + 1 : minutes;
      
        minutes = minutes % 60;

        hours = hours % 24;
      
        return `${padTo2Digits(hours)}:${padTo2Digits(minutes)}`;
      },*/

    closeScheduleModal:function(component,event,helper){ 
        //console.log('in close schedule model');   
        component.set('v.openSchedulePickup',false);
        component.set('v.enableTimeZone',false);
        component.set("v.timeHourList",[]);
        component.set("v.timeMinuteList",[]);
    },  

    /*enableTime: function(component, event, helper){ 
        console.log('in enableTime');  
        
        
        //var oDate = $('#datepickerId').val();
        //console.log('oDate',oDate);
        
        //console.log('oDatavalue',component.find("TimeId").value);

        //component.set('v.enableTimeZone',true);
       
        
    }, */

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
    },

    /*onClickHandleHourChange : function(component, event, helper) {

        var hour = component.get("v.selectedHour");
        const hourMap = component.get("v.timeSlotMap");
        var minuteList = [];
        for(var min in hourMap[hour]) {
            minuteList.push({ 'label':hourMap[hour][min], 'value':hourMap[hour][min].toString() });
        }
        component.set("v.timeMinuteList",minuteList);     
    },*/

    handleTimeChange : function(component, event, helper) {
        this.handleHourChange();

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
        var timeForm = Number(hour) +'.'+ (Number(minute) / 0.6);
        var timeForm2 = Number(timeForm)*3600000;
        formattedValue = hour + ':' + minute + ':00';
        component.set('v.value', timeForm2);
        component.set('v.formattedValue', formattedValue);
    },

    onchangemodelfunction: function(component, event, helper) {
        console.log('in on onchangemodelfunction');

        component.set("v.timeHourList",[]);
        component.set("v.timeMinuteList",[]);
        console.log('cleare hours and minutes');

        component.set("v.selectedHour","00");
        component.set("v.selectedMinute","00");

        //helper.showSpinner(component);

        var checkSelectedDate = component.get('v.datePickerSelectDate');
        if(checkSelectedDate != null && checkSelectedDate != ''){
            console.log('in enableTimeZone');
            component.set('v.enableTimeZone',true);
            helper.getBusinessHoursHlpr(component, event, helper);
        }
        else{
            //helper.hideSpinner(component);
            helper.showToast(component, event, 'Warning!', 'Warning', 'Please Select Date First.');            
        }        
        helper.hideSpinner(component);
    },

    updatePickupDateTime: function(component, event, helper) {  
    	helper.updatePickupDateTimeHlpr(component, event, helper);
    },

    makePayment : function(component, event, helper) {

        component.set("v.paymentTypeModal", true);
        component.set("v.paymentTypeInvoiceId", event.currentTarget.dataset.invoiceid);
    },

    makePayment2 : function(component, event, helper) {

        component.set("v.invoicesToPayModal", false);
        component.set("v.paymentTypeModal", true);
        component.set("v.paymentTypeInvoiceId", event.currentTarget.dataset.invoiceid);
    },

    closePaymentTypeModal : function(component, event, helper) {

        component.set("v.paymentTypeModal", false);
    },

    makePaymentCard : function(component, event, helper) {

        var recordId = component.get('v.paymentTypeInvoiceId');
        
        var newUrl = component.get('v.baseURL') + '/invoice-pay?paymentMethod=card&invoiceId=' + recordId;
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": newUrl
        });
        urlEvent.fire();
    },

    makePaymentACH : function(component, event, helper) {

        var recordId = component.get('v.paymentTypeInvoiceId');
        
        var newUrl = component.get('v.baseURL') + '/invoice-pay?paymentMethod=us_bank_account&invoiceId=' + recordId;
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": newUrl
        });
        urlEvent.fire();
    }
})