@isTest
public class LogisticsShipmentControllerV2Test {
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
        
        Map<Integer,List<Order>> truckOrderMappingThis = new Map<Integer,List<Order>>();
        Map<Id, Order> allOrders = new Map<Id, Order>();
        Order o = new Order();
        o.AccountId = a.Id;
        o.EffectiveDate = Date.today();
        o.Status = 'In Progress';
        o.valCustomerPickupWillCall__c = false;
        o.Ship_to_Name__c = 'Testing';
        o.Order_in_Override_Credit__c = true;
        o.Order_Due_Date__c = Date.today().addDays(1);
        o.Ship_or_Pick_Up_Date__c = Date.today();
        o.ShipToContactId = cnt.id;
        o.Delivery_Area__c = 'San Diego';
        o.Freight_Type__c = 'Freight - Route Truck';
        o.Complimentary_Drop_or_Claim_Freight__c = true;
        o.ShippingCity = 'Test';
        o.ShippingState = 'California';
        o.ShippingStreet = 'Test';
        o.ShippingPostalCode = '55555';
        o.Truck_Group__c = 1;
        List<Order> oList1 = new List<Order>();
        oList1.add(o);
        truckOrderMappingThis.put((Integer)o.Truck_Group__c, oList1);
        
        
        Order o2 = new Order();
        o2.AccountId = a.Id;
        o2.EffectiveDate = Date.today();
        o2.Status = 'In Progress';
        o2.valCustomerPickupWillCall__c = false;
        o2.Ship_to_Name__c = 'Testing';
        o2.Order_in_Override_Credit__c = true;
        o2.Order_Due_Date__c = Date.today().addDays(9);
        o2.Ship_or_Pick_Up_Date__c = Date.today().addDays(7);
        o2.ShipToContactId = cnt.id;
        o2.Delivery_Area__c = 'San Diego';
        o2.Freight_Type__c = 'Freight - Route Truck';
        o2.Complimentary_Drop_or_Claim_Freight__c = true;
        o2.ShippingCity = 'Test';
        o2.ShippingState = 'California';
        o2.ShippingStreet = 'Test';
        o2.ShippingPostalCode = '55555';
        o2.Truck_Group__c = 2;
        List<Order> oList2 = new List<Order>();
        oList2.add(o2);
        truckOrderMappingThis.put((Integer)o2.Truck_Group__c, oList2);
        
        Order o3 = new Order();
        o3.AccountId = a.Id;
        o3.EffectiveDate = Date.today();
        o3.Status = 'In Progress';
        o3.valCustomerPickupWillCall__c = false;
        o3.Ship_to_Name__c = 'Testing';
        o3.Order_in_Override_Credit__c = true;
        o3.Order_Due_Date__c = Date.today().addDays(1);
        o3.Ship_or_Pick_Up_Date__c = Date.today();
        o3.ShipToContactId = cnt.id;
        o3.Delivery_Area__c = 'San Diego';
        o3.Freight_Type__c = 'Freight - Route Truck';
        o3.Complimentary_Drop_or_Claim_Freight__c = true;
        o3.ShippingCity = 'Test';
        o3.ShippingState = 'California';
        o3.ShippingStreet = 'Test';
        o3.ShippingPostalCode = '55555';
        o3.Truck_Group__c = 2;
        List<Order> oList3 = new List<Order>();
        oList3.add(o3);
        truckOrderMappingThis.put((Integer)o3.Truck_Group__c, oList3);
        
        Order o4 = new Order();
        o4.AccountId = a.Id;
        o4.EffectiveDate = Date.today();
        o4.Status = 'In Progress';
        o4.valCustomerPickupWillCall__c = false;
        o4.Ship_to_Name__c = 'Testing';
        o4.Order_in_Override_Credit__c = true;
        o4.Order_Due_Date__c = Date.today().addDays(9);
        o4.Ship_or_Pick_Up_Date__c = Date.today().addDays(7);
        o4.ShipToContactId = cnt.id;
        o4.Delivery_Area__c = 'San Diego';
        o4.Freight_Type__c = 'Freight - Route Truck';
        o4.Complimentary_Drop_or_Claim_Freight__c = true;
        o4.ShippingCity = 'Test';
        o4.ShippingState = 'California';
        o4.ShippingStreet = 'Test';
        o4.ShippingPostalCode = '55555';
        o4.Truck_Group__c = 2;
        List<Order> oList4 = new List<Order>();
        oList4.add(o4);
        truckOrderMappingThis.put((Integer)o4.Truck_Group__c, oList4);
        
