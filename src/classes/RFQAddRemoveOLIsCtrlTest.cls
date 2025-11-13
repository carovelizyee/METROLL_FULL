@isTest
public class RFQAddRemoveOLIsCtrlTest {
@isTest
    private static void test1() {
          // Data setup
        Product2 p3 = new Product2();
        p3.Name = 'Freight-RT';
        p3.Family = 'SERVICES';
        p3.IsActive = true;
        Product2 p4 = new Product2();
        p4.Name = 'Freight-JS';
        p4.Family = 'SERVICES';
        p4.IsActive = true;
        insert new List<Product2> { p3, p4 };
        //SELECT id,name, (SELECT id,Order__c,Order__r.OrderNumber,Street__c,State__c,Zip_Code__c,City__c, Order__r.Account.Name, Order__r.ShipToContactId,
        //                               Order__r.ShipToContact.Name, Order__r.ShipToContact.Phone, Order_Longest_Length__c, Order_Weight__c
        //                               FROM Shipment_Delivery_Groups__r) FROM Shipment__c WHERE ID = :recordId
		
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
		Test.startTest();
        Shipment__c newShip = new Shipment__c();
        newShip.Date_Needed__c = date.today();
        //newShip. = 'Test';
        insert newShip;
        Shipment_Delivery_Group__c newGroup = new Shipment_Delivery_Group__c();
        newGroup.Shipment__c = newShip.Id;
        newGroup.Order__c = o.id;
        insert newGroup;
        ApexPages.StandardController controll =  new ApexPages.StandardController(newShip);
        RFQAddRemoveOLIsCtrl ext = new RFQAddRemoveOLIsCtrl(controll); 
        ext.skipRemoval();
        ext.skipAdd();
        ext.removeOLIs();
        ext.addOLI[0].selected__c = true;
        ext.addOLIs();
        ext.selectAll();
        ext.DEselectAll();
        ext.DEselectAllDel();
        ext.selectAllDel();
        ext.nextHundredAdd();
        ext.nextHundredDel();
        ext.backHundredAdd();
        ext.backHundredDel();
        
        Test.stopTest();
    }
}