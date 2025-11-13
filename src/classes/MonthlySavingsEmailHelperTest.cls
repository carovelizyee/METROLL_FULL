/**
 * Created by cveli on 12/7/2023.
 */

@IsTest
private class MonthlySavingsEmailHelperTest {
    @IsTest
    static void testBehavior() {

        string testName = 'TestName';
        Contact contact = new Contact();
        contact.FirstName = 'Jane';
        contact.LastName = testName;
        contact.Email = 'jane@'+testName+'.invalid';
        insert contact;


        Account acc = new Account();
        acc.Name = 'Test - ' + testName;
        acc.Email__c = 'test'+testName+'@test.com';
        acc.Default_Bill_to_Contact__c = contact.Id;


        insert acc;

        contact.AccountId = acc.Id;
        update contact;


        Order order = new Order();
        order.AccountId = acc.id;
        order.Order_Contact__c = contact.Id;
        order.Status = 'Completed';
        order.EffectiveDate =Date.newInstance(2023,11,11);
        order.valCustomerPickupWillCall__c =true;
        order.Portal_Order__c = true;
        insert order;

        Product2 prod2 = new Product2();
        prod2.Name = 'Test_PBR';
        prod2.IsActive = true;
        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
        insert prod2;


        Order_Line_Item__c oli = new Order_Line_Item__c();
        oli.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('LENGTHxQTY').getRecordTypeId();
        oli.Order__c = order.id;
        oli.ProductID__c = Prod2.id;

        oli.Num_Qty_of_Pieces__c = 10;

        oli.Discount__c = 0.0;
        insert oli;

        oli.Sales_Price__c = 123.0;
        oli.Qty_Ordered__c = 10;
        update oli;
        MonthlySavingsEmailHelper.MonthlyDiscountPerAccount(null);
    }
}