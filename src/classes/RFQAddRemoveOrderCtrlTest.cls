@isTest
public class RFQAddRemoveOrderCtrlTest {
    @TestSetup
    private static void testSetup() {
// Data setup
        Product2 p3 = new Product2();
        p3.Name = 'Freight-RT';
        p3.Family = 'SERVICES';
        p3.IsActive = true;
        Product2 p4 = new Product2();
        p4.Name = 'Freight-JS';
        p4.Family = 'SERVICES';
        p4.IsActive = true;
        insert new List<Product2>{
                p3, p4
        };
        Material__c mat = new Material__c();
        mat.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        mat.Product_is_Active__c = true;
        insert new List<Material__c>{
                mat
        };
        // Data setup
        Product2 prod1 = new Product2();
        prod1.Name = 'Test983743';
        prod1.IsActive = true;
        prod1.Family = 'PANEL';
        prod1.Sub_Family_1__c = 'OTHER';
        prod1.Material_Record_Type__c = 'MANUFACTURED';
        prod1.QuantityUnitOfMeasure = 'Each';
        prod1.Raw_Material_Assigned__c = mat.id;
        Product2 prod2 = new Product2();
        prod2.Name = 'Test983744';
        prod2.IsActive = true;
        prod2.Family = 'SERVICES';
        prod2.Sub_Family_1__c = 'PACKAGING';
        prod2.Material_Record_Type__c = 'Not Applicable';
        prod2.QuantityUnitOfMeasure = 'Each';
        Product2 prod3 = new Product2();
        prod3.Name = 'Test983745';
        prod3.IsActive = true;
        prod3.Family = 'SERVICES';
        prod3.Sub_Family_1__c = 'FREIGHT';
        prod3.Material_Record_Type__c = 'Not Applicable';
        prod3.QuantityUnitOfMeasure = 'Each';
        insert new List<product2>{
                prod1, prod2, prod3
        };
        Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat1.Product_Catalog_Name__c = prod1.Id;
        mat1.Product_is_Active__c = true;
        insert new List<Material__c>{
                mat1
        };

        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = a.id;
        insert cnt;
        Account a = new Account();
        a.Name = 'Test982632';
        a.Email__c = 'test873682@test.com';
        a.ShippingCity = 'San Diego';
        a.ShippingStreet = '123 Street Test';
        a.ShippingStateCode = 'CA';
        a.ShippingPostalCode = '92020';
        a.BillingCity = 'San Diego';
        a.BillingStreet = '123 Street Test';
        a.BillingStateCode = 'CA';
        a.BillingPostalCode = '92020';
        a.Default_Bill_to_Contact__c = cnt.Id;
        insert a;


        Order o = new Order();
        o.AccountId = a.Id;
        o.EffectiveDate = Date.today();
        o.Status = 'In Progress';
        o.valCustomerPickupWillCall__c = false;
        o.Ship_to_Name__c = 'Testing';
        o.Order_in_Override_Credit__c = true;
        o.Ship_or_Pick_Up_Date__c = Date.today();
        o.ShipToContactId = cnt.id;
        o.Delivery_Area__c = 'San Diego';
        o.Freight_Type__c = 'Freight - Route Truck';
        o.Complimentary_Drop_or_Claim_Freight__c = true;
        o.ShippingCity = 'Test';
        o.ShippingState = 'California';
        o.ShippingStreet = 'Test';
        o.ShippingPostalCode = '55555';
        o.Complimentary_Drop_or_Claim_Freight__c = true;
        Order o2 = new Order();
        o2.AccountId = a.Id;
        o2.EffectiveDate = Date.today();
        o2.Status = 'In Progress';
        o2.valCustomerPickupWillCall__c = false;
        o2.Ship_to_Name__c = 'Testing';
        o2.Order_in_Override_Credit__c = true;
        o2.Ship_or_Pick_Up_Date__c = Date.today().addDays(7);
        o2.ShipToContactId = cnt.id;
        o2.ShippingCity = 'Test';
        o2.ShippingState = 'California';
        o2.ShippingStreet = 'Test';
        o2.ShippingPostalCode = '55555';
        o2.Delivery_Area__c = 'San Diego';
        o2.Freight_Type__c = 'Freight - Route Truck';
        o2.Complimentary_Drop_or_Claim_Freight__c = true;
        List<Order> insertOrder = new List<Order>();
        insertOrder.add(o);
        insertOrder.add(o2);
        insert insertOrder;
        Order_Line_Item__c oli1 = new Order_Line_Item__c();
        oli1.Order__c = o2.Id;
        oli1.ProductID__c = prod3.Id;
        oli1.Sales_Price__c = 100;
        oli1.Qty_Ordered__c = 5;
        oli1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli1.Order_Line_WO_Status__c = 'Pending Work Order';
        insert oli1;

        Shipment__c newShip = new Shipment__c();
        newShip.Date_Needed__c = date.today();
        //newShip. = 'Test';
        insert newShip;
        Shipment_Delivery_Group__c newGroup = new Shipment_Delivery_Group__c();
        newGroup.Shipment__c = newShip.Id;
        newGroup.Order__c = o.id;
        insert newGroup;
    }
    @isTest
    private static void test1() {
        Shipment__c newShip = [SELECT ID, Name, Date_Needed__c From Shipment__c LIMIT 1];
        Test.startTest();
        ApexPages.StandardController controll = new ApexPages.StandardController(newShip);
        RFQAddRemoveOrderCtrl ext = new RFQAddRemoveOrderCtrl(controll);
        ext.skipRemoval();
        ext.skipAdd();
        Order ord = [SELECT ID, orderNumber From Order LIMIT 1];
        ext.searchOrderNumber = ord.orderNumber;
        ext.removeOrders();
        ext.searchOrders();
        ext.removeOrdersAndSearch();
        ext.searchOrders();
        ext.skipRemovalandSearch();
        ext.searchOrders();
        ext.addOrder[0].selected__c = true;
        ext.addOrders();
        ext.searchOrders();

        ext.nextTen();
        ext.backTen();
        Test.stopTest();
    }
}