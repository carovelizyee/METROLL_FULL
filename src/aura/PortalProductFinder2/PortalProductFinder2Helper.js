({
    getProducts : function(component, event, helper, firstLoad) {

        var action = component.get("c.getProducts");

        action.setParams( { clearanceItems : component.get('v.clearanceProducts') } );

        action.setCallback(this, function(response) {
            component.set('v.working', false);
            var state = response.getState();
            if (state === "SUCCESS") {

                let serverObject = response.getReturnValue();

                serverObject = JSON.parse(JSON.stringify(serverObject));

                component.set('v.serverObject', serverObject);

                if (firstLoad) {
                    var preSel = decodeURI(component.get('v.preSel'));
                    if (preSel != null && preSel != '') {
                        for (var i = 0; i < serverObject.categories.length; i++) {
                            if (serverObject.categories[i].Title__c == preSel) {
                                serverObject.categories[i].Selected = true;
                                serverObject.categories[i].Selected2 = true;
                            }
                        }
                    }
                    helper.loadFiltersFromURL(component, event, helper);
                }

                helper.filterProducts(component, event, helper);
                
                helper.setFilterVisibility(component, event, helper);
                
                helper.sortProducts(component, event, helper);
                
                component.set('v.currentPage', 1);
                helper.loadCurrentPage(component, event, helper);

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

        action.setParams({ term : component.get("v.searchText") });

        action.setCallback(this, function(response) {
            component.set('v.working', false);
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set('v.serverObject', response.getReturnValue());

                helper.filterProducts(component, event, helper);
                
                helper.setFilterVisibility(component, event, helper);
                
                helper.sortProducts(component, event, helper);
                
                component.set('v.currentPage', 1);
                helper.loadCurrentPage(component, event, helper);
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

    filterProducts : function(component, event, helper) {

        var mobile = component.get("v.isMobile");
        let serverObject = component.get("v.serverObject");
        let clearanceProducts = component.get("v.clearanceProducts");
        let accountSpecific = component.get("v.accountSpecific");

        serverObject = JSON.parse(JSON.stringify(serverObject));

        serverObject.filteredproducts = JSON.parse(JSON.stringify(serverObject.products));
        serverObject.filteredproducts = serverObject.filteredproducts.filter((product) => {
            return product.price > 0;
        });
        
        if (accountSpecific) {
            serverObject.filteredproducts = serverObject.filteredproducts.filter((product) => {
                return product.isAccountSpecific;
            });
        }
        
        // Categories
        let categoryList = [];
        for (let i = 0; i < serverObject.categories.length; i++) {
            if ((mobile ? serverObject.categories[i].Selected2 : serverObject.categories[i].Selected) == true) {
                categoryList.push(serverObject.categories[i].Title__c);
                if (serverObject.categories[i].Title__c == 'B-Deck'){
                    categoryList.push('Nestable');
                    categoryList.push('Interlock');
                }
            }
        }
        if (categoryList.length > 0 || component.get('v.clearanceProducts')) {

            if (categoryList.length > 0) {
                serverObject.filteredproducts = serverObject.filteredproducts.filter((product) => {
                    return categoryList.includes(product.product.Products__c);
                });
            }

            // Other filters
            var profilesList = [];
            for (var i = 0; i < serverObject.profileSelList.length; i++) {
                if ((mobile ? serverObject.profileSelList[i].Selected2 : serverObject.profileSelList[i].Selected) == true) {
                    profilesList.push(serverObject.profileSelList[i].value);
                }
            }
            if (profilesList.length > 0) {
                serverObject.filteredproducts = serverObject.filteredproducts.filter((product) => {
                    return profilesList.includes(product.product.Profile__c);
                });
            }
            
            var gaugesList = [];
            for (var i = 0; i < serverObject.gaugeSelList.length; i++) {
                if ((mobile ? serverObject.gaugeSelList[i].Selected2 : serverObject.gaugeSelList[i].Selected) == true) {
                    gaugesList.push(serverObject.gaugeSelList[i].value);
                }
            }
            if (gaugesList.length > 0) {
                serverObject.filteredproducts = serverObject.filteredproducts.filter((product) => {
                    return gaugesList.includes(product.gauge);
                });
            }

            var subProfile1List = [];
            for (var i = 0; i < serverObject.subProfile1SelList.length; i++) {
                if ((mobile ? serverObject.subProfile1SelList[i].Selected2 : serverObject.subProfile1SelList[i].Selected) == true) {
                    subProfile1List.push(serverObject.subProfile1SelList[i].value);
                }
            }
            if (subProfile1List.length > 0) {
                serverObject.filteredproducts = serverObject.filteredproducts.filter((product) => {
                    return subProfile1List.includes(product.product.Sub_Profile_1__c);
                });
            }

            var subProfile2List = [];
            for (var i = 0; i < serverObject.subProfile2SelList.length; i++) {
                if ((mobile ? serverObject.subProfile2SelList[i].Selected2 : serverObject.subProfile2SelList[i].Selected) == true) {
                    subProfile2List.push(serverObject.subProfile2SelList[i].value);
                }
            }
            if (subProfile2List.length > 0) {
                serverObject.filteredproducts = serverObject.filteredproducts.filter((product) => {
                    return subProfile2List.includes(product.product.Sub_Profile_2__c);
                });
            }

            var subProfile3List = [];
            for (var i = 0; i < serverObject.subProfile3SelList.length; i++) {
                if ((mobile ? serverObject.subProfile3SelList[i].Selected2 : serverObject.subProfile3SelList[i].Selected) == true) {
                    subProfile3List.push(serverObject.subProfile3SelList[i].value);
                }
            }
            if (subProfile3List.length > 0) {
                serverObject.filteredproducts = serverObject.filteredproducts.filter((product) => {
                    return subProfile3List.includes(product.product.Sub_Profile_3__c);
                });
            }

            var colorsList = [];
            for (var i = 0; i < serverObject.colorSelList.length; i++) {
                if ((mobile ? serverObject.colorSelList[i].Selected2 : serverObject.colorSelList[i].Selected) == true) {
                    colorsList.push(serverObject.colorSelList[i].value);
                }
            }
            if (colorsList.length > 0) {
                serverObject.filteredproducts = serverObject.filteredproducts.filter((product) => {
                    return colorsList.includes(product.color);
                });
            }

        }
        
        component.set('v.noPages', Math.ceil(serverObject.filteredproducts.length / component.get('v.pageSize')));

        component.set('v.serverObject', serverObject);
    },
    
    setFilterVisibility : function(component, event, helper) {

        var mobile = component.get("v.isMobile");
        let clearanceProducts = component.get("v.clearanceProducts");
        let serverObject = component.get("v.serverObject");

        serverObject = JSON.parse(JSON.stringify(serverObject));

        var categoryList = [];
        for (var i = 0; i < serverObject.filteredproducts.length; i++) {
            if (serverObject.filteredproducts[i].product.Products__c) {
                categoryList.push(serverObject.filteredproducts[i].product.Products__c);
            }
        }
        
        let hasCategories = component.get('v.clearanceProducts') ? true : false;
        for (let i = 0; i < serverObject.categories.length; i++) {
            if (component.get('v.clearanceProducts')) {
                if ((mobile ? serverObject.categories[i].Selected2 : serverObject.categories[i].Selected) == true) {
                    serverObject.categories[i].Visible = true;
                } else {
                    serverObject.categories[i].Visible = categoryList.includes(serverObject.categories[i].Title__c);
                }
            } else {
                serverObject.categories[i].Visible = true;
            }
            if ((mobile ? serverObject.categories[i].Selected2 : serverObject.categories[i].Selected) == true) {
                hasCategories = true;
            }
        }

        var profilesList = [];
        var gaugesList = [];
        var subProfile1List = [];
        var subProfile2List = [];
        var subProfile3List = [];
        var colorsList = [];
        for (var i = 0; i < serverObject.filteredproducts.length; i++) {
            if (serverObject.filteredproducts[i].product.Profile__c) {
                profilesList.push(serverObject.filteredproducts[i].product.Profile__c);
            }
            if (serverObject.filteredproducts[i].gauge) {
                gaugesList.push(serverObject.filteredproducts[i].gauge);
            }
            if (serverObject.filteredproducts[i].product.Sub_Profile_1__c) {
                subProfile1List.push(serverObject.filteredproducts[i].product.Sub_Profile_1__c);
            }
            if (serverObject.filteredproducts[i].product.Sub_Profile_2__c) {
                subProfile2List.push(serverObject.filteredproducts[i].product.Sub_Profile_2__c);
            }
            if (serverObject.filteredproducts[i].product.Sub_Profile_3__c) {
                subProfile3List.push(serverObject.filteredproducts[i].product.Sub_Profile_3__c);
            }
            if (serverObject.filteredproducts[i].color) {
                colorsList.push(serverObject.filteredproducts[i].color);
            }
        }

        serverObject.refineSelection = false;

        serverObject.refineProfiles = false;
        for (let i = 0; i < serverObject.profileSelList.length; i++) {
            serverObject.profileSelList[i].Visible = false;
            if (hasCategories) {
                if ((mobile? serverObject.profileSelList[i].Selected2 : serverObject.profileSelList[i].Selected) == true) {
                    serverObject.profileSelList[i].Visible = true;
                } else {
                    serverObject.profileSelList[i].Visible = profilesList.includes(serverObject.profileSelList[i].value);
                }
            }
            if (serverObject.profileSelList[i].Visible) {
                serverObject.refineSelection = true;
                serverObject.refineProfiles = true;
            }
        }
        serverObject.refineGauges = false;
        for (let i = 0; i < serverObject.gaugeSelList.length; i++) {
            serverObject.gaugeSelList[i].Visible = false;
            if (hasCategories) {
                if ((mobile? serverObject.gaugeSelList[i].Selected2 : serverObject.gaugeSelList[i].Selected) == true) {
                    serverObject.gaugeSelList[i].Visible = true;
                } else {
                    serverObject.gaugeSelList[i].Visible = gaugesList.includes(serverObject.gaugeSelList[i].value);
                }
            }
            if (serverObject.gaugeSelList[i].Visible) {
                serverObject.refineSelection = true;
                serverObject.refineGauges = true;
            }
        }
        serverObject.refineSubProfiles1 = false;
        for (let i = 0; i < serverObject.subProfile1SelList.length; i++) {
            serverObject.subProfile1SelList[i].Visible = false;
            if (hasCategories) {
                if ((mobile? serverObject.subProfile1SelList[i].Selected2 : serverObject.subProfile1SelList[i].Selected) == true) {
                    serverObject.subProfile1SelList[i].Visible = true;
                } else {
                    serverObject.subProfile1SelList[i].Visible = subProfile1List.includes(serverObject.subProfile1SelList[i].value);
                }
            }
            if (serverObject.subProfile1SelList[i].Visible) {
                serverObject.refineSelection = true;
                serverObject.refineSubProfiles1 = true;
            }
        }
        serverObject.refineSubProfiles2 = false;
        for (let i = 0; i < serverObject.subProfile2SelList.length; i++) {
            serverObject.subProfile2SelList[i].Visible = false;
            if (hasCategories) {
                if ((mobile? serverObject.subProfile2SelList[i].Selected2 : serverObject.subProfile2SelList[i].Selected) == true) {
                    serverObject.subProfile2SelList[i].Visible = true;
                } else {
                    serverObject.subProfile2SelList[i].Visible = subProfile2List.includes(serverObject.subProfile2SelList[i].value);
                }
            }
            if (serverObject.subProfile2SelList[i].Visible) {
                serverObject.refineSelection = true;
                serverObject.refineSubProfiles2 = true;
            }
        }
        serverObject.refineSubProfiles3 = false;
        for (let i = 0; i < serverObject.subProfile3SelList.length; i++) {
            serverObject.subProfile3SelList[i].Visible = false;
            if (hasCategories) {
                if ((mobile? serverObject.subProfile3SelList[i].Selected2 : serverObject.subProfile3SelList[i].Selected) == true) {
                    serverObject.subProfile3SelList[i].Visible = true;
                } else {
                    serverObject.subProfile3SelList[i].Visible = subProfile3List.includes(serverObject.subProfile3SelList[i].value);
                }
            }
            if (serverObject.subProfile3SelList[i].Visible) {
                serverObject.refineSelection = true;
                serverObject.refineSubProfiles3 = true;
            }
        }
        serverObject.refineColors = false;
        for (let i = 0; i < serverObject.colorSelList.length; i++) {
            serverObject.colorSelList[i].Visible = false;
            if (hasCategories) {
                if ((mobile? serverObject.colorSelList[i].Selected2 : serverObject.colorSelList[i].Selected) == true) {
                    serverObject.colorSelList[i].Visible = true;
                } else {
                    serverObject.colorSelList[i].Visible = colorsList.includes(serverObject.colorSelList[i].value);
                }
            }
            if (serverObject.colorSelList[i].Visible) {
                serverObject.refineSelection = true;
                serverObject.refineColors = true;
            }
        }

        component.set('v.serverObject', serverObject);
    },

    sortProducts : function(component, event, helper) {

        let serverObject = component.get("v.serverObject");

        serverObject = JSON.parse(JSON.stringify(serverObject));

        if (component.get('v.orderType') === 'Price') {
            serverObject.filteredproducts.sort((a,b) => (a.price > b.price) ? 1 : ((b.price > a.price) ? -1 : 0));
        }

        if (component.get('v.orderType') === 'Alphabetical') {
            serverObject.filteredproducts.sort(function(a, b) {
                if (!a.color) return 1;
                if (!b.color) return -1;
                if (a.color.toLowerCase() > b.color.toLowerCase()) return 1;
                if (b.color.toLowerCase() > a.color.toLowerCase()) return -1;
                return 0;
            });
        }

        component.set('v.serverObject', serverObject);
    },

    loadCurrentPage : function(component, event, helper) {

        let productsPage = [];

        let currentPage = component.get('v.currentPage') - 1;
        let pageSize = component.get('v.pageSize');
        let serverObject = component.get("v.serverObject");

        for (let i = currentPage * pageSize; i < (currentPage + 1) * pageSize && i < serverObject.filteredproducts.length; i++) {
            productsPage.push(serverObject.filteredproducts[i]);
        }

        var action = component.get("c.getProductsPage");

        action.setParams( { productsToExtract : productsPage } );

        action.setCallback(this, function(response) {
            component.set('v.working', false);
            var state = response.getState();
            if (state === "SUCCESS") {
                
                let filteredproducts = response.getReturnValue();
                for (let i = 0; i < filteredproducts.length; i++) {
                    window.setTimeout(
                        $A.getCallback(function() {
                            helper.loadProductImage(component, event, helper, filteredproducts[i].cpId ? filteredproducts[i].cpId : (filteredproducts[i].cc2pId ? filteredproducts[i].cc2pId : filteredproducts[i].product.Id));
                        }), i + 1
                    );
                }
                component.set('v.filteredproducts', filteredproducts);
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

    loadProductImage : function(component, event, helper, productId) {

        var action = component.get("c.loadImage");

        action.setParams( { productId : productId } );

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                let photo = response.getReturnValue();
                if (photo != 'Error' && photo != 'Not Found') {
                    let filteredproducts = component.get('v.filteredproducts');
                    for (let i = 0; i < filteredproducts.length; i++) {
                        let xId = filteredproducts[i].cpId ? filteredproducts[i].cpId : (filteredproducts[i].cc2pId ? filteredproducts[i].cc2pId : filteredproducts[i].product.Id);
                        if (xId === productId) {
                            filteredproducts[i].photos = [ photo ];
                        }
                    }
                    component.set('v.filteredproducts', filteredproducts);
                }
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
            else if (state === "ERROR") {
            }
        });
        
        $A.enqueueAction(action);
    },

    saveFiltersInURL : function(component, event, helper) {

        var mobile = component.get("v.isMobile");

        var serverObject = component.get("v.serverObject");
        
        var productGroups = [];
        for (var i = 0; i < serverObject.categories.length; i++) {
            if ((mobile ? serverObject.categories[i].Selected2 : serverObject.categories[i].Selected) == true) {
                productGroups.push(serverObject.categories[i].Title__c);
                if (serverObject.categories[i].Title__c == 'B-Deck'){
                    productGroups.push('Nestable');
                    productGroups.push('Interlock');
                }
            }
        }
        var profiles = [];
        for (var i = 0; i < serverObject.profileSelList.length; i++) {
            if ((mobile ? serverObject.profileSelList[i].Selected2 : serverObject.profileSelList[i].Selected) == true) {
                profiles.push(serverObject.profileSelList[i].value);
            }
        }
        var gauges = [];
        for (var i = 0; i < serverObject.gaugeSelList.length; i++) {
            if ((mobile ? serverObject.gaugeSelList[i].Selected2 : serverObject.gaugeSelList[i].Selected) == true) {
                gauges.push(serverObject.gaugeSelList[i].value);
            }
        }
        var subProfile1 = [];
        for (var i = 0; i < serverObject.subProfile1SelList.length; i++) {
            if ((mobile ? serverObject.subProfile1SelList[i].Selected2 : serverObject.subProfile1SelList[i].Selected) == true) {
                subProfile1.push(serverObject.subProfile1SelList[i].value);
            }
        }
        var subProfile2 = [];
        for (var i = 0; i < serverObject.subProfile2SelList.length; i++) {
            if ((mobile ? serverObject.subProfile2SelList[i].Selected2 : serverObject.subProfile2SelList[i].Selected) == true) {
                subProfile2.push(serverObject.subProfile2SelList[i].value);
            }
        }
        var subProfile3 = [];
        for (var i = 0; i < serverObject.subProfile3SelList.length; i++) {
            if ((mobile ? serverObject.subProfile3SelList[i].Selected2 : serverObject.subProfile3SelList[i].Selected) == true) {
                subProfile3.push(serverObject.subProfile3SelList[i].value);
            }
        }
        var colors = [];
        for (var i = 0; i < serverObject.colorSelList.length; i++) {
            if ((mobile ? serverObject.colorSelList[i].Selected2 : serverObject.colorSelList[i].Selected) == true) {
                colors.push(serverObject.colorSelList[i].value);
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

        var serverObject = component.get("v.serverObject");

        serverObject = JSON.parse(JSON.stringify(serverObject));

        let location = window.location.href;
        if (location.indexOf('#') > -1) {
            let serialized = location.substring(location.indexOf('#') + 1);

            let objToSerialize = JSON.parse(atob(serialized));

            var productGroups = objToSerialize.pg;
            for (var i = 0; i < serverObject.categories.length; i++) {
                if (productGroups.includes(serverObject.categories[i].Title__c)) {
                    serverObject.categories[i].Selected = true;
                    serverObject.categories[i].Selected2 = true;
                }
                if (serverObject.categories[i].Title__c == 'B-Deck') {
                    if (productGroups.includes('Nestable') || productGroups.includes('Interlock')) {
                        serverObject.categories[i].Selected = true;
                        serverObject.categories[i].Selected2 = true;
                    }
                }
            }
            var profiles = objToSerialize.p;
            for (var i = 0; i < serverObject.profileSelList.length; i++) {
                if (profiles.includes(serverObject.profileSelList[i].value)) {
                    serverObject.profileSelList[i].Selected = true;
                    serverObject.profileSelList[i].Selected2 = true;
                }
            }
            var gauges = objToSerialize.g;
            for (var i = 0; i < serverObject.gaugeSelList.length; i++) {
                if (gauges.includes(serverObject.gaugeSelList[i].value)) {
                    serverObject.gaugeSelList[i].Selected = true;
                    serverObject.gaugeSelList[i].Selected2 = true;
                }
            }
            var subProfile1 = objToSerialize.s1;
            for (var i = 0; i < serverObject.subProfile1SelList.length; i++) {
                if (subProfile1.includes(serverObject.subProfile1SelList[i].value)) {
                    serverObject.subProfile1SelList[i].Selected = true;
                    serverObject.subProfile1SelList[i].Selected2 = true;
                }
            }
            var subProfile2 = objToSerialize.s2;
            for (var i = 0; i < serverObject.subProfile2SelList.length; i++) {
                if (subProfile2.includes(serverObject.subProfile2SelList[i].value)) {
                    serverObject.subProfile2SelList[i].Selected = true;
                    serverObject.subProfile2SelList[i].Selected2 = true;
                }
            }
            var subProfile3 = objToSerialize.s3;
            for (var i = 0; i < serverObject.subProfile3SelList.length; i++) {
                if (subProfile3.includes(serverObject.subProfile3SelList[i].value)) {
                    serverObject.subProfile3SelList[i].Selected = true;
                    serverObject.subProfile3SelList[i].Selected2 = true;
                }
            }
            var colors = objToSerialize.c;
            for (var i = 0; i < serverObject.colorSelList.length; i++) {
                if (colors.includes(serverObject.colorSelList[i].value)) {
                    serverObject.colorSelList[i].Selected = true;
                    serverObject.colorSelList[i].Selected2 = true;
                }
            }
        }

        component.set("v.serverObject", serverObject);
        
    }
})