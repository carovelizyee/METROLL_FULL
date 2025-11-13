public class StripeAPI {
    
    private static List<Stripe_Call_Log__c> logs = new List<Stripe_Call_Log__c>();
    
    private static Stripe_API__mdt settingsPrivate;
    public static Stripe_API__mdt Settings {
        get {
            if (settingsPrivate == null)
                settingsPrivate = [SELECT Base_URL__c, Save_Logs__c, API_Key__c, Public_Key__c FROM Stripe_API__mdt LIMIT 1];
            return settingsPrivate;
        }
    }
    
    public static CreateCustomerResponse CreateCustomer(string name, string email) {
        
        String requestUrl = '/v1/customers';

        String body = '';
        if (name != null && name != '') {
            body += 'name=' + name;
        }
        if (email != null && email != '') {
            if (body != '') {
                body += '&';
            }
            body += 'email=' + email;
        }
        
        String responseStr = MakeAPICall(requestUrl, 'POST', body);
        
        if (responseStr.startsWith('Error:')) {
            return new CreateCustomerResponse(false, responseStr);
        } else {
            CreateCustomerResponse toReturn = (CreateCustomerResponse)JSON.deserialize(responseStr, CreateCustomerResponse.class);
            toReturn.success = true;
            return toReturn;
        }
    }
    
    public static CreatePaymentIntentResponse CreatePaymentIntent(integer amount, string paymentType, string customerId, string cardId, boolean saveCard) {
        
        String requestUrl = '/v1/payment_intents';

        String body = 'amount=' + amount + '&currency=usd';
        if (cardId != null && cardId != '') {
            body += '&payment_method=' + cardId;
        } else {
            body += '&payment_method_types[]=' + paymentType;
            body += '&payment_method_options[card][request_three_d_secure]=any';
        }
        if (customerId != null && customerId != '') {
            body += '&customer=' + customerId;
            if (saveCard) {
                body += '&setup_future_usage=on_session';
            }
        }
        
        String responseStr = MakeAPICall(requestUrl, 'POST', body);
        
        if (responseStr.startsWith('Error:')) {
            return new CreatePaymentIntentResponse(false, responseStr);
        } else {
            CreatePaymentIntentResponse toReturn = (CreatePaymentIntentResponse)JSON.deserialize(responseStr, CreatePaymentIntentResponse.class);
            toReturn.success = true;
            return toReturn;
        }
    }

    public static GetPaymentMethodsResponse GetPaymentMethods(string customerId) {

        String requestUrl = '/v1/customers/' + customerId + '/payment_methods?type=card';

        String responseStr = MakeAPICall(requestUrl, 'GET', null);
        
        if (responseStr.startsWith('Error:')) {
            return new GetPaymentMethodsResponse(false, responseStr);
        } else {
            GetPaymentMethodsResponse toReturn = (GetPaymentMethodsResponse)JSON.deserialize(responseStr, GetPaymentMethodsResponse.class);
            toReturn.success = true;
            return toReturn;
        }
    }

    public static DetachPaymentMethodResponse DetachPaymentMethod(string paymentMethodId) {

        String requestUrl = '/v1/payment_methods/' + paymentMethodId + '/detach';

        String responseStr = MakeAPICall(requestUrl, 'POST', null);
        
        if (responseStr.startsWith('Error:')) {
            return new DetachPaymentMethodResponse(false, responseStr);
        } else {
            DetachPaymentMethodResponse toReturn = (DetachPaymentMethodResponse)JSON.deserialize(responseStr, DetachPaymentMethodResponse.class);
            toReturn.success = true;
            return toReturn;
        }
    }

    public static InitiateRefundResponse InitiateRefund(string paymentIntentId, integer amount) {

        String requestUrl = '/v1/refunds';

        String body = 'amount=' + amount + '&payment_intent=' + paymentIntentId;
        
        String responseStr = MakeAPICall(requestUrl, 'POST', body);
        
        if (responseStr.startsWith('Error:')) {
            return new InitiateRefundResponse(false, responseStr);
        } else {
            InitiateRefundResponse toReturn = (InitiateRefundResponse)JSON.deserialize(responseStr, InitiateRefundResponse.class);
            toReturn.success = true;
            return toReturn;
        }
    }
    
    private static string MakeAPICall(string url, string method, string body) {
        return MakeAPICall(url, method, body, 'application/x-www-form-urlencoded');
    }
    
    private static string MakeAPICall(string url, string method, string body, string contentType) {
        
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        req.setHeader('Accept', 'application/json');
        req.setHeader('Content-Type', contentType);
        req.setHeader('Authorization', 'Bearer ' + Settings.API_Key__c);
        req.setEndpoint(Settings.Base_URL__c + url);
        req.setMethod(method);
        if (body != null)
            req.setBody(body);
        HttpResponse res = h.send(req);
        
        if (Settings.Save_Logs__c || Test.isRunningTest()) {
            Stripe_Call_Log__c log = new Stripe_Call_Log__c();
            log.Direction__c = 'Outbound';
            log.URL__c = Settings.Base_URL__c + url;
            log.Method__c = method;
            log.Success__c = res.getStatusCode() >= 200 && res.getStatusCode() < 300;
            log.Response_Code__c = res.getStatusCode();
            if (body != null) {
                log.Request_Body__c = body;
                if (log.Request_Body__c.length() > 131070) {
                    log.Request_Body__c = log.Request_Body__c.substring(0, 131065) + '...';
                }
            }
            log.Response_Body__c = res.getBody();
            if (log.Response_Body__c.length() > 131070) {
                log.Response_Body__c = log.Response_Body__c.substring(0, 131065) + '...';
            }
            logs.add(log);
        }
        
        if (res.getStatusCode() >= 200 && res.getStatusCode() < 300)
            return res.getBody();
        else
            return 'Error: ' + res.getStatusCode() + ' - ' + res.getBody();
    }
    
    public static void CreateIncomingLog(RestRequest req, RestResponse res) {
        
        if (Settings.Save_Logs__c || Test.isRunningTest()) {
            Stripe_Call_Log__c log = new Stripe_Call_Log__c();
            log.Direction__c = 'Inbound';
            log.URL__c = req.requestURI;
            log.Method__c = req.httpMethod;
            log.Success__c = res.statusCode >= 200 && res.statusCode < 300;
            log.Response_Code__c = res.statusCode;
            if (req.requestBody != null) {
                log.Request_Body__c = req.requestBody.toString();
                if (log.Request_Body__c.length() > 131070) {
                    log.Request_Body__c = log.Request_Body__c.substring(0, 131065) + '...';
                }
            }
            if (res.responseBody != null) {
                log.Response_Body__c = res.responseBody.toString();
                if (log.Response_Body__c.length() > 131070) {
                    log.Response_Body__c = log.Response_Body__c.substring(0, 131065) + '...';
                }
            }
            logs.add(log);
        }
    }
    
    public static void SaveLogs() {
        if (Settings.Save_Logs__c) {
            insert logs;
        }
        logs = new List<Stripe_Call_Log__c>();
    }
    

    // Wrapper classes

    public class StripeError {
        public StripeErrorError error { get; set; }
    }
    public class StripeErrorError {
        public string message { get; set; }
    }

    public class CreateCustomerResponse {
        public boolean success { get; set; }
        public string error { get; set; }

        public string id { get; set; }
        
        public CreateCustomerResponse(boolean success, string message) {
            
            this.success = success;
            if (!success) {
                this.error = message;
            }
        }
    }

    public class CreatePaymentIntentResponse {
        public boolean success { get; set; }
        public string error { get; set; }

        public string id { get; set; }
        public string client_secret { get; set; }
        public string status { get; set; }
        
        public CreatePaymentIntentResponse(boolean success, string message) {
            
            this.success = success;
            if (!success) {
                this.error = message;
            }
        }
    }

    public class GetPaymentMethodsResponse {
        public boolean success { get; set; }
        public string error { get; set; }

        public List<PaymentMethodWrapper> data { get; set; }
        
        public GetPaymentMethodsResponse(boolean success, string message) {
            
            this.success = success;
            if (!success) {
                this.error = message;
            }
        }
    }

    public class PaymentMethodWrapper {
        public string id { get; set; }
        public PaymntMethodCard card { get; set; }
        public long created { get; set; }
        public PaymentMethodBilling billing_details { get; set; }
    }

    public class PaymntMethodCard {
        public string last4 { get; set; }
    }

    public class PaymentMethodBilling {
        public PaymentMethodAddress address { get; set; }
    }

    public class PaymentMethodAddress {
        public string postal_code { get; set; }
    }

    public class InitiateRefundResponse {
        public boolean success { get; set; }
        public string error { get; set; }

        public string id { get; set; }
        public string status { get; set; }
        
        public InitiateRefundResponse(boolean success, string message) {
            
            this.success = success;
            if (!success) {
                this.error = message;
            }
        }
    }

    public class DetachPaymentMethodResponse {
        public boolean success { get; set; }
        public string error { get; set; }

        public string id { get; set; }
        
        public DetachPaymentMethodResponse(boolean success, string message) {
            
            this.success = success;
            if (!success) {
                this.error = message;
            }
        }
    }
}