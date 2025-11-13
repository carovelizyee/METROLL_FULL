public class LogisticsShipmentControllerV2 {

    public static List<Order> ordersNext5WeeksQuery = [SELECT Id, Name, ShippingCity, Freight_Type__c, ShippingStreet,  Truck_Group__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c,Pick_Up_Time__c
                                                            ,AccountId,(SELECT Id, Name, Order__c, Historical_Sales_Price__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c, Line_Item_Total__c FROM Order_Line_Items__r 
                                                                        WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                                                            FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Credit Hold' OR Status = 'Completed' OR Status = 'Partially Picked Up') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null AND Ship_or_Pick_Up_Date__c = NEXT_N_WEEKS:5 ORDER BY Order_Due_Date__c ASC];

    public static List<Order> ordersThisWeekQuery = [SELECT Id, Name, ShippingCity, Freight_Type__c, ShippingStreet, Truck_Group__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c,Pick_Up_Time__c
                                                            ,AccountId,(SELECT Id, Name, Order__c, Historical_Sales_Price__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c, Line_Item_Total__c FROM Order_Line_Items__r 
                                                                        WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                                                            FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Credit Hold' OR Status = 'Completed' OR Status = 'Partially Picked Up') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null AND Ship_or_Pick_Up_Date__c = THIS_WEEK ORDER BY Order_Due_Date__c ASC];
   
    public static List<Order> ordersLastWeekQuery = [SELECT Id, Name, ShippingCity,Freight_Type__c, ShippingStreet, Truck_Group__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c,Pick_Up_Time__c
                                                            ,AccountId,(SELECT Id, Name, Order__c, Historical_Sales_Price__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c, Line_Item_Total__c FROM Order_Line_Items__r 
                                                                        WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                                                            FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Credit Hold' OR Status = 'Completed' OR Status = 'Partially Picked Up') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null AND Ship_or_Pick_Up_Date__c = LAST_WEEK ORDER BY Order_Due_Date__c ASC];


    // done
    @auraEnabled
    public static String getColumnNames(){
        List<Map<String ,String>> fieldSetList  = new  List<Map<String ,String>>();
        try {

            for(Schema.FieldSetMember fieldset : Schema.SObjectType.Order.fieldSets.LogisticsTableV2.getFields()) {
                Map<String ,String> lableAPIMap = new Map<String ,String>();
                lableAPIMap.put(fieldset.getLabel(),fieldset.getFieldPath());
                fieldSetList.add(lableAPIMap);
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        System.debug(fieldSetList);
        return JSON.serialize(fieldSetList);
    }
    // done
    public class OrdersWrapperNext5Weeks {
        @auraEnabled
        public List<Order> ordersThisWeek { get; set; }
        @auraEnabled
        public List<Order> ordersNext5Weeks { get; set; }
        @auraEnabled
        public Map<Id,Order> allOrders { get; set; }
    }
    // done
    @auraEnabled
    public static OrdersWrapperNext5Weeks getStarted(){
        Integer truckNumber = 1;
        List<Order> ordersThisWeek = new List<Order>();
        List<Order> ordersNext5Weeks = new List<Order>();
        Map<String,Integer> areaToTruck = new Map<String,Integer>();
        Map<Id,Order> allOrders = new Map<Id,Order>();
        for(Order ord : ordersThisWeekQuery){
            if(ord.Order_Line_Items__r.size()>0){
                order addOrder = ord;
                if(areaToTruck.containsKey(ord.Delivery_Area__c)){ 
                    ord.Truck_Group__c = areaToTruck.get(ord.Delivery_Area__c);
                }
                else{
                    ord.Truck_Group__c = truckNumber;
                    areaToTruck.put(ord.Delivery_Area__c,truckNumber);
                    truckNumber++;
                }
                allOrders.put(ord.Id,ord);
                ordersThisWeek.add(addOrder);
            }
            for(Order_Line_Item__c oli : ord.Order_Line_Items__r){
                oli.Selected__c = true;
            }
            ord.Selected__c = false;
        }
        areaToTruck = new Map<String,Integer>();
        truckNumber = ordersThisWeek.size()+1;
        for(Order ord : ordersNext5WeeksQuery){
            if(ord.Order_Line_Items__r.size()>0){
                order addOrder = ord;
                if(areaToTruck.containsKey(ord.Delivery_Area__c)){  ord.Truck_Group__c = areaToTruck.get(ord.Delivery_Area__c);
                }
                else{
                    ord.Truck_Group__c = truckNumber;
                    areaToTruck.put(ord.Delivery_Area__c,truckNumber);
                    truckNumber++;
                }
                allOrders.put(ord.Id,ord);
                ordersNext5Weeks.add(addOrder);
                for(Order_Line_Item__c oli : ord.Order_Line_Items__r){
                    oli.Selected__c = true;
                }
            }
            ord.Selected__c = false;
        }

        OrdersWrapperNext5Weeks wrapper = new OrdersWrapperNext5Weeks();
        wrapper.ordersThisWeek = ordersThisWeek;
        wrapper.ordersNext5Weeks = ordersNext5Weeks;
        wrapper.allOrders = allOrders;
        System.debug('wrapper = ' + wrapper);
        return wrapper;
    }
    // done
    public class OrdersWrapperLastWeek {
        @auraEnabled
        public List<Order> ordersThisWeek { get; set; }
        @auraEnabled
        public List<Order> ordersLastWeek { get; set; }
        @auraEnabled
        public Map<Id,Order> allOrders { get; set; }
    }
    // done
    @auraEnabled
    public static OrdersWrapperLastWeek getStartedLastWeek(){
        Integer truckNumber = 1;
        List<Order> ordersThisWeek = new List<Order>();
        List<Order> ordersLastWeek = new List<Order>();
        Map<String,Integer> areaToTruck = new Map<String,Integer>();
        Map<Id,Order> allOrders = new Map<Id,Order>();
        for(Order ord : ordersThisWeekQuery){
            if(ord.Order_Line_Items__r.size()>0){
                order addOrder = ord;
                if(areaToTruck.containsKey(ord.Delivery_Area__c)){ ord.Truck_Group__c = areaToTruck.get(ord.Delivery_Area__c);
                }
                else{
                    ord.Truck_Group__c = truckNumber;
                    areaToTruck.put(ord.Delivery_Area__c,truckNumber);
                    truckNumber++;
                }
                allOrders.put(ord.Id,ord);
                ordersThisWeek.add(addOrder);
            }
            for(Order_Line_Item__c oli : ord.Order_Line_Items__r){ oli.Selected__c = true;
            }
            ord.Selected__c = false;
        }
        areaToTruck = new Map<String,Integer>();
        truckNumber = ordersThisWeek.size()+1;
        for(Order ord : ordersLastWeekQuery){
            if(ord.Order_Line_Items__r.size()>0){
                order addOrder = ord;
                if(areaToTruck.containsKey(ord.Delivery_Area__c)){ ord.Truck_Group__c = areaToTruck.get(ord.Delivery_Area__c);
                }
                else{
                    ord.Truck_Group__c = truckNumber;
                    areaToTruck.put(ord.Delivery_Area__c,truckNumber);
                    truckNumber++;
                }
                allOrders.put(ord.Id,ord);
                ordersLastWeek.add(addOrder);
                for(Order_Line_Item__c oli : ord.Order_Line_Items__r){
                    oli.Selected__c = true;
                }
            }
            ord.Selected__c = false;
        }

        OrdersWrapperLastWeek wrapper = new OrdersWrapperLastWeek();
        wrapper.ordersThisWeek = ordersThisWeek;
        wrapper.ordersLastWeek = ordersLastWeek;
        wrapper.allOrders = allOrders;

        return wrapper;
    }
    //done
    /*@auraEnabled
    public static List<Order> getStartedCustomDates(Date startDate, Date endDate){

        Date myStartDate = startDate;
        Date myEndDate = endDate;
        String myQueryLine1 = 'SELECT Id, Name, ShippingCity, Freight_Type__c, ShippingStreet, Truck_Group__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c,Pick_Up_Time__c';
        String myQueryLine2 = ' ,AccountId,(SELECT Id, Name, Order__c, Historical_Sales_Price__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c, Line_Item_Total__c FROM Order_Line_Items__r ';
        String myQueryLine3 = ' WHERE Shipment__c = null AND (Order_Line_WO_Status__c = \'Pending Work Order\' OR Order_Line_WO_Status__c = \'Work Order Created\' OR Order_Line_WO_Status__c = \'Work Order Completed\' OR Order_Line_WO_Status__c = \'Not Applicable\' ))';
        String myQueryLine4 = ' FROM Order WHERE (Status = \'Created\' OR Status = \'In Progress\' OR Status = \'Credit Hold\' OR Status = \'Completed\') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null AND Ship_or_Pick_Up_Date__c >= :myStartDate AND Ship_or_Pick_Up_Date__c <= :myEndDate Order By Delivery_Area__c';
        
        List<Order> ordersCustomDatesQuery = Database.query(myQueryLine1 + myQueryLine2 + myQueryLine3 + myQueryLine4 );
        System.debug('ordersCustomDatesQuery = ' + ordersCustomDatesQuery);

        Integer truckNumber = 1;
        List<Order> ordersCustomDates = new List<Order>();
        Map<String,Integer> areaToTruck = new Map<String,Integer>();
        for(Order ord : ordersCustomDatesQuery){
            if(ord.Order_Line_Items__r.size()>0){
                order addOrder = ord;
                if(areaToTruck.containsKey(ord.Delivery_Area__c)){ 
                    ord.Truck_Group__c = areaToTruck.get(ord.Delivery_Area__c);
                }
                else{
                    ord.Truck_Group__c = truckNumber;
                    areaToTruck.put(ord.Delivery_Area__c,truckNumber);
                    truckNumber++;
                }
                ordersCustomDates.add(addOrder);
            }
            for(Order_Line_Item__c oli : ord.Order_Line_Items__r){
                oli.Selected__c = true;
            }
            ord.Selected__c = false;
        }

        return ordersCustomDates;
    }*/
    // done
    @auraEnabled
    public static Boolean cancelShipments(List<Shipment__c> insertShipments){
        
        System.debug('insertShipments = '  + insertShipments);
        Boolean deleteSuccessful = false;
        if(insertShipments != null && insertShipments.size()>0){
            delete insertShipments;
            deleteSuccessful = True;
        }
        return deleteSuccessful;
    }
    // done
    @auraEnabled
    public static Boolean cancelFreights(List<Order_Line_Item__c> insertFreights){
        
        System.debug('insertFreights = '  + insertFreights);
        Boolean deleteSuccessful = false;
        if(insertFreights != null && insertFreights.size()>0){
            delete insertFreights;
            deleteSuccessful = True;
        }
        return deleteSuccessful;
    }
    // done
    public class acceptGroupingsReturnWrapper {
        @auraEnabled
        public Map<Integer,List<Order>> truckOrderMappingThis { get; set; }
        @auraEnabled
        public Boolean isSuccess { get; set; }
        @auraEnabled
        public Boolean error { get; set; }
        @auraEnabled
        public String message { get; set; }
        @auraEnabled 
        public List<Order_Line_Item__c> delOLI { get; set; }
        @auraEnabled
        public List<Task> insertTasks { get; set; }
        @auraEnabled
        public List<Order_Line_Item__c> insertFreights { get; set; }
        @auraEnabled
        public List<Shipment__c> insertShipments { get; set; }
    }
    // done
    @auraEnabled
    public static acceptGroupingsReturnWrapper acceptGroupings(List<Order> ordersNext5Weeks){
        System.debug('in Apex method acceptGroupings');

        Boolean isSuccess = True;
        Boolean error = False;
        String message = '';
        
        Map<Integer,Map<Id,Map<String,List<Order>>>> accOrderMappingThis = new Map<Integer,Map<Id,Map<String,List<Order>>>>();
        Map<Integer,List<Order>> truckOrderMappingThis = new Map<Integer,List<Order>>();
        System.debug('ordersNext5Weeks = ' + ordersNext5Weeks);
        for(Order ord : ordersNext5Weeks){
            System.debug('ord = ' + ord);
            List<Order> orders = new List<Order>();
            Map<String,List<Order>> Streetorders = new Map<String,List<Order>>();
            Map<Id,Map<String,List<Order>>> IdOrders = new Map<Id,Map<String,List<Order>>>();
            if(accOrderMappingThis.get((Integer)ord.Truck_Group__c) != null  && accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId) != null 
               && accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId).get(ord.ShippingStreet) != null){ 
                IdOrders = accOrderMappingThis.get((Integer)ord.Truck_Group__c);
                Streetorders = accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId);
                orders = accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId).get(ord.ShippingStreet); 
                orders.add(ord);
                Streetorders.put(ord.ShippingStreet,orders); 
                IdOrders.put(ord.AccountId,Streetorders);
                accOrderMappingThis.put((Integer)ord.Truck_Group__c,IdOrders);
            } else if(accOrderMappingThis.get((Integer)ord.Truck_Group__c) != null && accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId) != null){ 
                IdOrders = accOrderMappingThis.get((Integer)ord.Truck_Group__c);
                Streetorders = accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId); 
                orders.add(ord);
                Streetorders.put(ord.ShippingStreet,orders);
                IdOrders.put(ord.AccountId,Streetorders);
                accOrderMappingThis.put((Integer)ord.Truck_Group__c,IdOrders);
            } else if(accOrderMappingThis.get((Integer)ord.Truck_Group__c) != null ){
                IdOrders = accOrderMappingThis.get((Integer)ord.Truck_Group__c); 
                orders.add(ord);
                Streetorders.put(ord.ShippingStreet,orders); 
                IdOrders.put(ord.AccountId,Streetorders);
                accOrderMappingThis.put((Integer)ord.Truck_Group__c,IdOrders);
            } else {
                orders.add(ord);
                Streetorders.put(ord.ShippingStreet,orders);
                IdOrders.put(ord.AccountId,Streetorders);
                accOrderMappingThis.put((Integer)ord.Truck_Group__c,IdOrders);
            }
            
            List<Order> orders2 = new List<Order>();
            if(truckOrderMappingThis.get((Integer)ord.Truck_Group__c)!=null){ 
                orders2 = truckOrderMappingThis.get((Integer)ord.Truck_Group__c);
            }
            orders2.add(ord);
            truckOrderMappingThis.put((Integer)ord.Truck_Group__c,orders2);
            System.debug('orders2 = ' + orders2);
            System.debug('truckOrderMappingThis = ' + truckOrderMappingThis);
        }
            

        // Check for freight 
        List<Order_Line_Item__c> delOLI = new List<Order_Line_Item__c>();
        List<Task> insertTasks = new List<Task>();
        List<Order_Line_Item__c> insertFreights = new List<Order_Line_Item__c>();
        List<Product2> freightRTProducts = [SELECT Id FROM Product2 WHERE Name =: 'Freight-RT' AND IsActive = True LIMIT 1];
        Id freightRTProductId = freightRTProducts[0].Id;
        List<Product2> freightJSProducts = [SELECT Id FROM Product2 WHERE Name =: 'Freight-JS' AND IsActive = True LIMIT 1];
        Id freightJSProductId = freightJSProducts[0].Id;
        Id recordTypeIdQTY = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        ID taskOwnerId = [SELECT Id FROM User WHERE LastName =: 'Mehboob' LIMIT 1].Id;

        for(Map<Id,Map<String,List<Order>>> accStreetOrders : accOrderMappingThis.values()){
            for(Map<String,List<Order>> accOrders :  accStreetOrders.values()){
                for(List<Order> orders : accOrders.values()){
                    Boolean foundFreight = false;
                    String OrderNumberOLI = null;
                    String OrderNumberOLIId = null;
                    Boolean compFreight = false;
                    String compFreightOrderNumber = '';
                    Decimal HighestPriceFreight = 0;
                    for(Order ord : orders){
                        if(ord.Complimentary_Drop_or_Claim_Freight__c && !compFreight){
                            compFreight = true;
                            compFreightOrderNumber = ord.OrderNumber;
                        }
                        for(Order_Line_Item__c  OLI : ord.Order_Line_Items__r){
                            if(OLI.ProductID__r.Sub_Family_1__c == 'FREIGHT' && !foundFreight && oli.Line_Item_Total__c != 0){
                                foundFreight = true;  
                                OrderNumberOLIId = oli.Id;
                                OrderNumberOLI = ' OLI Number: ' + oli.Name;
                                HighestPriceFreight = oli.Sales_Price__c;
                            } else if(OLI.ProductID__r.Sub_Family_1__c == 'FREIGHT' && foundFreight && oli.Line_Item_Total__c != 0 && oli.Sales_Price__c > HighestPriceFreight){
                                OrderNumberOLIId = oli.Id; 
                                OrderNumberOLI = ' OLI Number: ' + oli.Name;
                                HighestPriceFreight = oli.Sales_Price__c;
                            }
                        }
                    }
                    for(Order ord : orders){
                        System.debug('compFreight '+compFreight);
                        System.debug('foundFreight '+foundFreight);
                        boolean hasFreight = false;
                        if(!compFreight){
                            for(Order_Line_Item__c  OLI : ord.Order_Line_Items__r){
                                if(OrderNumberOLIId == oli.Id){ foundFreight = true; hasFreight = true;
                                } Else if(OLI.ProductID__r.Sub_Family_1__c == 'FREIGHT' && foundFreight){
                                    if(OLI.Invoiced__c){
                                        // Create task for Gulsan Mehboob
                                        Task newTask = new Task(); 
                                        newTask.WhatId = OLI.Order__c;
                                        newTask.Order_Line_Item__c = oli.Id; 
                                        newTask.OwnerId = taskOwnerId;
                                        newTask.ActivityDate = System.today(); 
                                        newTask.Subject = 'Freight needs to be removed from order' ;
                                        newTask.Description = 'Freight already invoiced on this order, but is being shipped with: ' + OrderNumberOLI + ', which has a higher Freight Sales Price or is also invoiced. For more information, contact Gulsan.';
                                        insertTasks.add(newTask);
                                        hasFreight = true;
                                    } else {
                                        // Zero out price as the customer is charged for freight on another order.
                                        if(oli.Sales_Price__c != null && oli.Sales_Price__c != 0)
                                            oli.Historical_Sales_Price__c = oli.Sales_Price__c;
                                            oli.Sales_Price__c = 0;
                                            delOLI.add(oli);
                                            hasFreight = true;
                                    }
                                } Else if(OLI.ProductID__r.Sub_Family_1__c == 'FREIGHT' && !foundFreight && oli.Line_Item_Total__c == 0){
                                    hasFreight = true;
                                    error = true;
                                }
                            }
                        } Else{
                            for(Order_Line_Item__c  OLI : ord.Order_Line_Items__r){
                                if(OLI.ProductID__r.Sub_Family_1__c == 'FREIGHT' ){
                                    if(OLI.Invoiced__c){
                                        // Create task for Gulsan Mehboob
                                        Task newTask = new Task(); newTask.WhatId = OLI.Order__c;
                                        newTask.Order_Line_Item__c = oli.Id; newTask.OwnerId = taskOwnerId;
                                        newTask.ActivityDate = System.today(); newTask.Subject = 'Freight needs to be removed from order' ;
                                        newTask.Description = 'Freight is comp\'ed on another order that this order is being shipped with: ' + compFreightOrderNumber + '. For more information, contact Gulsan.';
                                        insertTasks.add(newTask);
                                        hasFreight = true;
                                    } else {
                                        // Delete
                                        if(oli.Sales_Price__c != null && oli.Sales_Price__c != 0) oli.Historical_Sales_Price__c = oli.Sales_Price__c;
                                        oli.Sales_Price__c = 0;
                                        delOLI.add(oli);
                                        hasFreight = true;
                                    }
                                }
                            }
                        }
                        if(!hasFreight){
                            Order_Line_Item__c oliFreight = new Order_Line_Item__c();
                            if(ord.Freight_Type__c == 'Freight - Route Truck')
                                oliFreight.ProductID__c = freightRTProductId;
                            if(ord.Freight_Type__c == 'Freight - Jobsite Drop')  
                                oliFreight.ProductID__c = freightJSProductId;
                                oliFreight.Order__c = ord.Id;
                                oliFreight.Qty_Ordered__c = 1;
                                oliFreight.RecordTypeId = recordTypeIdQTY;
                            if(foundFreight || compFreight)
                                oliFreight.Qty_Ordered__c = 0;
                            insertFreights.add(oliFreight);
                            foundFreight = true;
                        }
                    }
                    if(error){ 
                        message += 'Freight valIdation check has failed. One of these orders have Freight at $0, which does not charge the customer: ';
                        for(Order ord : orders){  message += ord.OrderNumber+', ';
                        }
                    }
                }
            }
        }
        if(insertFreights.size()>0 && !Test.isRunningTest()) 
            system.debug(' insertFreights = ' + insertFreights);
            system.debug(' insertFreights.size = ' + insertFreights.size());
            insert insertFreights;
        
        List<Shipment__c> insertShipments = new List<Shipment__c>();
        
        List<Order> displayRelatedOrders = new List<Order>();
        if(!error){
            for(List<Order> Orders : truckOrderMappingThis.values()){
                Decimal totalWeightOfLoad = 0;
                Decimal longestLength = 0;
                for(Order Ord : Orders){
                    if(Ord.Estimated_Total_Order_Weight__c != null){
                        totalWeightOfLoad += Ord.Estimated_Total_Order_Weight__c;
                    }
                    if(ord.Longest_Length__c > longestLength){
                        longestLength = ord.Longest_Length__c;
                    }
                    
                }
                Shipment__c insertShipment = new Shipment__c();
                insertShipment.Truck_Group__c = Orders[0].Truck_Group__c;
                insertShipment.Total_Weight_of_the_Load__c = totalWeightOfLoad;
                insertShipment.Longest_Length_Item_Inches__c = longestLength;
                Decimal longestlengthDivision = longestLength / 12;
                insertShipment.Longest_Length_Item_Feet__c = longestlengthDivision.round(System.RoundingMode.HALF_UP);
                insertShipments.add(insertShipment);
            }
            
            if(insertShipments.size()>0)
                system.debug(' insertShipments = ' + insertShipments);
                system.debug(' insertShipments.size = ' + insertShipments.size());
                Insert insertShipments;
        }

        acceptGroupingsReturnWrapper wrapper = new acceptGroupingsReturnWrapper();
        wrapper.truckOrderMappingThis = truckOrderMappingThis;
        wrapper.isSuccess = isSuccess;
        wrapper.delOLI = delOLI;
        wrapper.insertTasks = insertTasks;
        wrapper.insertFreights = insertFreights;
        wrapper.insertShipments = insertShipments;
        wrapper.error = error;
        wrapper.message = message;

        return wrapper;
    }
    // done
    public class shipmentFieldWrapper {
        @auraEnabled
        public String fieldLabel { get; set; }
        @auraEnabled
        public String fieldName { get; set; }
        @auraEnabled 
        public Boolean column0 { get; set; }
        @auraEnabled 
        public Boolean column1 { get; set; }
        @auraEnabled 
        public Boolean column2 { get; set; }
        @auraEnabled
        public Boolean isRequired { get; set; }
    }
    // done
    @auraEnabled
    public static List<shipmentFieldWrapper> getShipmentFieldSet(){
        List<shipmentFieldWrapper> wrappers = new List<shipmentFieldWrapper>();
        List<Map<String ,String>> fieldSetList  = new  List<Map<String ,String>>();
        Integer i = 0;
        try {

            for(Schema.FieldSetMember fieldset : Schema.SObjectType.Shipment__c.fieldSets.ShipmentCreationFlow.getFields()) {
                shipmentFieldWrapper wrapper = new shipmentFieldWrapper();
                wrapper.fieldLabel = fieldset.getLabel();
                wrapper.fieldName = fieldset.getFieldPath();
                wrapper.column0 = Math.mod(i,3) == 0;
                wrapper.column1 = Math.mod(i,3) == 1;
                wrapper.column2 = Math.mod(i,3) == 2;
                wrapper.isRequired = fieldset.getFieldPath() == 'Ship_or_Pick_up_Date__c' || fieldset.getFieldPath() == 'Arrival_Date__c' ? True : False;
                wrappers.add(wrapper);
                i++;
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        System.debug('wrappers');
        System.debug(wrappers);

        return wrappers;
    }
    // done
    @auraEnabled
    public static List<Shipment__c> afterLastTruck(List<Shipment__c> updateShipments, Map<Integer,List<Order>> truckOrderMappingThis, Map<Id,Order> allOrders, List<Order_Line_Item__c> insertFreights, List<Task> insertTasks, List<Order_Line_Item__c> delOLI ){

        // Save
        List<Shipment_Delivery_Group__c> sdgs = new List<Shipment_Delivery_Group__c>();
        Set<Id> shipIds = new Set<Id>();
        List<Order> updateOrders = new List<Order>();
        for(Shipment__c ship : updateShipments){
            List<Order> orders = new List<Order>();
            if(truckOrderMappingThis != null && truckOrderMappingThis.get((Integer)ship.Truck_Group__c) != null)
                orders = truckOrderMappingThis.get((Integer)ship.Truck_Group__c);
            for(Order ord : orders){
                Shipment_Delivery_Group__c sdg = new Shipment_Delivery_Group__c();
                sdg.Shipment__c = ship.Id;
                sdg.Order__c = ord.Id;
                sdg.Name = ord.OrderNumber + ' Shipment - RFQ';
                sdgs.add(sdg);
                shipIds.add(ship.Id);
                Order updateOrder = new Order();
                updateOrder.Id = ord.Id;
                updateOrder.Shipment__c = ship.Id;
                updateOrders.add(updateOrder);
            }
        }
        if(sdgs.size()>0 && !test.isRunningTest()) 
        insert sdgs;
        if(updateOrders.size()>0 && !test.isRunningTest()) 
        update updateOrders;
        // update OLIs
        List<Order_Line_Item__c> olis = new List<Order_Line_Item__c>();
        for(Shipment_Delivery_Group__c sdg : sdgs){
            if(allOrders != null && sdg.Order__c != null && allOrders.get(sdg.Order__c) != null){
                Order ord = allOrders.get(sdg.Order__c);
                for(Order_Line_Item__c OLI : ord.Order_Line_Items__r){
                    if(true){// OLI.Selected__c
                        Order_Line_Item__c oliUpdate = new Order_Line_Item__c();
                        oliUpdate.Id = oli.Id;
                        oliUpdate.Shipment__c = sdg.Shipment__c;
                        oliUpdate.Shipment_Delivery_Group__c = sdg.Id;
                        olis.add(oliUpdate);
                    }
                }
            }
            for(Order_Line_Item__c OLI : insertFreights){
                if(sdg.Order__c == oli.Order__c){
                    Order_Line_Item__c oliUpdate = new Order_Line_Item__c();
                    oliUpdate.Id = oli.Id;
                    oliUpdate.Shipment__c = sdg.Shipment__c;
                    oliUpdate.Shipment_Delivery_Group__c = sdg.Id;
                    olis.add(oliUpdate);
                }
            }
            for(task ta: insertTasks){ 
                if(ta.WhatId == sdg.Order__c){  
                    ta.WhatId = sdg.Shipment__c;
                }
            }
        }
        
        
        if(olis.size()>0 && !test.isRunningTest()) 
        update olis;
        List<Shipment__c> completedShipment = [SELECT Id,Name, (SELECT Id FROM Shipment_Delivery_Groups__r) FROM Shipment__c WHERE ID IN: shipIds];
        if(insertTasks.size()>0 && !test.isRunningTest()){ 
            insert insertTasks;
        }

        if(delOLI.size()>0 && !test.isRunningTest()){ 
            update delOLI;
        }

        return completedShipment;
    }
    
}