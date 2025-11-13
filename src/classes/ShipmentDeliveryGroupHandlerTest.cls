@isTest
public class ShipmentDeliveryGroupHandlerTest {
    private static final ID otherId = Schema.SObjectType.Purchase_Order__c.getRecordTypeInfosByName().get('Other PO').getRecordTypeId();
    @isTest
    public static void Test1() {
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
        Account aVendor = new Account();
        aVendor.Name = 'aVendor';
        aVendor.Email__c = 'aVendor@test.com';
        aVendor.ShippingCity = 'San Diego';
        aVendor.ShippingStreet = '123 Street Test';
        aVendor.ShippingStateCode = 'CA';
        aVendor.ShippingPostalCode = '92020';
        aVendor.BillingCity = 'San Diego';
        aVendor.BillingStreet = '123 Street Test';
        aVendor.BillingStateCode = 'CA';
        aVendor.BillingPostalCode = '92020';
        aVendor.Default_Bill_to_Contact__c = cnt.Id;
        aVendor.RecordTypeId = '01246000000hQWBAA2';
        insert aVendor;
        
        
        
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
        o.Order_Contact__c = cnt.id;
        insert o;
        Shipment__c newShip = new Shipment__c();
        newShip.Date_Needed__c = date.today();
        //newShip. = 'Test';
        insert newShip;
        Shipment_Delivery_Group__c newGroup = new Shipment_Delivery_Group__c();
        newGroup.Shipment__c = newShip.Id;
        newGroup.Order__c = o.id;
        insert newGroup;
        Purchase_Order__c po = new Purchase_Order__c();
        po.RFQ__c = newShip.id;
        po.Name = 'PO: ';
        po.RecordTypeId = otherId;
        po.Vendor_Account_Name__c = aVendor.id;
        insert po;
        Non_Inventory_Item__c nii = new Non_Inventory_Item__c();
        nii.Item_Description__c = 'Freight Charged to Metroll to Deliver Customer Orders';
        nii.Item_Type__c = 'Freight';
        insert nii;
        Other_PO_Line__c poLineItemInput = new Other_PO_Line__c();
        poLineItemInput.Purchase_Order_Num__c = po.id;
        poLineItemInput.Non_Inventory_Item_Name__c = nii.id;
        insert poLineItemInput;
        newGroup.Other_PO_Line__c = poLineItemInput.id;
        Test.startTest();
        update newGroup;
        Test.stopTest();
        
    }
    
}