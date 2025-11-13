({
    getProducts : function(component, event, helper, firstLoad) {

        // Are we on mobile ?
        var mobileCmp = document.getElementsByClassName("products-check");
        var mobile = false;
        if (mobileCmp.length > 0) {
            if (window.getComputedStyle(mobileCmp[0]).display == 'none') {
                mobile = true;
            }
        }
        
        let products = [];
        if (!firstLoad) {
            var cmpProducts = component.get('v.products');
            for (var i = 0; i < cmpProducts.length; i++) {
                if ((mobile ? cmpProducts[i].Selected2 : cmpProducts[i].Selected) == true) {
                    products.push(cmpProducts[i].value);
                }
            }
        }

        var action = component.get("c.getProducts");
        var preSelClearanceCheck = decodeURI(component.get('v.preSel'));
        if(preSelClearanceCheck == "clearance")
            component.set('v.clearanceProducts', true);

        action.setParams({ clearanceItems : component.get('v.clearanceProducts') });

        action.setCallback(this, function(response) {
            component.set('v.working', false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                
                // Pre-selected
                if (firstLoad) {
                    var preSel = decodeURI(component.get('v.preSel'));
                    if (preSel != null && preSel != '') {
                        for (var i = 0; i < retValue.length; i++) {
                            if (retValue[i].Title__c == preSel) {
                                retValue[i].Selected = true;
                                retValue[i].Selected2 = true;
                            }
                        }
                    }
                } else {
                    for (var i = 0; i < retValue.length; i++) {
                        if (products.includes(retValue[i].Title__c)) {
                            retValue[i].Selected = true;
                            retValue[i].Selected2 = true;
                        }
                    }
                }

                component.set('v.products', retValue);

                if (component.get('v.loadFiltersFromURL') == true) {
                    helper.loadFiltersFromURL(component, event, helper);
                }
                
                helper.getPicklistValues(component, event, helper);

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

    hasAccountSpecificProducts : function(component, event, helper) {

        var action = component.get("c.hasAccountSpecificProducts");

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.hasAccountSpecific', retValue);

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

    getPicklistValues : function(component, event, helper) {

        // Are we on mobile ?
        var mobileCmp = document.getElementsByClassName("products-check");
        var mobile = false;
        if (mobileCmp.length > 0) {
            if (window.getComputedStyle(mobileCmp[0]).display == 'none') {
                mobile = true;
            }
        }

        // Create lists with current selections
        var productGroups = [];
        var cmpProducts = component.get('v.products');
        for (var i = 0; i < cmpProducts.length; i++) {
            if ((mobile ? cmpProducts[i].Selected2 : cmpProducts[i].Selected) == true) {
                productGroups.push(cmpProducts[i].Title__c);
                if (cmpProducts[i].Title__c == 'B-Deck'){
                    productGroups.push('Nestable');
                    productGroups.push('Interlock');
                }
            }
        }
        var profiles = [];
        var cmpProfiles = component.get('v.profileSelList');
        for (var i = 0; i < cmpProfiles.length; i++) {
            if ((mobile ? cmpProfiles[i].Selected2 : cmpProfiles[i].Selected) == true) {
                profiles.push(cmpProfiles[i].value);
            }
        }
        var gauges = [];
        var cmpGauges = component.get('v.gaugeSelList');
        for (var i = 0; i < cmpGauges.length; i++) {
            if ((mobile ? cmpGauges[i].Selected2 : cmpGauges[i].Selected) == true) {
                gauges.push(cmpGauges[i].value);
            }
        }
        var subProfile1 = [];
        var cmpSubProfile1 = component.get('v.subProfile1SelList');
        for (var i = 0; i < cmpSubProfile1.length; i++) {
            if ((mobile ? cmpSubProfile1[i].Selected2 : cmpSubProfile1[i].Selected) == true) {
                subProfile1.push(cmpSubProfile1[i].value);
            }
        }
        var subProfile2 = [];
        var cmpSubProfile2 = component.get('v.subProfile2SelList');
        for (var i = 0; i < cmpSubProfile2.length; i++) {
            if ((mobile ? cmpSubProfile2[i].Selected2 : cmpSubProfile2[i].Selected) == true) {
                subProfile2.push(cmpSubProfile2[i].value);
            }
        }
        var subProfile3 = [];
        var cmpSubProfile3 = component.get('v.subProfile3SelList');
        for (var i = 0; i < cmpSubProfile3.length; i++) {
            if ((mobile ? cmpSubProfile3[i].Selected2 : cmpSubProfile3[i].Selected) == true) {
                subProfile3.push(cmpSubProfile3[i].value);
            }
        }
        var colors = [];
        var cmpColors = component.get('v.colorSelList');
        for (var i = 0; i < cmpColors.length; i++) {
            if ((mobile ? cmpColors[i].Selected2 : cmpColors[i].Selected) == true) {
                colors.push(cmpColors[i].value);
            }
        }

        // Action
        var action = component.get("c.getPicklistValuesWithFilters");
        action.setParams({ clearanceItems : component.get('v.clearanceProducts'), products : productGroups, profileSelFilter : profiles, gaugeSelFilter : gauges, colorSelFilter : colors,
                           subProfile1SelFilter : subProfile1, subProfile2SelFilter : subProfile2, subProfile3SelFilter : subProfile3 });

        action.setCallback(this, function(response) {
            component.set('v.working', false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();

                // Set previously selected back
                for (var i = 0; i < retValue.profileSelList.length; i++) {
                    if (profiles.includes(retValue.profileSelList[i].value)) {
                        retValue.profileSelList[i].Selected = true;
                        retValue.profileSelList[i].Selected2 = true;
                    }
                }
                for (var i = 0; i < retValue.gaugeSelList.length; i++) {
                    if (gauges.includes(retValue.gaugeSelList[i].value)) {
                        retValue.gaugeSelList[i].Selected = true;
                        retValue.gaugeSelList[i].Selected2 = true;
                    }
                }
                for (var i = 0; i < retValue.subProfile1SelList.length; i++) {
                    if (subProfile1.includes(retValue.subProfile1SelList[i].value)) {
                        retValue.subProfile1SelList[i].Selected = true;
                        retValue.subProfile1SelList[i].Selected2 = true;
                    }
                }
                for (var i = 0; i < retValue.subProfile2SelList.length; i++) {
                    if (subProfile2.includes(retValue.subProfile2SelList[i].value)) {
                        retValue.subProfile2SelList[i].Selected = true;
                        retValue.subProfile2SelList[i].Selected2 = true;
                    }
                }
                for (var i = 0; i < retValue.subProfile3SelList.length; i++) {
                    if (subProfile3.includes(retValue.subProfile3SelList[i].value)) {
                        retValue.subProfile3SelList[i].Selected = true;
                        retValue.subProfile3SelList[i].Selected2 = true;
                    }
                }
                for (var i = 0; i < retValue.colorSelList.length; i++) {
                    if (colors.includes(retValue.colorSelList[i].value)) {
                        retValue.colorSelList[i].Selected = true;
                        retValue.colorSelList[i].Selected2 = true;
                    }
                }

                // Save values
                component.set('v.profileSelList', retValue.profileSelList);
                component.set('v.gaugeSelList', retValue.gaugeSelList);
                component.set('v.subProfile1SelList', retValue.subProfile1SelList);
                component.set('v.subProfile2SelList', retValue.subProfile2SelList);
                component.set('v.subProfile3SelList', retValue.subProfile3SelList);
                component.set('v.colorSelList', retValue.colorSelList);

                if (component.get('v.loadFiltersFromURL') == true) {
                    helper.loadFiltersFromURL(component, event, helper);
                    component.set('v.loadFiltersFromURL', false);
                }

                helper.getFilteredProducts(component, event, helper);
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

    getFilteredProducts : function(component, event, helper) {

        var mobileCmp = document.getElementsByClassName("products-check");
        var mobile = false;
        if (mobileCmp.length > 0) {
            if (window.getComputedStyle(mobileCmp[0]).display == 'none') {
                mobile = true;
            }
        }

        var action = component.get("c.getFilteredProducts");
        
        var productGroups = [];
        var cmpProducts = component.get('v.products');
        for (var i = 0; i < cmpProducts.length; i++) {
            if ((mobile ? cmpProducts[i].Selected2 : cmpProducts[i].Selected) == true) {
                productGroups.push(cmpProducts[i].Title__c);
                if (cmpProducts[i].Title__c == 'B-Deck'){
                    productGroups.push('Nestable');
                    productGroups.push('Interlock');
                }
            }
        }
        if(mobile){
            var selectedValue = component.find('ProductsMobileInput').get('v.value');
            if( selectedValue == 'Clearance Products'){
                component.set('v.clearanceProducts', true);
            }
        }
        var profiles = [];
        var cmpProfiles = component.get('v.profileSelList');
        for (var i = 0; i < cmpProfiles.length; i++) {
            if ((mobile ? cmpProfiles[i].Selected2 : cmpProfiles[i].Selected) == true) {
                profiles.push(cmpProfiles[i].value);
            }
        }
        var gauges = [];
        var cmpGauges = component.get('v.gaugeSelList');
        for (var i = 0; i < cmpGauges.length; i++) {
            if ((mobile ? cmpGauges[i].Selected2 : cmpGauges[i].Selected) == true) {
                gauges.push(cmpGauges[i].value);
            }
        }
        var subProfile1 = [];
        var cmpSubProfile1 = component.get('v.subProfile1SelList');
        for (var i = 0; i < cmpSubProfile1.length; i++) {
            if ((mobile ? cmpSubProfile1[i].Selected2 : cmpSubProfile1[i].Selected) == true) {
                subProfile1.push(cmpSubProfile1[i].value);
            }
        }
        var subProfile2 = [];
        var cmpSubProfile2 = component.get('v.subProfile2SelList');
        for (var i = 0; i < cmpSubProfile2.length; i++) {
            if ((mobile ? cmpSubProfile2[i].Selected2 : cmpSubProfile2[i].Selected) == true) {
                subProfile2.push(cmpSubProfile2[i].value);
            }
        }
        var subProfile3 = [];
        var cmpSubProfile3 = component.get('v.subProfile3SelList');
        for (var i = 0; i < cmpSubProfile3.length; i++) {
            if ((mobile ? cmpSubProfile3[i].Selected2 : cmpSubProfile3[i].Selected) == true) {
                subProfile3.push(cmpSubProfile3[i].value);
            }
        }
        var colors = [];
        var cmpColors = component.get('v.colorSelList');
        for (var i = 0; i < cmpColors.length; i++) {
            if ((mobile ? cmpColors[i].Selected2 : cmpColors[i].Selected) == true) {
                colors.push(cmpColors[i].value);
            }
        }
        
        action.setParams({ onlySpecificForAccount : component.get('v.accountSpecific'), clearanceItems : component.get('v.clearanceProducts'), productGroups : productGroups, profiles : profiles, 
                            gauges : gauges, subProfile1 : subProfile1, subProfile2 : subProfile2, subProfile3 : subProfile3, colors : colors, 
                            page : component.get('v.currentPage'), pageSize : component.get('v.pageSize'), orderType : component.get('v.orderType') });
        
        action.setCallback(this, function(response) {
            component.set('v.working', false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.filteredproducts', retValue.products);
                console.log('retValue.products::',retValue.products)
                component.set('v.noPages', retValue.noPages);
                component.set('v.currentPage', retValue.currentPage);

                helper.saveFiltersInURL(component, event, helper);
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

    search : function(component, event, helper) {

        var action = component.get("c.searchProducts");
        action.setParams({ term : component.get("v.searchText"), page : component.get('v.currentPage'), pageSize : component.get('v.pageSize'), orderType : component.get('v.orderType') });
         

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var retValue = response.getReturnValue();
                component.set('v.searchReturns', retValue);
                component.set('v.filteredproducts', retValue.products);
                component.set('v.noPages', retValue.noPages);
                component.set('v.currentPage', retValue.currentPage);
                component.set('v.isSOSL', true);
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

    saveFiltersInURL : function(component, event, helper) {

        var mobileCmp = document.getElementsByClassName("products-check");
        var mobile = false;
        if (mobileCmp.length > 0) {
            if (window.getComputedStyle(mobileCmp[0]).display == 'none') {
                mobile = true;
            }
        }
        
        var productGroups = [];
        var cmpProducts = component.get('v.products');
        for (var i = 0; i < cmpProducts.length; i++) {
            if ((mobile ? cmpProducts[i].Selected2 : cmpProducts[i].Selected) == true) {
                productGroups.push(cmpProducts[i].Title__c);
                if (cmpProducts[i].Title__c == 'B-Deck'){
                    productGroups.push('Nestable');
                    productGroups.push('Interlock');
                }
            }
        }
        var profiles = [];
        var cmpProfiles = component.get('v.profileSelList');
        for (var i = 0; i < cmpProfiles.length; i++) {
            if ((mobile ? cmpProfiles[i].Selected2 : cmpProfiles[i].Selected) == true) {
                profiles.push(cmpProfiles[i].value);
            }
        }
        var gauges = [];
        var cmpGauges = component.get('v.gaugeSelList');
        for (var i = 0; i < cmpGauges.length; i++) {
            if ((mobile ? cmpGauges[i].Selected2 : cmpGauges[i].Selected) == true) {
                gauges.push(cmpGauges[i].value);
            }
        }
        var subProfile1 = [];
        var cmpSubProfile1 = component.get('v.subProfile1SelList');
        for (var i = 0; i < cmpSubProfile1.length; i++) {
            if ((mobile ? cmpSubProfile1[i].Selected2 : cmpSubProfile1[i].Selected) == true) {
                subProfile1.push(cmpSubProfile1[i].value);
            }
        }
        var subProfile2 = [];
        var cmpSubProfile2 = component.get('v.subProfile2SelList');
        for (var i = 0; i < cmpSubProfile2.length; i++) {
            if ((mobile ? cmpSubProfile2[i].Selected2 : cmpSubProfile2[i].Selected) == true) {
                subProfile2.push(cmpSubProfile2[i].value);
            }
        }
        var subProfile3 = [];
        var cmpSubProfile3 = component.get('v.subProfile3SelList');
        for (var i = 0; i < cmpSubProfile3.length; i++) {
            if ((mobile ? cmpSubProfile3[i].Selected2 : cmpSubProfile3[i].Selected) == true) {
                subProfile3.push(cmpSubProfile3[i].value);
            }
        }
        var colors = [];
        var cmpColors = component.get('v.colorSelList');
        for (var i = 0; i < cmpColors.length; i++) {
            if ((mobile ? cmpColors[i].Selected2 : cmpColors[i].Selected) == true) {
                colors.push(cmpColors[i].value);
            }
        }

        let objToSerialize = { 'pg' : productGroups, 'p' : profiles, 'g' : gauges, 'c' : colors,
                                's1' : subProfile1, 's2' : subProfile2, 's3' : subProfile1};
        let serialized = btoa(JSON.stringify(objToSerialize));
        let location = window.location.href;
        if (location.indexOf('#') > -1) {
            location = location.substring(0, location.indexOf('#'));
        }
        location += '#' + serialized;
        window.location.href = location;
    },

    loadFiltersFromURL : function(component, event, helper) {

        let location = window.location.href;
        if (location.indexOf('#') > -1) {
            let serialized = location.substring(location.indexOf('#') + 1);

            let objToSerialize = JSON.parse(atob(serialized));

            var productGroups = objToSerialize.pg;
            var cmpProducts = component.get('v.products');
            for (var i = 0; i < cmpProducts.length; i++) {
                if (productGroups.includes(cmpProducts[i].Title__c)) {
                    cmpProducts[i].Selected = true;
                    cmpProducts[i].Selected2 = true;
                }
                if (cmpProducts[i].Title__c == 'B-Deck') {
                    if (productGroups.includes('Nestable') || productGroups.includes('Interlock')) {
                        cmpProducts[i].Selected = true;
                        cmpProducts[i].Selected2 = true;
                    }
                }
            }
            var profiles = objToSerialize.p;
            var cmpProfiles = component.get('v.profileSelList');
            for (var i = 0; i < cmpProfiles.length; i++) {
                if (profiles.includes(cmpProfiles[i].value)) {
                    cmpProfiles[i].Selected = true;
                    cmpProfiles[i].Selected2 = true;
                }
            }
            var gauges = objToSerialize.g;
            var cmpGauges = component.get('v.gaugeSelList');
            for (var i = 0; i < cmpGauges.length; i++) {
                if (gauges.includes(cmpGauges[i].value)) {
                    cmpGauges[i].Selected = true;
                    cmpGauges[i].Selected2 = true;
                }
            }
            var subProfile1 = objToSerialize.s1;
            var cmpSubProfile1 = component.get('v.subProfile1SelList');
            for (var i = 0; i < cmpSubProfile1.length; i++) {
                if (subProfile1.includes(cmpSubProfile1[i].value)) {
                    cmpSubProfile1[i].Selected = true;
                    cmpSubProfile1[i].Selected2 = true;
                }
            }
            var subProfile2 = objToSerialize.s2;
            var cmpSubProfile2 = component.get('v.subProfile2SelList');
            for (var i = 0; i < cmpSubProfile2.length; i++) {
                if (subProfile2.includes(cmpSubProfile2[i].value)) {
                    cmpSubProfile2[i].Selected = true;
                    cmpSubProfile2[i].Selected2 = true;
                }
            }
            var subProfile3 = objToSerialize.s3;
            var cmpSubProfile3 = component.get('v.subProfile3SelList');
            for (var i = 0; i < cmpSubProfile3.length; i++) {
                if (subProfile3.includes(cmpSubProfile3[i].value)) {
                    cmpSubProfile3[i].Selected = true;
                    cmpSubProfile3[i].Selected2 = true;
                }
            }
            var colors = objToSerialize.c;
            var cmpColors = component.get('v.colorSelList');
            for (var i = 0; i < cmpColors.length; i++) {
                if (colors.includes(cmpColors[i].value)) {
                    cmpColors[i].Selected = true;
                    cmpColors[i].Selected2 = true;
                }
            }
        }
        
    }
})