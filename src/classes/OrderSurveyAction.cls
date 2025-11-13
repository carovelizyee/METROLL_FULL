public without sharing class OrderSurveyAction {
    @InvocableMethod(label='Send Survey Invitation' description='Sends a survey invitation to the Order Contact depending on if the order was will call or not.')
    public static void sendSurvey(List<Id> orderIds) {
        List<EmailTemplate> emailTemplates = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'How_Did_We_Do_Template'];
        
        OrgWideEmailAddress owea = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE Address='sales@fontana.metroll.com']; 
        
        Map<Id, Id> orderIdToSurveyIdMap = new Map<Id, Id>();
        
        Survey pickupSurvey = [SELECT Name FROM Survey WHERE Name = 'Order Satisfaction Pickup'];
        Survey deliverySurvey = [SELECT Name FROM Survey WHERE Name = 'Order Satisfaction Delivery'];

        List<Order> orders = [SELECT Status, Order_Contact__c, Order_Contact__r.Email, valCustomerPickupWillCall__c FROM Order WHERE Id IN :orderIds];
        for (Order order : orders) {
            ConnectApi.SurveyInvitationEmailInput surveyInvitation = new ConnectApi.SurveyInvitationEmailInput();
            surveyInvitation.allowGuestUserResponse = true;
            surveyInvitation.allowParticipantsAccessTheirResponse = false;
            surveyInvitation.emailTemplateId = emailTemplates[0].Id;
            surveyInvitation.collectAnonymousResponse = false;
            surveyInvitation.fromEmailAddress = owea.Address;
            surveyInvitation.invitationExpirationDate = Date.today().addDays(14);
            surveyInvitation.isPersonalInvitation = false;
            surveyInvitation.recipients = new List<String> { order.Order_Contact__c };

            if (order.valCustomerPickupWillCall__c) {
                ConnectApi.Surveys.sendSurveyInvitationEmail(pickupSurvey.Id, surveyInvitation);
            } else {
                ConnectApi.Surveys.sendSurveyInvitationEmail(deliverySurvey.Id, surveyInvitation);
            }
        }
    }
}