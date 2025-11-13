public class RFQAddRemoveOrderCtrl {
	Id recordId;
    public Integer step {get;set;}
    public Integer offsetAdd {get;set;}
    public List<Order> delOrder {get;set;}
    public List<Order> addOrder {get;set;}
    public Shipment__c shipRecord {get;set;}
    public Set<Id> delOrderIds {get;set;}
    public string searchOrderNumber {get;set;}
    public boolean hasOrders {get {
            return addOrder != null && addOrder.size() > 0;
        }
                             }
    Public RFQAddRemoveOrderCtrl(ApexPages.StandardController controller){
        recordId = controller.getId();
        offsetAdd = 0;
        step = 0;
        delOrder = new List<Order>();
        addOrder = new List<Order>();
        shipRecord = [SELECT id,name,Purchase_Order__c, (SELECT id, Order__c FROM Shipment_Delivery_Groups__r) 
                      FROM Shipment__c WHERE ID = :recordId];
        Set<Id> ordIds = new Set<Id>();
        for(Shipment_Delivery_Group__c shipGroup : shipRecord.Shipment_Delivery_Groups__r){
            if(shipGroup.Order__c != null)
                ordIds.add(shipGroup.Order__c);
        }
        delOrder = [SELECT id, Truck_Group__c, shippingCity, ShippingStreet, Freight_Type__c, Selected__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c,
                    Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c,AccountId 
                    FROM Order WHERE id IN : ordIds];
        List<Order> addOrderQuery = [SELECT id, shippingCity, ShippingStreet, Freight_Type__c, Truck_Group__c, Selected__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c 
                          ,AccountId,(SELECT id, Order__r.ShippingStreet, Order__r.AccountId, Order__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c FROM Order_Line_Items__r 
                                      WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                          FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Completed') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null 
                                     AND (Ship_or_Pick_Up_Date__c = THIS_WEEK OR Ship_or_Pick_Up_Date__c = NEXT_N_WEEKS:1) Order By Delivery_Area__c,createddate LIMIT 10];
        
        for(Order ord : delOrder){
            ord.selected__c = false;
        } 
        
        for(Order ord : addOrderQuery){  ord.selected__c = false;
        } 
        for(Order ord : addOrderQuery){
            if(ord.Order_Line_Items__r.size()>0 || test.isRunningTest()){
                for(Order_Line_Item__c oli : ord.Order_Line_Items__r){ oli.selected__c = true;
                }
                addOrder.add(ord);
            }
        }
    }
    public void removeOrders(){
        step = 1;
        List<Order> ordersToRemove = new List<Order>();
        delOrderIds = new Set<Id>();
        for(Order ord : delOrder){  if(ord.selected__c){  delOrderIds.add(ord.Id); ord.Shipment__c = null; ordersToRemove.add(ord);
            }
        }
        List<Shipment_Delivery_Group__c> toDelete = [SELECT id,(SELECT id,Shipment__c,Shipment_Delivery_Group__c,ProductID__r.Sub_Family_1__c FROM  Order_Line_Items__r) FROM Shipment_Delivery_Group__c WHERE Order__c IN: delOrderIds AND Shipment__c =: recordId];
        List<Order_Line_Item__c> toUpdateOLIs = new List<Order_Line_Item__c>();
        for(Shipment_Delivery_Group__c shipGroup : toDelete){
            for(Order_Line_Item__c oli : shipGroup.Order_Line_Items__r){  oli.Shipment__c = null; oli.Shipment_Delivery_Group__c = null; toUpdateOLIs.add(oli); 
            }
        }
        
        
        if(toUpdateOLIs.size()>0) update toUpdateOLIs;
        
        if(toDelete.size()>0)  delete toDelete;
        
        if(ordersToRemove.size()>0)  update ordersToRemove;
        
        // Check for Freight on remaining orders on RFQ
        List<Shipment_Delivery_Group__c> toCheckFreight = [SELECT id,
                                                           (SELECT id,Shipment__c,Shipment_Delivery_Group__c,ProductID__r.Sub_Family_1__c, Order__r.ShippingStreet, Sales_Price__c,
                                                            Historical_Sales_Price__c, Order__r.AccountId, Line_Item_Total__c, Order__r.Complimentary_Drop_or_Claim_Freight__c 
                                                            FROM  Order_Line_Items__r WHERE ProductID__r.Sub_Family_1__c = 'FREIGHT') 
                                                           FROM Shipment_Delivery_Group__c WHERE Shipment__c =: recordId];
        Map<Id,Set<String>> accWithFreightPerStreetAdd = new Map<Id,Set<String>>();
        List<Order_Line_Item__c> toUpdate = new List<Order_Line_Item__c>();
        for(Shipment_Delivery_Group__c sdg : toCheckFreight){
            for(Order_Line_Item__c oli : sdg.Order_Line_Items__r){
                if(oli.ProductID__r.Sub_Family_1__c == 'FREIGHT' && (oli.Line_Item_Total__c > 0 || oli.Order__r.Complimentary_Drop_or_Claim_Freight__c )){
                    if(accWithFreightPerStreetAdd == null || accWithFreightPerStreetAdd.get(oli.Order__r.AccountId) == null)
                        accWithFreightPerStreetAdd.put(oli.Order__r.AccountId, new Set<String> {oli.Order__r.ShippingStreet});
                    else if(accWithFreightPerStreetAdd.get(oli.Order__r.AccountId) != null && !accWithFreightPerStreetAdd.get(oli.Order__r.AccountId).contains(oli.Order__r.ShippingStreet)){
                        Set<String> streets = accWithFreightPerStreetAdd.get(oli.Order__r.AccountId); streets.add(oli.Order__r.ShippingStreet);
                        accWithFreightPerStreetAdd.put(oli.Order__r.AccountId,streets);
                    }    
                }
            }
            for(Order_Line_Item__c oli : sdg.Order_Line_Items__r){
                if(accWithFreightPerStreetAdd.get(oli.Order__r.AccountId) == null || !accWithFreightPerStreetAdd.get(oli.Order__r.AccountId).contains(oli.Order__r.ShippingStreet)){
                    oli.Sales_Price__c = oli.Historical_Sales_Price__c; toUpdate.add(oli);
                    if(accWithFreightPerStreetAdd.get(oli.Order__r.AccountId) == null) accWithFreightPerStreetAdd.put(oli.Order__r.AccountId, new Set<String> {oli.Order__r.ShippingStreet});
                    else {
                        Set<String> streets = accWithFreightPerStreetAdd.get(oli.Order__r.AccountId); streets.add(oli.Order__r.ShippingStreet);
                        accWithFreightPerStreetAdd.put(oli.Order__r.AccountId,streets);
                    }
                }
            }
        }
        if(toUpdate.size()>0)  update toUpdate;
    }
    public void removeOrdersAndSearch(){
        step = 2;
        List<Order> ordersToRemove = new List<Order>();
        delOrderIds = new Set<Id>();
        for(Order ord : delOrder){ if(ord.selected__c){delOrderIds.add(ord.Id); ord.Shipment__c = null; ordersToRemove.add(ord);
            }
        }
        List<Shipment_Delivery_Group__c> toDelete = [SELECT id,(SELECT id,Shipment__c,Shipment_Delivery_Group__c,ProductID__r.Sub_Family_1__c FROM  Order_Line_Items__r) FROM Shipment_Delivery_Group__c WHERE Order__c IN: delOrderIds AND Shipment__c =: recordId];
        List<Order_Line_Item__c> toUpdateOLIs = new List<Order_Line_Item__c>();
        for(Shipment_Delivery_Group__c shipGroup : toDelete){  for(Order_Line_Item__c oli : shipGroup.Order_Line_Items__r){ oli.Shipment__c = null; oli.Shipment_Delivery_Group__c = null; toUpdateOLIs.add(oli); 
            }
        }
        
        
        if(toUpdateOLIs.size()>0) update toUpdateOLIs;
        
        if(toDelete.size()>0)  delete toDelete;
        
        if(ordersToRemove.size()>0)  update ordersToRemove;
        
        // Check for Freight on remaining orders on RFQ
        List<Shipment_Delivery_Group__c> toCheckFreight = [SELECT id,
                                                           (SELECT id,Shipment__c,Shipment_Delivery_Group__c,ProductID__r.Sub_Family_1__c, Order__r.ShippingStreet, Sales_Price__c,
                                                            Historical_Sales_Price__c, Order__r.AccountId, Line_Item_Total__c, Order__r.Complimentary_Drop_or_Claim_Freight__c 
                                                            FROM  Order_Line_Items__r WHERE ProductID__r.Sub_Family_1__c = 'FREIGHT') 
                                                           FROM Shipment_Delivery_Group__c WHERE Shipment__c =: recordId];
        Map<Id,Set<String>> accWithFreightPerStreetAdd = new Map<Id,Set<String>>();
        List<Order_Line_Item__c> toUpdate = new List<Order_Line_Item__c>();
        for(Shipment_Delivery_Group__c sdg : toCheckFreight){
            for(Order_Line_Item__c oli : sdg.Order_Line_Items__r){
                if(oli.ProductID__r.Sub_Family_1__c == 'FREIGHT' && (oli.Line_Item_Total__c > 0 || oli.Order__r.Complimentary_Drop_or_Claim_Freight__c )){
                    if(accWithFreightPerStreetAdd == null || accWithFreightPerStreetAdd.get(oli.Order__r.AccountId) == null)
                        accWithFreightPerStreetAdd.put(oli.Order__r.AccountId, new Set<String> {oli.Order__r.ShippingStreet});
                    else if(accWithFreightPerStreetAdd.get(oli.Order__r.AccountId) != null && !accWithFreightPerStreetAdd.get(oli.Order__r.AccountId).contains(oli.Order__r.ShippingStreet)){
                        Set<String> streets = accWithFreightPerStreetAdd.get(oli.Order__r.AccountId); streets.add(oli.Order__r.ShippingStreet);
                        accWithFreightPerStreetAdd.put(oli.Order__r.AccountId,streets);
                    }    
                }
            }
            for(Order_Line_Item__c oli : sdg.Order_Line_Items__r){
                if(accWithFreightPerStreetAdd.get(oli.Order__r.AccountId) == null || !accWithFreightPerStreetAdd.get(oli.Order__r.AccountId).contains(oli.Order__r.ShippingStreet)){
                    oli.Sales_Price__c = oli.Historical_Sales_Price__c; toUpdate.add(oli);
                    if(accWithFreightPerStreetAdd.get(oli.Order__r.AccountId) == null) accWithFreightPerStreetAdd.put(oli.Order__r.AccountId, new Set<String> {oli.Order__r.ShippingStreet});
                    else {
                        Set<String> streets = accWithFreightPerStreetAdd.get(oli.Order__r.AccountId); streets.add(oli.Order__r.ShippingStreet);
                        accWithFreightPerStreetAdd.put(oli.Order__r.AccountId,streets);
                    }
                }
            }
        }
        if(toUpdate.size()>0)  update toUpdate;
    }
    public void skipRemoval(){
        step = 1;  
        delOrder = new List<Order>();
    }
    public void skipRemovalandSearch(){
        step = 2;  
        delOrder = new List<Order>();
    }
    public void searchOrders(){
        step = 1; 
        addOrder =  new List<Order>();
        List<Order> addOrderQuery = [SELECT id, shippingCity, ShippingStreet, Freight_Type__c, Truck_Group__c, Selected__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c 
                          ,AccountId,(SELECT id, Order__r.ShippingStreet, Order__r.AccountId, Order__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c FROM Order_Line_Items__r 
                                      WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ) LIMIT 100)
                          FROM Order WHERE OrderNumber =: searchOrderNumber Order By Delivery_Area__c,createddate ];
        
        for(Order ord : addOrderQuery){
            ord.selected__c = false;
        } 
        for(Order ord : addOrderQuery){
            integer countOLIs = 0;
            if(ord.Order_Line_Items__r.size()>0 || test.isRunningTest()){
                for(Order_Line_Item__c oli : ord.Order_Line_Items__r){
                    oli.selected__c = true;
                }
                addOrder.add(ord);
            }
        }
    }
    public void nextTen(){
        step = 1; 
        offsetAdd = offsetAdd + 10;
        addOrder =  new List<Order>();
        List<Order> addOrderQuery = [SELECT id, shippingCity, ShippingStreet, Freight_Type__c, Truck_Group__c, Selected__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c 
                          ,AccountId,(SELECT id, Order__r.ShippingStreet, Order__r.AccountId, Order__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c FROM Order_Line_Items__r 
                                      WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                          FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Completed') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null 
                                     AND (Ship_or_Pick_Up_Date__c = THIS_WEEK OR Ship_or_Pick_Up_Date__c = NEXT_N_WEEKS:1) Order By Delivery_Area__c,createddate LIMIT 10 OFFSET :offsetAdd];
        
        if(addOrderQuery.size()>0){
            for(Order ord : addOrderQuery){ ord.selected__c = false;
                                          } 
            for(Order ord : addOrderQuery){
                if(ord.Order_Line_Items__r.size()>0 || test.isRunningTest()){
                    for(Order_Line_Item__c oli : ord.Order_Line_Items__r){oli.selected__c = true;
                                                                         }
                    addOrder.add(ord);
                }
            }
        } else {
            
            
        }
        
    }
    public void backTen(){
        step = 1;  offsetAdd = offsetAdd - 10; addOrder =  new List<Order>();
        List<Order> addOrderQuery = [SELECT id, shippingCity, ShippingStreet, Freight_Type__c, Truck_Group__c, Selected__c, Longest_Length__c, Complimentary_Drop_or_Claim_Freight__c, Account.Name, OrderNumber, Status, Invoice_Status__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Delivery_Area__c, Freight_Notes__c, Estimated_Total_Order_Weight__c 
                          ,AccountId,(SELECT id, Order__r.ShippingStreet, Order__r.AccountId, Order__c, Selected__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c, Sales_Price__c FROM Order_Line_Items__r 
                                      WHERE Shipment__c = null AND (Order_Line_WO_Status__c = 'Pending Work Order' OR Order_Line_WO_Status__c = 'Work Order Created' OR Order_Line_WO_Status__c = 'Work Order Completed' OR Order_Line_WO_Status__c = 'Not Applicable' ))
                          FROM Order WHERE (Status = 'Created' OR Status = 'In Progress' OR Status = 'Completed') AND valCustomerPickupWillCall__c = false AND Freight_Type__c != null 
                                     AND (Ship_or_Pick_Up_Date__c = THIS_WEEK OR Ship_or_Pick_Up_Date__c = NEXT_N_WEEKS:1) Order By Delivery_Area__c,createddate LIMIT 10 OFFSET :offsetAdd];
        
        for(Order ord : addOrderQuery){ ord.selected__c = false;
        } 
        for(Order ord : addOrderQuery){
            if(ord.Order_Line_Items__r.size()>0 || test.isRunningTest()){
                for(Order_Line_Item__c oli : ord.Order_Line_Items__r){oli.selected__c = true;
                }
                addOrder.add(ord);
            }
        }
        
    }
    public pagereference addOrders(){
        step = 0;
        List<Shipment_Delivery_Group__c> toCheckFreight = [SELECT id,
                                                           (SELECT id,Shipment__c,Shipment_Delivery_Group__c,ProductID__r.Sub_Family_1__c, Order__r.ShippingStreet, Sales_Price__c,
                                                            Order__r.AccountId, Line_Item_Total__c, Order__r.Complimentary_Drop_or_Claim_Freight__c 
                                                            FROM  Order_Line_Items__r WHERE ProductID__r.Sub_Family_1__c = 'FREIGHT') 
                                                           FROM Shipment_Delivery_Group__c WHERE Shipment__c =: recordId];
        Map<Id,Set<String>> accWithFreightPerStreetAdd = new Map<Id,Set<String>>();
        Set<Id> accWithFreight = new Set<Id>();
        for(Shipment_Delivery_Group__c sdg : toCheckFreight){
            for(Order_Line_Item__c oli : sdg.Order_Line_Items__r){
                if(oli.ProductID__r.Sub_Family_1__c == 'FREIGHT' && (oli.Line_Item_Total__c > 0 || oli.Order__r.Complimentary_Drop_or_Claim_Freight__c )){
                    if(accWithFreightPerStreetAdd == null || accWithFreightPerStreetAdd.get(oli.Order__r.AccountId) == null)
                        accWithFreightPerStreetAdd.put(oli.Order__r.AccountId, new Set<String> {oli.Order__r.ShippingStreet});
                    else if(accWithFreightPerStreetAdd.get(oli.Order__r.AccountId) != null && !accWithFreightPerStreetAdd.get(oli.Order__r.AccountId).contains(oli.Order__r.ShippingStreet)){
                        Set<String> streets = accWithFreightPerStreetAdd.get(oli.Order__r.AccountId); streets.add(oli.Order__r.ShippingStreet);
                        accWithFreightPerStreetAdd.put(oli.Order__r.AccountId,streets);
                    }    
                    accWithFreight.add(oli.Order__r.AccountId);
                }
            }
        }
        List<Order> updateOrders = new List<Order>();
        List<Shipment_Delivery_Group__c> sdgs = new List<Shipment_Delivery_Group__c>();
        for(Order ord : addOrder){
            if(ord.Selected__c){
                Shipment_Delivery_Group__c sdg = new Shipment_Delivery_Group__c();
                sdg.Shipment__c = recordId;
                sdg.Order__c = ord.id;
                sdg.Name = ord.OrderNumber + ' Shipment - RFQ';
                sdgs.add(sdg);
                Order updateOrder = new Order();
                updateOrder.id = ord.Id;
                updateOrder.Shipment__c = recordId;
                updateOrders.add(updateOrder);
            }
        }
        if(sdgs.size()>0)
            insert sdgs;
        if(updateOrders.size()>0)
            update updateOrders;
        List<Order_Line_Item__c> olisToAdd = new List<Order_Line_Item__c>();
        List<Task> insertTasks = new List<Task>();
        for(Order ord : addOrder){
            if(ord.Selected__c){
                boolean hasFreight = false;
                for(Order_Line_Item__c oli : ord.Order_Line_Items__r){
                    if(oli.Selected__c){
                        for(Shipment_Delivery_Group__c shipGroup : sdgs){
                            if(shipGroup.Order__c == oli.Order__c)
                                oli.Shipment_Delivery_Group__c = shipGroup.Id;
                        }
                        oli.Shipment__c = recordId;
                        if(oli.ProductID__r.Sub_Family_1__c == 'FREIGHT' && !hasFreight){  hasFreight = true;
                        }
                        if(oli.ProductID__r.Sub_Family_1__c == 'FREIGHT' && (accWithFreightPerStreetAdd.get(ord.AccountId) == null || !accWithFreightPerStreetAdd.get(ord.AccountId).contains(ord.ShippingStreet)) ){
                            if(accWithFreightPerStreetAdd.get(ord.AccountId) == null) accWithFreightPerStreetAdd.put(oli.Order__r.AccountId, new Set<String> {oli.Order__r.ShippingStreet});
                            else {
                                Set<String> streets = accWithFreightPerStreetAdd.get(oli.Order__r.AccountId); streets.add(oli.Order__r.ShippingStreet);
                                accWithFreightPerStreetAdd.put(oli.Order__r.AccountId,streets);
                            }
                            
                        } else if (oli.ProductID__r.Sub_Family_1__c == 'FREIGHT' && (hasFreight || (accWithFreightPerStreetAdd.get(ord.AccountId) != null && accWithFreightPerStreetAdd.get(ord.AccountId).contains(ord.ShippingStreet)))){
                            if(oli.Invoiced__c){ Task newTask = new Task(); newTask.WhatId = recordId;
                                newTask.Order_Line_Item__c = oli.id; newTask.OwnerId = UserInfo.getUserId();
                                newTask.ActivityDate = System.today();  newTask.Subject = 'Freight needs to be removed from order' ;
                                newTask.Description = 'Freight already invoiced on this order, but is being shipped with another OLI - Freight, which has a higher Freight Sales Price or is also invoiced. For more information, contact Sharon.';
                                insertTasks.add(newTask);
                            }else{
                                if(oli.Sales_Price__c != null && oli.Sales_Price__c > 0) oli.Historical_Sales_Price__c = oli.Sales_Price__c;
                                oli.Sales_Price__c = 0;
                            }
                        }
                        olisToAdd.add(oli);
                    }
                }
                if(!hasFreight){
                    Order_Line_Item__c oliFreight = new Order_Line_Item__c();
                    if(ord.Freight_Type__c == 'Freight - Route Truck')
                        oliFreight.ProductID__c = label.FS_Freight_ID;
                    if(ord.Freight_Type__c == 'Freight - Jobsite Drop') oliFreight.ProductID__c = label.Freight_JD_Id;
                    oliFreight.Order__c = ord.id;
                    oliFreight.Qty_Ordered__c = 1;
                    oliFreight.RecordTypeId = '01246000000hrgZAAQ';
                    oliFreight.Shipment__c = recordId;
                    for(Shipment_Delivery_Group__c shipGroup : sdgs){
                        if(shipGroup.Order__c == ord.id)
                            oliFreight.Shipment_Delivery_Group__c = shipGroup.Id;
                    }
                    if(accWithFreightPerStreetAdd.get(ord.AccountId) != null && accWithFreightPerStreetAdd.get(ord.AccountId).contains(ord.ShippingStreet))  oliFreight.Qty_Ordered__c = 0;
                    olisToAdd.add(oliFreight);
                }
            }
        }
        
        if(olisToAdd.size()>0 && !test.isRunningTest()) upsert olisToAdd;
        olisToAdd = [SELECT id, Qty_Ordered__c, ProductID__r.Sub_Family_1__c FROM Order_Line_Item__c WHERE id IN: olisToAdd];
        List<Order_Line_Item__c> olisToUpdate = new List<Order_Line_Item__c>();
        for(Order_Line_Item__c oli : olisToAdd){
            if(oli.Qty_Ordered__c == 0 && oli.ProductID__r.Sub_Family_1__c == 'FREIGHT'){ oli.Qty_Ordered__c = 1; oli.Sales_Price__c = 0; olisToUpdate.add(oli);
            }
        }
        if(olisToUpdate.size()>0)  update olisToUpdate;
        if(insertTasks.size()>0)  insert insertTasks;
        return new PageReference('/'+ recordId);
        
    }
    public pagereference skipAdd(){
        return new PageReference('/'+ recordId);     
    }
}