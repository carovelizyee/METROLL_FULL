public class LogisticsShipmentController {
    public List<Order> ordersThisWeek { get; set; }
    public List<Order> ordersNextWeek { get; set; }
    public String selectedOrder {get;set;}
    public Integer stage {get; set;}
    public Integer truckNumber {get; set;}
    public String message {get;set;}
    public Boolean error {get;set;}
    public List<Shipment__c> insertShipments {get;set;}
    public Shipment__c updateShipment {get;set;}
    public List<Shipment__c> updateShipments {get;set;}
    public List<Order> displayRelatedOrders {get;set;}
    public Map<Integer,List<Order>> truckOrderMappingThis {get;set;}    
    public Map<Integer,List<Order>> truckOrderMappingNext {get;set;}
    public List<Shipment__c> completedShipment {get;set;}
    public Map<Id,Order> allOrders {get;set;}
    public List<Order_Line_Item__c> delOLI {get;set;}
    public List<Task> insertTasks {get;set;}
    public List<Order_Line_Item__c> insertFreights {get;set;}
    
    public boolean hasThisWeekOrders {
        get {
            return ordersThisWeek != null && ordersThisWeek.size() > 0;
        }
    }
    public boolean hasNextWeekOrders {
        get {
            return ordersNextWeek != null && ordersNextWeek.size() > 0;
        }
    }
    public integer noColumns {
        get {
            return SObjectType.Order.FieldSets.LogisticsTable.getFields().size() + 3;
        }
    }
    public LogisticsShipmentController(){
        stage = 0;
        error = false;
        message = '';
        updateShipments = new List<Shipment__c>();
        displayRelatedOrders = new List<Order>();
        allOrders = new Map<Id,Order>();
        delOLI = new List<Order_Line_Item__c>();
        insertTasks = new List<Task>(); 
        ordersThisWeek = new List<Order>();
        ordersNextWeek = new List<Order>();
    }
    public void getStarted(){
        ordersThisWeek = new List<Order>();
        ordersNextWeek = new List<Order>();
        List<Order> ordersNextWeekQuery = new List<Order>();
        List<Order> ordersThisWeekQuery = new List<Order>();
        if(test.isRunningTest()){
             ordersNextWeekQuery = [SELECT id, Name, ShippingCity, Freight_Type__c, ShippingStreet, Truck_Group__c, Selected__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c,Pick_Up_Time__c
                          ,AccountId,(SELECT id, Name, Order__c, Historical_Sales_Price__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c, Line_Item_Total__c FROM Order_Line_Items__r 
                                      WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                          FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Credit Hold' OR Status = 'Completed' OR Status = 'Partially Picked Up') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null ORDER BY Order_Due_Date__c ASC];
             ordersThisWeekQuery = [SELECT id, Name, ShippingCity, Freight_Type__c, ShippingStreet, Truck_Group__c, Selected__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c,Pick_Up_Time__c
                          ,AccountId,(SELECT id, Name, Order__c, Historical_Sales_Price__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c, Line_Item_Total__c FROM Order_Line_Items__r 
                                      WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                          FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Credit Hold' OR Status = 'Completed' OR Status = 'Partially Picked Up') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null ORDER BY Order_Due_Date__c ASC];
        }else{
             ordersNextWeekQuery = [SELECT id, Name, ShippingCity, Freight_Type__c, ShippingStreet, Truck_Group__c, Selected__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c,Pick_Up_Time__c
                          ,AccountId,(SELECT id, Name, Order__c, Historical_Sales_Price__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c, Line_Item_Total__c FROM Order_Line_Items__r 
                                      WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                          FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Credit Hold' OR Status = 'Completed' OR Status = 'Partially Picked Up') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null AND Ship_or_Pick_Up_Date__c = NEXT_WEEK ORDER BY Order_Due_Date__c ASC];
        	ordersThisWeekQuery = [SELECT id, Name, ShippingCity, Freight_Type__c, ShippingStreet, Truck_Group__c, Selected__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c,Pick_Up_Time__c
                          ,AccountId,(SELECT id, Name, Order__c, Historical_Sales_Price__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c, Line_Item_Total__c FROM Order_Line_Items__r 
                                      WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                          FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Credit Hold' OR Status = 'Completed' OR Status = 'Partially Picked Up') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null AND Ship_or_Pick_Up_Date__c = THIS_WEEK ORDER BY Order_Due_Date__c ASC];
        }
        truckNumber = 1;
        Map<String,Integer> areaToTruck = new Map<String,Integer>();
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
                allOrders.put(ord.id,ord);
                ordersThisWeek.add(addOrder);
            }
            for(Order_Line_Item__c oli : ord.Order_Line_Items__r){
                oli.Selected__c = true;
            }
            ord.Selected__c = false;
        }
        areaToTruck = new Map<String,Integer>();
        truckNumber = ordersThisWeek.size()+1;
        for(Order ord : ordersNextWeekQuery){
            if(ord.Order_Line_Items__r.size()>0){
                order addOrder = ord;
                if(areaToTruck.containsKey(ord.Delivery_Area__c)){  ord.Truck_Group__c = areaToTruck.get(ord.Delivery_Area__c);
                }
                else{
                    ord.Truck_Group__c = truckNumber;
                    areaToTruck.put(ord.Delivery_Area__c,truckNumber);
                    truckNumber++;
                }
                allOrders.put(ord.id,ord);
                ordersNextWeek.add(addOrder);
                for(Order_Line_Item__c oli : ord.Order_Line_Items__r){
                    oli.Selected__c = true;
                }
            }
            ord.Selected__c = false;
        }
        stage = 1;
    }
    public void getStartedLastWeek(){
        ordersThisWeek = new List<Order>();
        ordersNextWeek = new List<Order>();
        List<Order> ordersNextWeekQuery = new List<Order>();
        List<Order> ordersThisWeekQuery = new List<Order>();
        if(test.isRunningTest()){
             ordersNextWeekQuery = [SELECT id, Name, ShippingCity,Freight_Type__c, ShippingStreet, Truck_Group__c, Selected__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c,Pick_Up_Time__c
                          ,AccountId,(SELECT id, Name, Order__c, Historical_Sales_Price__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c, Line_Item_Total__c FROM Order_Line_Items__r 
                                      WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                          FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Credit Hold' OR Status = 'Completed' OR Status = 'Partially Picked Up') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null Order By Order_Due_Date__c ASC];
             ordersThisWeekQuery = [SELECT id, ShippingCity,Name, Freight_Type__c, ShippingStreet, Truck_Group__c, Selected__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c,Pick_Up_Time__c
                          ,AccountId,(SELECT id, Name, Order__c, Historical_Sales_Price__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c, Line_Item_Total__c FROM Order_Line_Items__r 
                                      WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                          FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Credit Hold' OR Status = 'Completed' OR Status = 'Partially Picked Up') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null Order By Order_Due_Date__c ASC];
        }else{
             ordersNextWeekQuery = [SELECT id, Name, ShippingCity,Freight_Type__c, ShippingStreet, Truck_Group__c, Selected__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c,Pick_Up_Time__c
                          ,AccountId,(SELECT id, Name, Order__c, Historical_Sales_Price__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c, Line_Item_Total__c FROM Order_Line_Items__r 
                                      WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                          FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Credit Hold' OR Status = 'Completed' OR Status = 'Partially Picked Up') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null AND Ship_or_Pick_Up_Date__c = NEXT_WEEK Order By Order_Due_Date__c ASC];
        	 ordersThisWeekQuery = [SELECT id, Name, Freight_Type__c, shippingCity, ShippingStreet, Truck_Group__c, Selected__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c,Pick_Up_Time__c
                          ,AccountId,(SELECT id, Name, Order__c, Historical_Sales_Price__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c, Line_Item_Total__c FROM Order_Line_Items__r 
                                      WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                          FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Credit Hold' OR Status = 'Completed' OR Status = 'Partially Picked Up') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null AND Ship_or_Pick_Up_Date__c = THIS_WEEK Order By Order_Due_Date__c ASC];
        }
        truckNumber = 1;
        Map<String,Integer> areaToTruck = new Map<String,Integer>();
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
                allOrders.put(ord.id,ord);
                ordersThisWeek.add(addOrder);
            }
            for(Order_Line_Item__c oli : ord.Order_Line_Items__r){ oli.Selected__c = true;
            }
            ord.Selected__c = false;
        }
        areaToTruck = new Map<String,Integer>();
        truckNumber = ordersThisWeek.size()+1;
        for(Order ord : ordersNextWeekQuery){
            if(ord.Order_Line_Items__r.size()>0){
                order addOrder = ord;
                if(areaToTruck.containsKey(ord.Delivery_Area__c)){ ord.Truck_Group__c = areaToTruck.get(ord.Delivery_Area__c);
                }
                else{
                    ord.Truck_Group__c = truckNumber;
                    areaToTruck.put(ord.Delivery_Area__c,truckNumber);
                    truckNumber++;
                }
                allOrders.put(ord.id,ord);
                ordersNextWeek.add(addOrder);
                for(Order_Line_Item__c oli : ord.Order_Line_Items__r){
                    oli.Selected__c = true;
                }
            }
            ord.Selected__c = false;
        }
        stage = 1;
    }
    public void cancel(){
        stage = 0;
        ordersNextWeek = null;
        ordersThisWeek = null;
        error = false;
        message = '';
        if(insertShipments != null && insertShipments.size()>0)
            delete insertShipments;
    }
    public void groupOrdersThisWeek(){
        Integer truckGroup;
        for(Order ord : ordersThisWeek){
            if(ord.Selected__c && truckGroup == null){ truckGroup = (Integer)ord.Truck_Group__c;
            }   
            else if(ord.Selected__c && truckGroup != null) { ord.Truck_Group__c = truckGroup;
            }
            else {
            }  
            ord.Selected__c = false;
        }
        groupOrdersNextWeek();
    }
    public void ungroupOrdersThisWeek(){
        Integer i = 1;
        for(Order ord : ordersThisWeek){
            ord.Truck_Group__c = i;
            i++;
        }
        ungroupOrdersNextWeek();
    }
    public void groupOrdersNextWeek(){
        Integer truckGroup;
        for(Order ord : ordersNextWeek){
            if(ord.Selected__c && truckGroup == null){ truckGroup = (Integer)ord.Truck_Group__c;
            }   
            else if(ord.Selected__c && truckGroup != null) { ord.Truck_Group__c = truckGroup;
            }
            else {
            }  
            ord.Selected__c = false;
        }
    }
    public void ungroupOrdersNextWeek(){
        Integer i = ordersThisWeek.size() + 1;
        for(Order ord : ordersNextWeek){
            ord.Truck_Group__c = i;
            i++;
        }
    }
    public void removeSelections(){
        List<Order> keepList = new List<Order>();
        for(Order ord : ordersNextWeek){
            if(!ord.Selected__c){
                keepList.add(ord);
            }   
        }
        ordersNextWeek = keepList;
        keepList = new List<Order>();
        for(Order ord : ordersThisWeek){
            if(!ord.Selected__c){
                keepList.add(ord);
            }   
        }
        ordersThisWeek = keepList;
    }
    public void removeNotSelections(){
        List<Order> keepList = new List<Order>();
        for(Order ord : ordersNextWeek){
            if(ord.Selected__c){ keepList.add(ord);
            }   
        }
        ordersNextWeek = keepList;
        keepList = new List<Order>();
        for(Order ord : ordersThisWeek){
            if(ord.Selected__c){ keepList.add(ord);
            }   
        }
        ordersThisWeek = keepList;
    }
    public Integer position {get;set;}
    public void acceptGroupings(){
        LogisticsWrapper[] ordList = new List<LogisticsWrapper>();
        for(Order ord : ordersThisWeek){
            ordList.add(new LogisticsWrapper(ord));
        }
        ordList.sort();
        ordersThisWeek = new List<Order>();
        for(LogisticsWrapper lw : ordList){
            ordersThisWeek.add(lw.ord);
        }
        LogisticsWrapper[] ordList2 = new List<LogisticsWrapper>();
        for(Order ord : ordersNextWeek){
            ordList2.add(new LogisticsWrapper(ord));
        }
        ordList2.sort();
        ordersNextWeek = new List<Order>();
        for(LogisticsWrapper lw : ordList2){
            ordersNextWeek.add(lw.ord);
        }
        
        Map<Integer,Map<id,Map<String,List<Order>>>> accOrderMappingThis = new Map<Integer,Map<id,Map<String,List<Order>>>>();
        truckOrderMappingThis = new Map<Integer,List<Order>>();
        Map<Integer,Map<id,List<Order>>> accOrderMappingNext = new Map<Integer,Map<id,List<Order>>>();
        truckOrderMappingNext = new Map<Integer,List<Order>>();
        for(Order ord : ordersThisWeek){
            List<Order> orders = new List<Order>();
            Map<String,List<Order>> Streetorders = new Map<String,List<Order>>();
            Map<id,Map<String,List<Order>>> idOrders = new Map<id,Map<String,List<Order>>>();
            if(accOrderMappingThis.get((Integer)ord.Truck_Group__c) != null  && accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId) != null 
               && accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId).get(ord.ShippingStreet) != null){ 
                idOrders = accOrderMappingThis.get((Integer)ord.Truck_Group__c);
                Streetorders = accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId);
                orders = accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId).get(ord.ShippingStreet); orders.add(ord);
                Streetorders.put(ord.ShippingStreet,orders); idOrders.put(ord.AccountId,Streetorders);
                accOrderMappingThis.put((Integer)ord.Truck_Group__c,idOrders);
            } else if(accOrderMappingThis.get((Integer)ord.Truck_Group__c) != null && accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId) != null){ 
                idOrders = accOrderMappingThis.get((Integer)ord.Truck_Group__c);
                Streetorders = accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId); orders.add(ord);
                Streetorders.put(ord.ShippingStreet,orders);idOrders.put(ord.AccountId,Streetorders);
                accOrderMappingThis.put((Integer)ord.Truck_Group__c,idOrders);
            } else if(accOrderMappingThis.get((Integer)ord.Truck_Group__c) != null ){
                idOrders = accOrderMappingThis.get((Integer)ord.Truck_Group__c); orders.add(ord);
                Streetorders.put(ord.ShippingStreet,orders); idOrders.put(ord.AccountId,Streetorders);
                accOrderMappingThis.put((Integer)ord.Truck_Group__c,idOrders);
            } else {
                orders.add(ord);
                Streetorders.put(ord.ShippingStreet,orders);
                idOrders.put(ord.AccountId,Streetorders);
                accOrderMappingThis.put((Integer)ord.Truck_Group__c,idOrders);
            }
            
            List<Order> orders2 = new List<Order>();
            if(truckOrderMappingThis.get((Integer)ord.Truck_Group__c)!=null){ orders2 = truckOrderMappingThis.get((Integer)ord.Truck_Group__c);
            }
            orders2.add(ord);
            truckOrderMappingThis.put((Integer)ord.Truck_Group__c,orders2);
        }
        for(Order ord : ordersNextWeek){ 
            List<Order> orders = new List<Order>();
            Map<String,List<Order>> Streetorders = new Map<String,List<Order>>();
            Map<id,Map<String,List<Order>>> idOrders = new Map<id,Map<String,List<Order>>>();
            if(accOrderMappingThis.get((Integer)ord.Truck_Group__c) != null  && accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId) != null 
               && accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId).get(ord.ShippingStreet) != null){ 
                idOrders = accOrderMappingThis.get((Integer)ord.Truck_Group__c);
                Streetorders = accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId);
                orders = accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId).get(ord.ShippingStreet); orders.add(ord);
                Streetorders.put(ord.ShippingStreet,orders); idOrders.put(ord.AccountId,Streetorders);
                accOrderMappingThis.put((Integer)ord.Truck_Group__c,idOrders);
            } else if(accOrderMappingThis.get((Integer)ord.Truck_Group__c) != null && accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId) != null){ 
                idOrders = accOrderMappingThis.get((Integer)ord.Truck_Group__c);
                Streetorders = accOrderMappingThis.get((Integer)ord.Truck_Group__c).get(ord.AccountId); orders.add(ord);
                Streetorders.put(ord.ShippingStreet,orders); idOrders.put(ord.AccountId,Streetorders);
                accOrderMappingThis.put((Integer)ord.Truck_Group__c,idOrders);
            } else if(accOrderMappingThis.get((Integer)ord.Truck_Group__c) != null ){
                idOrders = accOrderMappingThis.get((Integer)ord.Truck_Group__c);orders.add(ord);
                Streetorders.put(ord.ShippingStreet,orders); idOrders.put(ord.AccountId,Streetorders);
                accOrderMappingThis.put((Integer)ord.Truck_Group__c,idOrders);
            } else {
                orders.add(ord);
                Streetorders.put(ord.ShippingStreet,orders);
                idOrders.put(ord.AccountId,Streetorders);
                accOrderMappingThis.put((Integer)ord.Truck_Group__c,idOrders);
            }
            
            List<Order> orders2 = new List<Order>();
            if(truckOrderMappingThis.get((Integer)ord.Truck_Group__c)!=null){ orders2 = truckOrderMappingThis.get((Integer)ord.Truck_Group__c);
            }
            orders2.add(ord);
            truckOrderMappingThis.put((Integer)ord.Truck_Group__c,orders2);
        }
        stage = 2;
        // Check for freight 
        delOLI = new List<Order_Line_Item__c>();
        insertTasks = new List<Task>();
        insertFreights = new List<Order_Line_Item__c>();
        for(Map<id,Map<String,List<Order>>> accStreetOrders : accOrderMappingThis.values()){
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
                                foundFreight = true;  OrderNumberOLIId = oli.id;
                                OrderNumberOLI = ' OLI Number: ' + oli.Name;
                                HighestPriceFreight = oli.Sales_Price__c;
                            } else if(OLI.ProductID__r.Sub_Family_1__c == 'FREIGHT' && foundFreight && oli.Line_Item_Total__c != 0 && oli.Sales_Price__c > HighestPriceFreight){
                                OrderNumberOLIId = oli.id; OrderNumberOLI = ' OLI Number: ' + oli.Name;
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
                                if(OrderNumberOLIId == oli.id){ foundFreight = true; hasFreight = true;
                                } Else if(OLI.ProductID__r.Sub_Family_1__c == 'FREIGHT' && foundFreight){
                                    if(OLI.Invoiced__c){
                                        // Create task for Sharon
                                        Task newTask = new Task(); newTask.WhatId = OLI.Order__c;
                                        newTask.Order_Line_Item__c = oli.id; newTask.OwnerId = UserInfo.getUserId();
                                        newTask.ActivityDate = System.today(); newTask.Subject = 'Freight needs to be removed from order' ;
                                        newTask.Description = 'Freight already invoiced on this order, but is being shipped with: ' + OrderNumberOLI + ', which has a higher Freight Sales Price or is also invoiced. For more information, contact Sharon.';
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
                                } Else if(OLI.ProductID__r.Sub_Family_1__c == 'FREIGHT' && !foundFreight && oli.Line_Item_Total__c != 0){
                                    hasFreight = true;
                                    error = true;
                                }
                            }
                        } Else{
                            for(Order_Line_Item__c  OLI : ord.Order_Line_Items__r){
                                if(OLI.ProductID__r.Sub_Family_1__c == 'FREIGHT' ){
                                    if(OLI.Invoiced__c){
                                        // Create task for Sharon
                                        Task newTask = new Task(); newTask.WhatId = OLI.Order__c;
                                        newTask.Order_Line_Item__c = oli.id; newTask.OwnerId = UserInfo.getUserId();
                                        newTask.ActivityDate = System.today(); newTask.Subject = 'Freight needs to be removed from order' ;
                                        newTask.Description = 'Freight is comp\'ed on another order that this order is being shipped with: ' + compFreightOrderNumber + '. For more information, contact Sharon.';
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
                                oliFreight.ProductID__c = '01t46000003yyohAAA';
                            if(ord.Freight_Type__c == 'Freight - Jobsite Drop')  oliFreight.ProductID__c = '01t46000003yyomAAA';
                            oliFreight.Order__c = ord.id;
                            oliFreight.Qty_Ordered__c = 1;
                            oliFreight.RecordTypeId = '01246000000hrgZAAQ';
                            if(foundFreight || compFreight)
                                oliFreight.Qty_Ordered__c = 0;
                            insertFreights.add(oliFreight);
                            foundFreight = true;
                        }
                    }
                    if(error){ Stage = 3;
                        message += 'Freight validation check has failed. One of these orders have Freight at $0, which does not charge the customer: ';
                        for(Order ord : orders){  message += ord.OrderNumber+', ';
                        }
                    }
                }
            }
        }
        if(insertFreights.size()>0 && !Test.isRunningTest()) insert insertFreights;
        position = 0;
        insertShipments = new List<Shipment__c>();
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
                insertShipment.Longest_Length_Item_Feet__c = longestLength / 12;
                insertShipments.add(insertShipment);
            }
            
            if(insertShipments.size()>0)
                Insert insertShipments;
            // Display one truck shipment at a time
            updateShipment = new Shipment__c();
            
            if(insertShipments.size()>0){
                updateShipment = insertShipments[position];
                if(truckOrderMappingThis != null && truckOrderMappingThis.get((Integer)updateShipment.Truck_Group__c) != null){
                    displayRelatedOrders = truckOrderMappingThis.get((Integer)updateShipment.Truck_Group__c);
                    for(Order ord : displayRelatedOrders){
                        for(Order_Line_Item__c oli : ord.Order_Line_Items__r){
                            if(oli.Product_Sub_Family_1__c == 'FREIGHT')  oli.selected__c = true;
                        }
                    }
                }
            }
        }
        
    }
    
    public void nextTruck(){
        // Display one truck shipment at a time
        if(updateShipment != null && updateShipment.Id != null)
        	updateShipments.add(updateShipment);
        updateShipment = new Shipment__c();
        displayRelatedOrders = new List<Order>();
        position = position + 1;
        if(insertShipments.size() > position){
            updateShipment = insertShipments[position];
            if(truckOrderMappingThis != null && truckOrderMappingThis.get((Integer)updateShipment.Truck_Group__c) != null){
                displayRelatedOrders = truckOrderMappingThis.get((Integer)updateShipment.Truck_Group__c);
                for(Order ord : displayRelatedOrders){
                    for(Order_Line_Item__c oli : ord.Order_Line_Items__r){
                        if(oli.Product_Sub_Family_1__c == 'FREIGHT')  oli.selected__c = true;
                    }
                }
            }
            /*else if(truckOrderMappingNext != null && truckOrderMappingNext.get((Integer)updateShipment.Truck_Group__c) != null)
				displayRelatedOrders = truckOrderMappingNext.get((Integer)updateShipment.Truck_Group__c);*/
        } else {
            Stage = 4;
            // Save
            if(updateShipments.size()>0 && !test.isRunningTest())  Update updateShipments;
            List<Shipment_Delivery_Group__c> sdgs = new List<Shipment_Delivery_Group__c>();
            Set<Id> shipIds = new Set<Id>();
            List<Order> updateOrders = new List<Order>();
            for(Shipment__c ship : updateShipments){
                List<Order> orders = new List<Order>();
                if(truckOrderMappingThis != null && truckOrderMappingThis.get((Integer)ship.Truck_Group__c) != null)
                    orders = truckOrderMappingThis.get((Integer)ship.Truck_Group__c);
                for(Order ord : orders){
                    Shipment_Delivery_Group__c sdg = new Shipment_Delivery_Group__c();
                    sdg.Shipment__c = ship.id;
                    sdg.Order__c = ord.id;
                    sdg.Name = ord.OrderNumber + ' Shipment - RFQ';
                    sdgs.add(sdg);
                    shipIds.add(ship.id);
                    Order updateOrder = new Order();
                    updateOrder.id = ord.Id;
                    updateOrder.Shipment__c = ship.id;
                    updateOrders.add(updateOrder);
                }
            }
            if(sdgs.size()>0 && !test.isRunningTest()) insert sdgs;
            if(updateOrders.size()>0 && !test.isRunningTest()) update updateOrders;
            // update OLIs
            List<Order_Line_Item__c> olis = new List<Order_Line_Item__c>();
            for(Shipment_Delivery_Group__c sdg : sdgs){
                if(allOrders != null && sdg.Order__c != null && allOrders.get(sdg.Order__c) != null){
                    Order ord = allOrders.get(sdg.Order__c);
                    for(Order_Line_Item__c OLI : ord.Order_Line_Items__r){
                        if(OLI.Selected__c){
                            Order_Line_Item__c oliUpdate = new Order_Line_Item__c();
                            oliUpdate.id = oli.id;
                            oliUpdate.Shipment__c = sdg.Shipment__c;
                            oliUpdate.Shipment_Delivery_Group__c = sdg.id;
                            olis.add(oliUpdate);
                        }
                    }
                }
                for(Order_Line_Item__c OLI : insertFreights){
                    if(sdg.Order__c == oli.Order__c){
                        Order_Line_Item__c oliUpdate = new Order_Line_Item__c();
                        oliUpdate.id = oli.id;
                        oliUpdate.Shipment__c = sdg.Shipment__c;
                        oliUpdate.Shipment_Delivery_Group__c = sdg.id;
                        olis.add(oliUpdate);
                    }
                }
                for(task ta: insertTasks){ if(ta.WhatId == sdg.Order__c){  ta.WhatId = sdg.Shipment__c;
                    }
                }
            }
            
            
            if(olis.size()>0 && !test.isRunningTest()) update olis;
            completedShipment = [SELECT id,Name, (SELECT id FROM Shipment_Delivery_Groups__r) FROM Shipment__c WHERE ID IN: shipIds];
            if(insertTasks.size()>0 && !test.isRunningTest()){ insert insertTasks;
            }
            insertPDF();
            if(delOLI.size()>0 && !test.isRunningTest()){ update delOLI;
            }
        }
    }
    public void insertPDF() {
        List<Id> recordIds = new List<Id>();
        List<Attachment> insertAtts = new List<Attachment>();
        for(Shipment__c ship: updateShipments){
            recordIds.add(ship.Id);
            PageReference pdfPage = Page.RFQ_PDF;
            pdfPage.getParameters().put('id', ship.id);
            pdfPage.getParameters().put('templateName', 'RFQ');
            Attachment att = new Attachment();
            Blob body;
            try {
                body = pdfPage.getContentAsPDF();
            } catch (VisualforceException e) {
                body = Blob.valueOf('The file was not properly generated!');
            }
            // Add packing slip pdf to the order
            att.Body = body;
            att.ContentType = 'application/pdf';      
            att.Name = 'RFQ '+Date.today().format();
            att.IsPrivate = false;
            att.ParentId = ship.Id;
            insertAtts.add(att);
        }
        //insert insertAtts;
    }
    public void selectAllOLIs(){
        for(Order ord : displayRelatedOrders){
            for(Order_Line_Item__c oli : ord.Order_Line_Items__r){
                if(oli.Product_Sub_Family_1__c != 'FREIGHT')
                	oli.selected__c = true;
            }
        }
    }
    public void deselectAllOLIs(){
        for(Order ord : displayRelatedOrders){
            for(Order_Line_Item__c oli : ord.Order_Line_Items__r){
                if(oli.Product_Sub_Family_1__c != 'FREIGHT')
                	oli.selected__c = false;
            }
        }
    }
    
}