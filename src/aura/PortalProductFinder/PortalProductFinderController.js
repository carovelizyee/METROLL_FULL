({
    doInit : function(component, event, helper) {

        // Get base URL
        var urlString = document.location.href;
        var baseURL = urlString.substring(0, urlString.indexOf("/s"));
        component.set("v.baseURL", baseURL + '/s');
        var device = $A.get("$Browser.formFactor");
        // alert("You are using a " + device);
        if(device == 'PHONE'){
            component.set("v.isMobile", true);
        }

        component.set("v.pageSize", "18");

        helper.hasAccountSpecificProducts(component, event, helper);
        helper.getProducts(component, event, helper, true);
    },
	
    allFiltersChanged : function(component, event, helper) {
        helper.getProducts(component, event, helper, false);
    },
	
    filtersChanged : function(component, event, helper) {
        helper.getPicklistValues(component, event, helper);
    },

	cancelSearch : function(component, event, helper) {
		component.set('v.isSOSL', false);
        component.set('v.searchText', null);
        helper.getFilteredProducts(component, event, helper);

        helper.getPicklistValues(component, event, helper);
    },
    prevPage : function(component, event, helper) {

        if (component.get('v.currentPage') > 1) {
            component.set('v.currentPage', component.get('v.currentPage') - 1);
            var searchText = component.get('v.searchText');
            if (searchText != null && searchText != '') {
                
                helper.search(component, event, helper);
            } else {
                helper.getFilteredProducts(component, event, helper);
            }
        }
    },
    loadMore : function(component, event, helper) {

        if (component.get('v.currentPage') < component.get('v.noPages')) {
            component.set('v.currentPage', component.get('v.currentPage') + 1);
            var searchText = component.get('v.searchText');
            if (searchText != null && searchText != '') {
                
                helper.search(component, event, helper);
            } else {
                helper.getFilteredProducts(component, event, helper);
            }
        }
        var scrollOptions = {
            left: 0,
            top: 0,
            behavior: 'smooth'
        }
        window.scrollTo(scrollOptions);
    },

    nextPage : function(component, event, helper) {

        if (component.get('v.currentPage') < component.get('v.noPages')) {
            component.set('v.currentPage', component.get('v.currentPage') + 1);
            var searchText = component.get('v.searchText');
            if (searchText != null && searchText != '') {
                
                helper.search(component, event, helper);
            } else {
                helper.getFilteredProducts(component, event, helper);
            }
        }
    },
    handleSectionToggle: function (cmp, event) {
        var openSections = event.getParam('openSections');

        if (openSections.length === 0) {
            cmp.set('v.activeSectionsMessage', "All sections are closed");
        } else {
            cmp.set('v.activeSectionsMessage', "Open sections: " + openSections.join(', '));
        }
    },
    searchChange : function(component, event, helper) {

        if (event.getParams().keyCode == 13) {
            
            var searchText = component.get('v.searchText');
            if (searchText != null && searchText != '') {
                
                helper.search(component, event, helper);
            }
        }
    }
})