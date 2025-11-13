@isTest
public class LogisticsShipmentControllerTest {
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
        Product2 p3 = new Product2();
        p3.Name = 'Freight-RT';
        p3.Family = 'SERVICES';
        p3.IsActive = true;
        Product2 p4 = new Product2();
        p4.Name = 'Freight-JS';
        p4.Family = 'SERVICES';
        p4.IsActive = true;
        insert new List<Product2> { p1, p2, p3, p4 };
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
        o.Status = 'In Progress';
        o.valCustomerPickupWillCall__c = false;
        o.Ship_to_Name__c = 'Testing';
        o.Order_in_Override_Credit__c = true;
        o.Ship_or_Pick_Up_Date__c = Date.today();
        o.ShipToContactId = cnt.id;
        o.Delivery_Area__c = 'San Diego';
        o.Freight_Type__c = 'Freight - Route Truck';
        o.Complimentary_Drop_or_Claim_Freight__c = false;
        o.ShippingCity = 'Test';
        o.ShippingState = 'California';
        o.ShippingStreet = 'Test';
        o.ShippingPostalCode = '55555';
        o.Pick_Up_Time__c = Time.newInstance(1, 2, 3, 4);
        Order o2 = new Order();
        o2.AccountId = a.Id;
        o2.EffectiveDate = Date.today();
        o2.Status = 'In Progress';
        o2.valCustomerPickupWillCall__c = false;
        o2.Ship_to_Name__c = 'Testing';
        o2.Order_in_Override_Credit__c = true;
        o2.Ship_or_Pick_Up_Date__c = Date.today().addDays(7);
        o2.ShipToContactId = cnt.id;
        o2.Delivery_Area__c = 'San Diego';
        o2.Freight_Type__c = 'Freight - Route Truck';
        o2.Complimentary_Drop_or_Claim_Freight__c = true;
        o2.ShippingCity = 'Test';
        o2.ShippingState = 'California';
        o2.ShippingStreet = 'Test';
        o2.ShippingPostalCode = '55555';
        o2.Pick_Up_Time__c = Time.newInstance(1, 2, 3, 4);
        List<Order> insertOrder = new List<Order>();
        insertOrder.add(o);
        insertOrder.add(o2);
        insert insertOrder;

        Shipment__c newShip = new Shipment__c();
        newShip.Truck_Group__c = 2;
        newShip.Date_Needed__c = date.today();
        insert newShip;
        
        Order_Line_Item__c oli11 = new Order_Line_Item__c();
        oli11.Order__c = o.Id;
        oli11.ProductID__c = p1.Id;
        oli11.Length_Feet__c = 20;
        oli11.Order_Line_WO_Status__c = 'Work Order Created';
        Order_Line_Item__c oli12 = new Order_Line_Item__c();
        oli12.Order__c = o2.Id;
        oli12.ProductID__c = p1.Id;
        oli12.Length_Feet__c = 10;
        oli12.Order_Line_WO_Status__c = 'Work Order Created';
        Order_Line_Item__c oli21 = new Order_Line_Item__c();
        oli21.Order__c = o.Id;
        oli21.ProductID__c = p2.Id;
        oli21.Qty_Ordered__c = 20;
        oli21.Order_Line_WO_Status__c = 'Work Order Created';
        Order_Line_Item__c oli22 = new Order_Line_Item__c();
        oli22.Order__c = o2.Id;
        oli22.ProductID__c = p2.Id;
        oli22.Qty_Ordered__c = 10;
        oli22.Order_Line_WO_Status__c = 'Work Order Created';
        oli22.Sales_Price__c = 2;
        Test.startTest();
		insert new List<Order_Line_Item__c> { oli11, oli12, oli21, oli22 };    
		// Run the code
		
        o.Ship_or_Pick_Up_Date__c = Date.today();
        o2.Ship_or_Pick_Up_Date__c = Date.today().addDays(7);
        update insertOrder;
        System.debug('################Checking order fields' + [SELECT Status, valCustomerPickupWillCall__c, Freight_Type__c, Ship_or_Pick_Up_Date__c FROM Order]);

        LogisticsShipmentController ext = new LogisticsShipmentController(); 
        Shipment__c ship = [Select Id, Truck_Group__c from Shipment__c];
        ext.updateShipment = ship;
        ext.updateShipments = new List<Shipment__c>{ship};
        ext.getStartedLastWeek();
        ext.getStarted();
        ext.groupOrdersThisWeek();
        ext.ungroupOrdersThisWeek();
        ext.groupOrdersNextWeek();
        ext.ungroupOrdersNextWeek();
        ext.removeSelections();
        ext.acceptGroupings();
        ext.deselectAllOLIs();
        ext.selectAllOLIs();
        ext.removeNotSelections();
        ext.acceptGroupings();
        ext.nextTruck();
        ext.nextTruck();
        ext.insertPDF();
        ext.cancel();
		LogisticsWrapper lWrap = new LogisticsWrapper(o2);
        LogisticsWrapper[] ordList = new List<LogisticsWrapper>();
        ordList.add(new LogisticsWrapper(o));
        ordList.add(new LogisticsWrapper(o2));
        ordList.sort();
        lWrap.compareTo(o);
        Test.stopTest();
    }

}