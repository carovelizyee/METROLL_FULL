/**
 * Created by EdsonG on 9/26/2022.
 */
@IsTest
public with sharing class PickupReminderEmailSchedulableTest {
    static testMethod void myTestMethod() {
        Product2 p1 = new Product2();
        p1.Name = 'Test983731';
        p1.IsActive = true;
        insert p1;

        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = acc.id;
        insert cnt;

        Account acc = new Account();
        acc.Name = 'Test982632';
        acc.Email__c = 'test873682@test.com';
        acc.ShippingCity = 'San Diego';
        acc.ShippingStreet = '123 Street Test';
        acc.ShippingStateCode = 'CA';
        acc.ShippingPostalCode = '92020';
        acc.BillingCity = 'San Diego';
        acc.BillingStreet = '123 Street Test';
        acc.BillingStateCode = 'CA';
        acc.BillingPostalCode = '92020';
        acc.Default_Bill_to_Contact__c = cnt.Id;
        insert acc;

        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.valCustomerPickupWillCall__c = true;
        or2.Release_Order_into_Production__c = false;
        or2.Order_Due_Date__c = Date.newInstance(2022, 9, 12);
        or2.Order_Approved__c = true;
        or2.Portal_Accepted__c = true;
        or2.Override_Due_Date__c = Date.newInstance(2022, 9, 13);
        or2.Ship_or_Pick_Up_Date__c = system.today()-1;//Date.newInstance(2022, 9, 28);
        or2.Order_Schedule__c = true;
        insert or2;
        List<Order> tmpOrderList = new List<Order>();
        tmpOrderList.add(or2);
        Test.startTest();
        PickupReminderEmailSchedule myClass = new PickupReminderEmailSchedule ();
        myClass.loadOrders = tmpOrderList;
        myClass.EmailReminder();
        String chron = '0 0 23 * * ?';
        system.schedule('Test Sched', chron, myClass);
        test.stopTest();
    }
}