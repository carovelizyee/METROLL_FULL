@RestResource(urlMapping='/StripeWebhook')
global without sharing class StripeWebhook {
    
    @HttpPost
    global static void HandlePOST() {

        RestRequest req = RestContext.request;
        RestResponse res = Restcontext.response;

        Map<String, Object> reqJSONObj;
        try {
            reqJSONObj = (Map<String, Object>)JSON.deserializeUntyped(req.requestBody.toString());
        } catch(Exception ex) {
            res.statusCode = 400;
            res.responseBody = Blob.valueOf('{ "success" : false, "error" : "Invalid JSON" }');
            StripeAPI.CreateIncomingLog(req, res);
            StripeAPI.SaveLogs();
            return;
        }
        
        if (reqJSONObj.containsKey('type')) {
            String eventType = (String)reqJSONObj.get('type');
            if (eventType.startsWith('payment_intent')) {
                Map<String, Object> objectJSON = (Map<String, Object>)reqJSONObj.get('data');
                if (objectJSON != null) {
                    objectJSON = (Map<String, Object>)objectJSON.get('object');
                    if (objectJSON != null) {
                        try {
                            StripeHelper.HandlePaymentChange(objectJSON);
                        } catch(Exception ex) {
                            res.statusCode = 500;
                            res.responseBody = Blob.valueOf('{ "success" : false, "error" : "' + ex.getMessage() + '" }');
                            StripeAPI.CreateIncomingLog(req, res);
                            StripeAPI.SaveLogs();
                            return;
                        }
                    }
                }
            }
        }

        res.statusCode = 200;
        res.responseBody = Blob.valueOf('{ "success" : true }');
        StripeAPI.CreateIncomingLog(req, res);
        StripeAPI.SaveLogs();
   }
}