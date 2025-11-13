({
    getProducts : function(component, event, helper) {
        
        var action = component.get("c.getProducts");
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.products', retValue);
                
                /*   var firstname='Gabby';
                var lastname='Perez';
                var contactEmail='customerservice@emsupply.com';
                var formurl='http://go.pardot.com/l/976663/2022-07-23/rxx5?email='+contactEmail;
                component.set('v.formUrl',formurl);
                component.set("v.contactEmail",contactEmail);
                
                component.find("pardotform").submit();*/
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
    
    getContactRecord : function(component, event, helper) {
        
        var action = component.get("c.getContactForUser");
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                if(retValue!=null){
                    
                    var contactRecord=retValue;
                    console.log('contactRecord',contactRecord);
                    console.log('contactRecord',contactRecord.Email);
                   // console.log('contactRecord',contactRecord.Pardot_Form_Submitted_Month__c);
                    
                    component.set("v.contactId",contactRecord.Id); 
                    component.set("v.contactEmail",contactRecord.Email);
                    
                    var pardotFormSyncMonth;
                    
                    if(contactRecord.Pardot_Form_Submitted_Month__c!=null && contactRecord.Pardot_Form_Submitted_Month__c!="" && contactRecord.Pardot_Form_Submitted_Month__c!=undefined){
                       
                        pardotFormSyncMonth=contactRecord.Pardot_Form_Submitted_Month__c; 
                        
                        console.log('pardotFormSyncMonth',pardotFormSyncMonth);
                        
                        const currentDate = new Date();
                        console.log('currentDate',currentDate);
                        
                        var currentMonth = currentDate.getMonth()+1;
                        console.log('currentMonth',currentMonth);
                        
                        if(pardotFormSyncMonth!=currentMonth){
                            component.set("v.pardotFormSubmitMonth",currentMonth);
                            this.updateContactForPardotSync(component, event, helper);
                        }           
                        
                    }else{
                        //Sync and update
                        const currentDate = new Date();
                        console.log('currentDate',currentDate);
                        
                        var currentMonth = currentDate.getMonth()+1;
                        console.log('currentMonth',currentMonth);
                        
                        component.set("v.pardotFormSubmitMonth",currentMonth);
                        this.updateContactForPardotSync(component, event, helper);
                        
                    }    
                    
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
    
    updateContactForPardotSync : function(component, event, helper) {
        var conId=component.get("v.contactId");
        var pardotFormSyncMonth=component.get("v.pardotFormSubmitMonth");
        var contactEmail=component.get("v.contactEmail");
        
        var action = component.get("c.updateContactForPardotFormSync");	
        
        action.setParams({
            contactId : conId,
            monthValue : pardotFormSyncMonth
        });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                
                var formurl='http://go.pardot.com/l/976663/2022-07-23/rxx5?email='+contactEmail;
                component.set('v.formUrl',formurl);
                component.find("pardotform").submit(); 
            }
            else if (state === "INCOMPLETE") {
                //  $A.get('e.force:refreshView').fire();
                // this.showToast(component, event, 'Error!', 'error', 'State is INCOMPLETE Quote not Close.');    
            }
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            console.log("Error message: " + errors[0].message);
                            // $A.get('e.force:refreshView').fire();
                            // this.showToast(component, event, 'Error!', 'error', 'State is INCOMPLETE Quote not Close.');
                            
                        }
                    } else {
                        console.log("Unknown error");
                    }
                }
        });
        
        $A.enqueueAction(action);
        
    }
    
})