({
    doInit : function(component, event, helper) {

        // Get base URL
        var urlString = document.location.href;
        var baseURL = urlString.substring(0, urlString.indexOf("/s"));
        component.set("v.baseURL", baseURL + '/s');
        var device = $A.get("$Browser.formFactor");
        if (device == 'PHONE') {
            component.set("v.isMobile", true);
        }

        component.set("v.pageSize", "18");

        helper.getProducts(component, event, helper, true);
    },

    mobileFiltersChanged : function(component, event, helper) {

        let clearanceProducts = component.get("v.clearanceProducts");
        let mobileClearanceProducts = component.get("v.mobileClearanceProducts");

        if (mobileClearanceProducts != clearanceProducts) {

            component.set("v.clearanceProducts", mobileClearanceProducts);

            if (mobileClearanceProducts) {
                let serverObject = component.get("v.serverObject");
                serverObject = JSON.parse(JSON.stringify(serverObject));

                for (let i = 0; i < serverObject.categories.length; i++) {
                    serverObject.categories[i].Selected2 = false;
                }

                component.set('v.serverObject', serverObject);
                
                helper.getProducts(component, event, helper, false);
            } else {
                helper.saveFiltersInURL(component, event, helper);

                helper.getProducts(component, event, helper, true);
            }

        } else {

            component.set('v.working', true);
                
            helper.filterProducts(component, event, helper);
            
            helper.setFilterVisibility(component, event, helper);
            
            helper.sortProducts(component, event, helper);
            
            component.set('v.currentPage', 1);
            helper.loadCurrentPage(component, event, helper);

            helper.saveFiltersInURL(component, event, helper);
        }
    },

    clearanceChanged : function(component, event, helper) {
        
        helper.getProducts(component, event, helper, false);
    },

    filtersChanged : function(component, event, helper) {
        
        component.set('v.working', true);
                
        helper.filterProducts(component, event, helper);
        
        helper.setFilterVisibility(component, event, helper);
        
        helper.sortProducts(component, event, helper);
        
        component.set('v.currentPage', 1);
        helper.loadCurrentPage(component, event, helper);

        helper.saveFiltersInURL(component, event, helper);
    },

    prevPage : function(component, event, helper) {

        if (component.get('v.currentPage') > 1) {
            component.set('v.currentPage', component.get('v.currentPage') - 1);
            helper.loadCurrentPage(component, event, helper);
        }
    },

    nextPage : function(component, event, helper) {

        if (component.get('v.currentPage') < component.get('v.noPages')) {
            component.set('v.currentPage', component.get('v.currentPage') + 1);
            helper.loadCurrentPage(component, event, helper);
        }
    },

    loadMore : function(component, event, helper) {

        if (component.get('v.currentPage') < component.get('v.noPages')) {
            component.set('v.currentPage', component.get('v.currentPage') + 1);
            helper.loadCurrentPage(component, event, helper);
        }
        var scrollOptions = {
            left: 0,
            top: 0,
            behavior: 'smooth'
        }
        window.scrollTo(scrollOptions);
    },
    
    searchChange : function(component, event, helper) {

        if (event.getParams().keyCode == 13) {
            
            var searchText = component.get('v.searchText');
            if (searchText != null && searchText != '') {
                
                helper.search(component, event, helper);
            }
        }
    },

    cancelSearch : function(component, event, helper) {
        component.set('v.isSOSL', false);
        component.set('v.searchText', null);
        
        helper.getProducts(component, event, helper, false);
    },
})