        List<Order> insertOrder = new List<Order>();
        insertOrder.add(o);
        insertOrder.add(o2);
        insertOrder.add(o3);
        insertOrder.add(o4);
        insert insertOrder;
        
        allOrders.put(o.Id, o);
        allOrders.put(o2.Id, o2);
        
        
        Order_Line_Item__c oli11 = new Order_Line_Item__c();
        oli11.Order__c = o.Id;
        oli11.ProductID__c = p1.Id;
        oli11.Length_Feet__c = 20;
        oli11.Order_Line_WO_Status__c = 'Work Order Created';
        oli11.Selected__c = true;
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
        Test.startTest();
        List<Order_Line_Item__c> oliList = new List<Order_Line_Item__c>();
        oliList.add(oli11);
        oliList.add(oli12);
        oliList.add(oli21);
        oliList.add(oli22);
        insert oliList;
        
        Task t = new Task();
        List<Task> tList = new List<Task>();
        tList.add(t);
        insert tList;
        
        System.debug('query = ' + [SELECT Id, Name, ShippingCity, Freight_Type__c, ShippingStreet, Truck_Group__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c,Pick_Up_Time__c
                                                            ,AccountId,(SELECT Id, Name, Order__c, Historical_Sales_Price__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c, Line_Item_Total__c FROM Order_Line_Items__r 
                                                                        WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                                                            FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Credit Hold' OR Status = 'Completed') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null AND Ship_or_Pick_Up_Date__c = THIS_WEEK Order By Delivery_Area__c]
   			);
        
        
        // Create dummy shipment records to delete
        Shipment__c shipment1 = new Shipment__c(Truck_Group__c = 1);
        Shipment__c shipment2 = new Shipment__c(Truck_Group__c = 2);
        List<Shipment__c> shipments = new List<Shipment__c>();
        shipments.add(shipment1);
        shipments.add(shipment2);
        insert shipments;
        
        // Create dummy freight records to delete
        Order_Line_Item__c freight1 = new Order_Line_Item__c();
        freight1.Order__c = o.Id;
        freight1.ProductID__c = p3.Id;
        freight1.Length_Feet__c = 20;
        freight1.Order_Line_WO_Status__c = 'Work Order Created';
        freight1.Selected__c = true;
        Order_Line_Item__c freight2 = new Order_Line_Item__c();
        freight2.Order__c = o2.Id;
        freight2.ProductID__c = p4.Id;
        freight2.Length_Feet__c = 10;
        freight2.Order_Line_WO_Status__c = 'Work Order Created';
        List<Order_Line_Item__c> freightList = new List<Order_Line_Item__c>();
        oliList.add(freight1);
        oliList.add(freight2);
        insert freightList;

        Date startDate = system.today().addDays(-7);
        Date endDate = system.today();
        
        // Run the code
        
        LogisticsShipmentControllerV2.getColumnNames();
        LogisticsShipmentControllerV2.getStarted();
        LogisticsShipmentControllerV2.getStartedLastWeek();
        //LogisticsShipmentControllerV2.getStartedCustomDates(startDate, endDate);
        LogisticsShipmentControllerV2.acceptGroupings( LogisticsShipmentControllerV2.ordersNext5WeeksQuery);
        LogisticsShipmentControllerV2.getShipmentFieldSet();
        LogisticsShipmentControllerV2.afterLastTruck(shipments, truckOrderMappingThis, allOrders , oliList, tList, oliList );
        LogisticsShipmentControllerV2.cancelShipments(shipments);
        LogisticsShipmentControllerV2.cancelFreights(freightList);
        
        
        Test.stopTest();
    }
    
}