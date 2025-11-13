@isTest
public class ReleaseForLoadingRFQTest {
@isTest
    private static void testReleasePage() {
         // Data setup
        List<Product_Family_Order__mdt> mdts = [SELECT Family__c, Order__c FROM Product_Family_Order__mdt ORDER BY Order__c ASC];
        
        Product2 p1 = new Product2();
        p1.Name = 'Test983731';
        p1.Family = mdts[0].Family__c;
        p1.IsActive = true;
        Product2 p2 = new Product2();
        p2.Name = 'Test983732';
        p2.Family = mdts[1].Family__c;
        p2.IsActive = true;
        insert new List<Product2> { p1, p2 };
        Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        //mat1.Product_Catalog_Name__c = prod1.Id;
        mat1.Product_is_Active__c = true;
        Material__c mat2 = new Material__c();
        mat2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat2.Product_Catalog_Name__c = p2.Id;
        mat2.Product_is_Active__c = true;
        insert new List<Material__c> { mat1, mat2 }; 
		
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
        o.Status = 'Draft';
        o.valCustomerPickupWillCall__c = true;
        o.Order_in_Override_Credit__c = true;
        insert o;

        Order_Line_Item__c oli11 = new Order_Line_Item__c();
        oli11.Order__c = o.Id;
        oli11.ProductID__c = p1.Id;
        oli11.Length_Feet__c = 20;
        oli11.Order_Line_WO_Status__c = 'Work Order Created';
        Order_Line_Item__c oli12 = new Order_Line_Item__c();
        oli12.Order__c = o.Id;
        oli12.ProductID__c = p1.Id;
        oli12.Length_Feet__c = 10;
        oli12.Order_Line_WO_Status__c = 'Work Order Created';
        Order_Line_Item__c oli21 = new Order_Line_Item__c();
        oli21.Order__c = o.Id;
        oli21.ProductID__c = p2.Id;
        oli21.Qty_Ordered__c = 20;
        oli21.Order_Line_WO_Status__c = 'Work Order Created';
        Order_Line_Item__c oli22 = new Order_Line_Item__c();
        oli22.Order__c = o.Id;
        oli22.ProductID__c = p2.Id;
        oli22.Qty_Ordered__c = 10;
        oli22.Order_Line_WO_Status__c = 'Work Order Created';
        Test.startTest();
		insert new List<Order_Line_Item__c> { oli11, oli12, oli21, oli22 };    
        Shipment__c newShip = new Shipment__c();
        newShip.Date_Needed__c = date.today();
        //newShip. = 'Test';
        insert newShip;
        Shipment_Delivery_Group__c newGroup = new Shipment_Delivery_Group__c();
        newGroup.Shipment__c = newShip.Id;
        newGroup.Order__c = o.id;
        
        insert newGroup;
		// Run the code
		
        ApexPages.StandardController controll =  new ApexPages.StandardController(newShip);
        ReleaseForLoadingRFQ ext = new ReleaseForLoadingRFQ(controll); 
        ext.saveEvent();

        Test.stopTest();
    }
}