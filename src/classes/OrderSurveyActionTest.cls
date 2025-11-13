@isTest
public class OrderSurveyActionTest {
    @isTest(seeAllData=true)
    static void testSendSurvey() {
        Contact contact = new Contact(LastName = 'Contact', Email = 'testContact@test.com.invalid');
        insert contact;

        Account account = new Account(Name = 'An Account', Email__c = 'testAccount@test.com.invalid', Default_Bill_to_Contact__c = contact.Id);
        insert account;

        Order order1 = new Order(Name = 'Order 1', Delivery_Area__c = 'San Diego', valCustomerPickupWillCall__c = false, Order_Contact__c = contact.Id, AccountId = account.Id, EffectiveDate = Date.today());
        Order order2 = new Order(Name = 'Order 2', valCustomerPickupWillCall__c = true, Order_Contact__c = contact.Id, AccountId = account.Id, EffectiveDate = Date.today());

        insert new List<Order> { order1, order2 };

        Test.startTest();
        OrderSurveyAction.sendSurvey(new List<Id> { order1.Id, order2.Id });
        Test.stopTest();
    }
}