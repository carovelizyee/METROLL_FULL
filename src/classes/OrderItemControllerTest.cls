/**
 * Created by cveli on 2/19/2025.
 */

@IsTest
private class OrderItemControllerTest {

    // Setup test data
    @TestSetup
    static void setupTestData() {
        Contact contact = new Contact();
        contact.LastName = 'Test897233';
        contact.Email = 'test@test.com';
        //cnt.AccountId = a.id;
        insert contact;

        // Create test Accounts
        Account acc = new Account();
        acc.Name = 'Test Account ';
        acc.Type = 'Customer';
        acc.Default_Bill_to_Contact__c = contact.Id;
        acc.Industry = 'Technology';
        acc.Email__c = 'test@example.com';

        insert acc;

        // Create test Order
        Order order = new Order();
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.Name = 'Test Order';
        order.AccountId = acc.Id;
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
        insert order;
        Product2 prod = new Product2();
        prod.Name = 'Test834743';
        prod.IsActive = true;
        insert prod;

        // Create test Order Line Items
        List<Order_Line_Item__c> orderLineItems = new List<Order_Line_Item__c>();
        Order_Line_Item__c oli = new Order_Line_Item__c();
        oli.Order__c = order.Id;
        oli.ProductID__c = prod.Id;

        oli.Sales_Price__c = 100;
        oli.Qty_Ordered__c = 5;
        oli.Num_Qty_of_Pieces__c = 5;
        oli.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli.Length_Inches__c = 100;
        oli.Order_Line_Description__c = 'Test Description ';
        oli.Sort_Order__c = 0 ;
        oli.Qty_Ordered__c = 10;
        oli.Sales_Price__c = 100.00;
        oli.Create_PO__c = true;
        oli.Order_Line_WO_Status__c = 'Pending Work Order';
        orderLineItems.add(oli);

        Order_Line_Item__c oli2 = new Order_Line_Item__c();
        oli2.Order__c = order.Id;
        oli2.ProductID__c = prod.Id;

        oli2.Sales_Price__c = 150;
        oli2.Qty_Ordered__c = 5;
        oli2.Num_Qty_of_Pieces__c = 5;
        oli2.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli2.Length_Inches__c = 100;
        oli2.Order_Line_Description__c = 'Test Description ';
        oli2.Sort_Order__c = 0 ;
        oli2.Qty_Ordered__c = 10;
        oli2.Sales_Price__c = 100.00;
        oli2.Create_PO__c = true;
        oli2.Order_Line_WO_Status__c = 'Pending Work Order';
        oli2.Outsourced_Product__c = true;
        orderLineItems.add(oli2);
        insert orderLineItems;


    }

    @IsTest
    static void testRetrieveAccounts() {
        // Start test
        Test.startTest();

        // Call the method
        List<Account> results = OrderItemController.retrieveAccounts();

        // Stop test
        Test.stopTest();
    }

    @IsTest
    static void testGetOrderLineItems() {
        // Get test order
        Order order = [SELECT Id FROM Order LIMIT 1];

        // Start test
        Test.startTest();

        // Call the method
        List<Order_Line_Item__c> results = OrderItemController.getOrderLineItems(order.Id, null, 0);

        // Stop test
        Test.stopTest();
    }

    @IsTest
    static void testGetOrderLineItems2() {
        // Get test order
        Order order = [SELECT Id FROM Order LIMIT 1];

        // Start test
        Test.startTest();

        // Call the method
        List<Order_Line_Item__c> results = OrderItemController.getOrderLineItems(order.Id, 'non-outsource', 0);

        // Stop test
        Test.stopTest();
    }


}