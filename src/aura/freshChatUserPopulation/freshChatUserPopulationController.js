({
    doInit : function(component, event, helper) {
        window.fwcrm.on("user:created", function () {
            window.fcWidget.setExternalId(component.get("v.currentUser.Id"));
            window.fcWidget.user.setFirstName(component.get("v.currentUser.FirstName"));
            window.fcWidget.user.setLastName(component.get("v.currentUser.LastName"));
            window.fcWidget.user.setEmail($A.get("$SObjectType.CurrentUser.Email"));
        });
    },
})