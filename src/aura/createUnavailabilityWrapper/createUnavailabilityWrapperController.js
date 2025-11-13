({
    onPageReferenceChange: function(cmp, evt, helper) {
        var myPageRef = cmp.get("v.pageReference");
        var id = myPageRef.state.c__id;
        var rt = myPageRef.state.c__rt;
        cmp.set("v.recordId", id);
        cmp.set("v.recordType", rt);
    },

})