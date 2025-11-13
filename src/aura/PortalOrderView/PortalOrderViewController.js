({
    doInit : function(component, event, helper) {

        // Get base URL
        var urlString = document.location.href;
        var baseURL = urlString.substring(0, urlString.indexOf("/s"));
        component.set("v.baseURL", baseURL + '/s');

        if (component.get('v.forOrderOrQuote') == 'Order') {
            helper.getOrderDetails(component, event, helper);
        } else {
            helper.getQuoteDetails(component, event, helper);
        }
    },

    acceptChanged : function(component, event, helper) {

        component.set('v.accept', !component.get('v.accept'));
    },

    convertToOrderClicked : function(component, event, helper) {
		console.log("Hello");
       	var record = component.get('v.record');
        //console.log("Record from convertToOrderClicked: "+JSON.stringify(record));
       	var dateExp = record.expireDate;
		var timezone = $A.get("$Locale.timezone");
        var dateNow;
		// Returns the date string in the format "2015-11-25"
		$A.localizationService.getToday(timezone, function(today){
    		dateNow = today ;
		});         
        console.log("DATE NOW: "+dateNow);
        console.log("EXP DATE: "+dateExp);
        
        if (component.get('v.accept') != true) {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Error!",
                "message": "You need to accept before continuing",
                "type": "error"
            });
            toastEvent.fire();
            return;
        }else if (typeof dateExp == 'undefined' || dateExp < dateNow){
            
                console.log("Exp date is less");
    			component.set('v.showModal', true);
              
        }else{
            // Check PO Reference/Number
            var isPOModalOpen = component.get('v.isPOModalOpen');
            if (isPOModalOpen) {
                var refNo = component.get('v.refNo');
                if (!refNo) {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": "Please enter the PO Reference/Number",
                        "type": "error"
                    });
                    toastEvent.fire();
                    return;
                } else {
                    record.refNo = refNo;
                    component.set('v.record', record);
                }
            } else {
                if (!record.refNo) {
                    component.set('v.isPOModalOpen', true);
                    component.set('v.refNo', '');
                    return;
                }
            }
            
            console.log("doCheckAttachment");
            var action = component.get("c.doCheckAttachment");
            action.setParams({ quoteRecordId : component.get('v.recordId') });
            
            action.setCallback(this, function(response) {
                console.log("in set callback.");
                component.set('v.working', false);
                var state = response.getState();
                if (state === "SUCCESS") {
                    var retValue = response.getReturnValue();
                    console.log("Response Value: "+JSON.stringify(response.getReturnValue()));
                    if (retValue.isAttachmentRequired){ 
                        console.log("Check roofPatch required");
                        //helper.convertToOrder(component, event, helper);
                        let record = component.get("v.record");
                        if (record.paymentTerms.toLowerCase().indexOf('prepay') > -1 || record.paymentTerms.toLowerCase().indexOf('pre-pay') > -1 || record.paymentTerms === 'C.O.D.') {
                            component.set("v.paymentTypeModal", true);
                        } else {
                            helper.checkQuoteLIRoofPitch(component, event, helper);
                        }
                    } else{
                        
                        component.set("v.lineItems", retValue.quoteLineEstimateList);
                        
                        component.set("v.isModalOpen", true);
                        /*  var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Error!",
                            "message": "Products requires attachments",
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
         }
    },

    closePOModal : function(component, event, helper) {

        component.set("v.isPOModalOpen", false);
    },

    makePayment2 : function(component, event, helper) {

        component.set("v.paymentTypeModal", true);
        component.set("v.invoicesToPayModal", false);
        component.set("v.invoicesToPayId", event.currentTarget.dataset.invoiceid);
    },

    closePaymentTypeModal : function(component, event, helper) {

        component.set("v.paymentTypeModal", false);
    },

    makePaymentCard : function(component, event, helper) {

        component.set('v.paymentType', 'card');
        if (component.get('v.forOrderOrQuote') == 'Order') {
            var urlEvent = $A.get("e.force:navigateToURL");
            urlEvent.setParams({
                "url": component.get('v.baseURL') + '/invoice-pay?paymentMethod=card&invoiceId=' + component.get("v.invoicesToPayId")
            });
            urlEvent.fire();
        } else {
            helper.checkQuoteLIRoofPitch(component, event, helper);
        }
    },

    makePaymentACH : function(component, event, helper) {

        component.set('v.paymentType', 'us_bank_account');
        if (component.get('v.forOrderOrQuote') == 'Order') {
            var urlEvent = $A.get("e.force:navigateToURL");
            urlEvent.setParams({
                "url": component.get('v.baseURL') + '/invoice-pay?paymentMethod=us_bank_account&invoiceId=' + component.get("v.invoicesToPayId")
            });
            urlEvent.fire();
        } else {
            helper.checkQuoteLIRoofPitch(component, event, helper);
        }
    },

    makePaymentArrival : function(component, event, helper) {

        component.set('v.paymentType', 'arrival');
        helper.checkQuoteLIRoofPitch(component, event, helper);
    },
    
   /* checkQuoteLIAttachment:function(component, event, helper){
        console.log("doCheckAttachment");
        var action = component.get("c.doCheckAttachment");
        action.setParams({ quoteRecordId : component.get('v.recordId') });
        
        action.setCallback(this, function(response) {
            console.log("in set callback.");
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                console.log("Response Value: "+JSON.stringify(response.getReturnValue()));
                if (retValue.isAttachmentRequired){
                    
                    
                    console.log("Check roofPatch required");
                    //helper.convertToOrder(component, event, helper);
                    helper.checkQuoteLIRoofPitch(component, event, helper);
                                
                } else{
                    component.set("v.lineItems", retValue.quoteLineEstimateList);               
                    
                    component.set("v.isModalOpen", true);
                    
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
        $A.enqueueAction(action);
    },
    
     checkQuoteLIRoofPitch:function(component, event, helper){
        console.log("doCheckQuoteLIRoofPitch.");
        var action = component.get("c.doCheckQuoteLIRoofPitch");
        action.setParams({ quoteRecordId : component.get('v.recordId') });
        
        action.setCallback(this, function(response) {
            console.log("in set callback.");
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                console.log("Response Value: "+JSON.stringify(response.getReturnValue()));
                if (retValue.isRoofPitchRequired){                   
                    console.log("Covert Into to Order"); 
                    helper.convertToOrder(component, event, helper);                               
                } else{
                    component.set("v.roofPitchReqLineItems", retValue.quoteLineEstimateList);               
                    
                    component.set("v.isRoofPitchModalOpen", true);
                    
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
        $A.enqueueAction(action);
    },*/
    
    
    viewInvoice : function(component, event, helper) {
        
        var record = component.get('v.record');
        
        if (record.invoices.length > 0) {
            if (record.invoices.length == 1) {
                // If it's one invoice, redirect
                var newUrl = component.get('v.baseURL') + '/invoice-view?invoiceId=' + record.invoices[0].Id;
                var urlEvent = $A.get("e.force:navigateToURL");
                urlEvent.setParams({
                    "url": newUrl
                });
                urlEvent.fire();
            } else {
                // If it's more than one invoice, show the list
                component.set('v.showInvoices', true);
            }
        }
    },

    viewPOD : function(component, event, helper) {

        var record = component.get('v.record');

        if (record.PODs.length > 0) {
            if (record.PODs.length == 1) {
                // If it's one POD, redirect
                var newUrl = component.get('v.baseURL') + '/pod-print?podId=' + record.PODs[0].Id;
                var urlEvent = $A.get("e.force:navigateToURL");
                urlEvent.setParams({
                    "url": newUrl
                });
                urlEvent.fire();
            } else {
                // If it's more than one POD, show the list
                component.set('v.showPODs', true);
            }
        }
    },

    // call schedule component
    viewScheduleModel : function(component, event, helper) {
        /*var evt = $A.get("e.force:navigateToComponent");
        console.log('Event '+evt);
       
        var orderId = component.get("v.recordId");
        console.log('orderId '+orderId);

        evt.setParams({
            componentDef  : "c:ShceduleOrderPickup",
            componentAttributes : {
                orderIdSchedule : orderId
            }
        });      
        evt.fire();*/
        /* var navService = component.find("navService");
        var pageReference = {
            "type": "custom__component",
            "attributes": {
                "componentName": "c__ShceduleOrderPickup"  // c__YourComponentName
            }
        }
        
        navService.navigate(pageReference);*/ 
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({ "url": "/lightning/cmp/c__ShceduleOrderPickup" });
        urlEvent.fire();

        console.log('end');
    },

   //Functions for Model/Popup 
   showModel: function(component, event, helper) {
      component.set("v.showModal", true);
   },
  
   hideModel: function(component, event, helper) {
      component.set("v.showModal", false);
   },
  
   updatePricing: function(component, event, helper) {
       var record = component.get('v.record');
       console.log("Record: "+record.recordId);
       console.log("Record: "+record.lines[0].SortOrder);
       console.log("Record: "+record.lines[0].LineDescription);
    
       	helper.quoteLineEstimateUpdatePrice(component, event, helper);
      
       component.set("v.showModal", false);

   },
    
    openModel: function(component, event, helper) {
        // Set isModalOpen attribute to true
        component.set("v.isModalOpen", true);
    },
    
    closeModel: function(component, event, helper) {
        // Set isModalOpen attribute to false  
        component.set("v.isModalOpen", false);
    },
    
    closeRoofPitchModel: function(component, event, helper) {
        // Set isModalOpen attribute to false  
        component.set("v.isRoofPitchModalOpen", false);
    },
    
    submitDetails: function(component, event, helper) {
        // Set isModalOpen attribute to false
        //Add your code to call apex method or do some processing
        component.set("v.isModalOpen", false);
    },
    
   
    handleUploadFinished : function(component, event, helper) {
        var indexForUploadString = event.getSource().get('v.name');
        const indexArray = indexForUploadString.split("-");
        var recordId = indexArray[0];
        var indexForUpload = parseInt(indexArray[1]);
       // indexForUpload = parseInt(indexForUpload.substring(11));
        console.log('recordId',recordId);
        console.log('indexForUpload',indexForUpload);
        
        var lineItems = component.get('v.lineItems');

        if (lineItems[indexForUpload].Files == null) {
            lineItems[indexForUpload].Files = [];
        }
        event.getParam('files').forEach(file => lineItems[indexForUpload].Files.push(file));
        lineItems[indexForUpload].recordId=recordId;
        console.log("lineItems",lineItems[indexForUpload]);
        console.log(lineItems[indexForUpload].Files);
        
         component.set('v.lineItems', lineItems);
         //component.find("fileName").set("v.value",lineItems[indexForUpload].Files.name);  
         
         var lineItemFileList=component.get("v.lineItemFileList");
          var isFound=false;
           if(lineItemFileList.length>0){
               for(var i=0; i<lineItemFileList.length; i++){
                   console.log(lineItemFileList[i].key);
                   if(lineItemFileList[i].key===recordId){
                       
                       console.log("yes");
                       lineItemFileList[i].value =lineItems[indexForUpload].Files; 
                       isFound=true; 
                       console.log("yes");
                       break;
                   }
               }
               
           }else{
               console.log("no");
               isFound=false;
           }
           
           if(isFound===false){
              lineItemFileList.push({'value':lineItems[indexForUpload].Files, 'key':lineItems[indexForUpload].recordId});
           }
        
         console.log('lineItemFileList',lineItemFileList);
         console.log('lineItemFileList',JSON.parse(JSON.stringify(lineItemFileList))); 
    },
   
   saveFiles: function(component, event, helper) {
      helper.saveFileIntoContentDocument(component, event);       
   },
    
   handleRoofPitchOnChange:function(component, event, helper) {
       var indexForUploadString = event.getSource().get('v.name');
       const indexArray = indexForUploadString.split("-");
       var recordId = indexArray[0];
       var indexForUpload = parseInt(indexArray[1]);
       
       var roofPitchText=event.getSource().get('v.value');
       console.log('recordId',recordId);
       console.log('indexForUpload',indexForUpload);
       console.log('roofPitchText',roofPitchText);
       
       var roofPitchReqLIList = component.get('v.roofPitchReqLIList');
       var isFound=false;
           if(roofPitchReqLIList.length>0){
               for(var i=0; i<roofPitchReqLIList.length; i++){
                   console.log(roofPitchReqLIList[i].key);
                   if(roofPitchReqLIList[i].key===recordId){
                       
                       console.log("yes");
                       roofPitchReqLIList[i].value =roofPitchText; 
                       isFound=true; 
                       console.log("yes");
                       break;
                   }
               }
               
           }else{
               console.log("no");
               isFound=false;
           }
           
           if(isFound===false){
              roofPitchReqLIList.push({'value':roofPitchText, 'key':recordId});
           }
        
         console.log('roofPitchReqLIList',roofPitchReqLIList);
         console.log('roofPitchReqLIList',JSON.parse(JSON.stringify(roofPitchReqLIList))); 
   },
 
   saveRoofPitchInDb:function(component, event, helper) {
       helper.saveRoofPitchForQuoteLineItem(component, event, helper);
   },

    //SchedulPichupDatePopup window
    scriptsLoaded : function(component, event, helper) {
        console.log('in script');
        
        helper.getOrderReadyDate(component, event, helper);
        helper.loadHolidays(component, event, helper); 
    },

    
    SchedulPichupDatePopup: function(component, event, helper) {
        
        var record = component.get('v.record');

        //if (record.accountStatus == 'In Good Standing') {
            component.set("v.recOrderId", component.get("v.recordId"));
            component.set("v.openSchedulePickup",true);
    
            var pickupdate = component.get("{!v.record.shipPickupDate}");
            var pickupTime = component.get("{!v.record.pickupTime}");
            var orderSchedule = component.get("{!v.record.orderSchedule}");
            component.set("v.setScheduleDate",pickupdate);
            component.set("v.setScheduleTime",pickupTime);
    
            if (pickupdate != null) {
                var dates = new Date(pickupdate);
                var year = dates.getFullYear();
                var month = dates.getMonth();
                var day = dates.getDate();
                var date = new Date(Date.UTC(year, month, day, 0, 0, 0, 0));
                
                var pstScheduledate = new Date(date.toUTCString());
                var year = pstScheduledate.getFullYear();
                var month = pstScheduledate.getMonth();
                var day = pstScheduledate.getDate();
                var formateDate = (month+1) + '/' + day + '/' + year;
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
    
            if((pickupdate!=null || pickupdate!=undefined) && (pickupTime!=null || pickupTime!=undefined) && orderSchedule==true) {
                component.set('v.enableTimeZone',true);
                component.set("v.selectedHour",hours);
                component.set("v.selectedMinute",minutes);
            }
        //} else {
            // Can't schedule
          //  helper.displayInvoicesToPay(component, event, helper, record.recordId);
          //  helper.displayInvoicesToPayMessage(component, event, helper, record.recordId);
        //}
    },

    closeInvoicesToPayModal : function(component, event, helper) {
        component.set('v.invoicesToPayModal', false);
    },

    closeScheduleModal:function(component,event,helper){ 
        //console.log('in close schedule model');   
        component.set('v.openSchedulePickup',false);
        component.set('v.enableTimeZone',false);
        component.set("v.timeHourList",[]);
        component.set("v.timeMinuteList",[]);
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
    },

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

    //closeQuotePopup window
    closeQuotePopup: function(component, event, helper) {
        /*let items = [
            {label: 'The price was too high', value: 'The price was too high'},
            {label: 'The lead time was too long', value: 'The lead time was too long'},
            {label: 'My customer is no longer interested', value: 'My customer is no longer interested'},
            {label: 'The material was not what I was looking for', value: 'The material was not what I was looking for'},
            {label: 'Other', value: 'Other'}   
        ];*/
        console.log('in close quote:',component.get('v.recordId'));
        //component.set("v.recQuoteId",component.get('v.recordId'));
        //console.log('recQuoteId:',recQuoteId);
        const options=[{'Id':1,'Name':'The price was too high'},
                       {'Id':2,'Name':'The lead time was too long'},
                       {'Id':3,'Name':'My customer is no longer interested'},
                       {'Id':4,'Name':'The material was not what I was looking for'},
                       {'Id':5,'Name':'Other'}];
        console.log('options:',options);

        component.set("v.options", options);
        console.log('options prints');
        var recid = component.get('v.recordId');
        console.log('recid',recid);
        component.set("v.quoteId",recid);
        console.log('quoteId:', component.get('v.quoteId'));
        component.set("v.openmodel",true);
        
        const selectedOptions = component.find("multipleOptions").get("v.options");
        
        console.log('in parent press');
        var objChild = component.find('multipleOptions');
       	component.set("v.option1",objChild.get('v.selectedOther'));
        const selectedOther = component.get("v.option1");
        console.log('selectedOther::',selectedOther);
        if(selectedOther == true){
            component.set("v.option1",true);
        }
        
    },
    
    /*parentPress : function(component, event, helper) {
        console.log('in parent press');
        var objChild = component.find('multipleOptions');
       	component.set("v.option1",objChild.get('v.selectedOther'));
        const selectedOther = component.get("v.option1");
        console.log('G: selectedOther::',selectedOther);
        if(selectedOther == true){
            component.set("v.option1",true);
        }
    },*/

    handleComponentEvent : function(component, event) {
        console.log('in component event');
        var isOtherSelected = event.getParam("isOtherSelected");
        var isSelectedValues = event.getParam("isSelectedValues");
        console.log('isOtherSelected',isOtherSelected);
        console.log('isSelectedValues',isSelectedValues);
        component.set("v.isOtherSelectedFromEvent", isOtherSelected);
        component.set("v.isSelectedValuesFromEvent", isSelectedValues);
        if(component.get("v.isOtherSelectedFromEvent") == true){
            component.set("v.option1",true);
        }
        else{
            component.set("v.option1",false);
        }
        
    },

    handleChangeMultiPicklist : function(component, event, helper) {
        /* var SelectedValue = component.get("v.values");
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
        }*/
        const selectedOptions = component.find("multipleOptions").get("v.options");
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
    //get all fields for update
    getAllFields : function(component, event, helper) {
        var quoteId = component.get("v.quoteId");
        var selectValue = component.get("v.isSelectedValuesFromEvent");
        console.log('selectValue::',typeof selectValue);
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
    }
})