public class ReleaseForLoadingRFQ {
    Id recordId;
    public Shipment__c shipRecord {get;set;}
    public Schedule_Loading_Event__c eve {get;set;}
    public List<Order> orders {get;set;}
    public String OrderNumbers {get;set;}
    public String OrderNotes {get;set;}
    public Date startDate {get;set;}
    public Time startTime {get;set;}
	public ReleaseForLoadingRFQ(ApexPages.StandardController controller) {
        OrderNumbers = '';
        OrderNotes = '';
        startDate = Date.today();
        startTime = System.now().time();
        recordId = controller.getId();
        shipRecord = [SELECT id,name,Purchase_Order__c,Vendor_Account__c,Vendor_Account__r.Name,Purchase_Order__r.Vendor_Account_Name__c,Purchase_Order__r.Vendor_Account_Name__r.name,
                      (SELECT id, Order__c FROM Shipment_Delivery_Groups__r) FROM Shipment__c WHERE ID = :recordId];
        Set<Id> ordIds = new Set<Id>();
        for(Shipment_Delivery_Group__c sdg : shipRecord.Shipment_Delivery_Groups__r){
            if(sdg.order__c != null)
                ordIds.add(sdg.order__c);
        }
        Orders = [SELECT id,AccountId,status, OrderNumber,Account.name, Loading_Notes__c FROM Order WHERE Id IN: ordIds];
        Integer countNotReadyOrders = 0;
        for(Order ord : Orders){
            OrderNumbers = OrderNumbers + ord.OrderNumber + '; ';
            if(ord.Loading_Notes__c != null)
                OrderNotes = OrderNotes + ord.Loading_Notes__c + '; ';
            if(ord.status != 'Completed' && ord.status != 'Cancelled' && ord.status != 'Returned')
                countNotReadyOrders = countNotReadyOrders + 1;
            
        }
        eve = new Schedule_Loading_Event__c();
        eve.Subject__c = 'Schedule Truck for Loading';
        eve.Number_of_Orders_Not_Ready__c = countNotReadyOrders;
            
    }
    public pageReference saveEvent(){
        eve.Start_Time__c = DateTime.valueOf(string.valueOf(startDate)+' '+string.valueOf(startTime));
        eve.Scheduled_Time_for_Truck_Loading__c = eve.Start_Time__c;
        eve.Account__c = Orders[0].AccountId;
        if(shipRecord.Vendor_Account__c != null)
        	eve.Name = 'Truck Loading for ' + shipRecord.Vendor_Account__r.Name;
        else if(shipRecord.Purchase_Order__c != null && shipRecord.Purchase_Order__r.Vendor_Account_Name__c != null)
            eve.Name = 'Truck Loading for ' + shipRecord.Purchase_Order__r.Vendor_Account_Name__r.name;
        Integer Minutes = getMinutes(eve.Total_Estimated_Time__c);
        eve.End_Time__c = eve.Start_Time__c.addMinutes(minutes);
        eve.Order_Loading_Notes__c = OrderNotes;
        eve.Order_Numbers__c = OrderNumbers;
        eve.rfq__c = recordId;
        eve.RFQ_Purchase_Order__c = shipRecord.Purchase_Order__c;
        insert eve;
        List<Order_to_Loading_Event__c> oToLs = new List<Order_to_Loading_Event__c>();
        for(Order ord : Orders){
            Order_to_Loading_Event__c oToL = new Order_to_Loading_Event__c();
            oToL.Order__c = ord.id;
            oToL.Schedule_Loading_Event__c = eve.id;
            oToL.Account__c = ord.AccountId;
            oToL.name = ord.OrderNumber + ' - ' + eve.Name;
            oToLs.add(oToL);
        }
        if(oToLs.size()>0){
            insert oToLs;
        }
        Event even = new Event();
        User u = [SELECT id FROM User WHERE UserRole.name = 'Operator' AND IsActive = true LIMIT 1];
        even.OwnerId = u.id;
        even.EndDateTime = eve.End_Time__c;
        even.StartDateTime = eve.Start_Time__c;
        even.WhatId = eve.id;
        even.Subject = eve.Subject__c;
        insert even;
        shipRecord.Schedule_Loading_Event__c = eve.Id;
        update shipRecord;
        return new PageReference('/'+ eve.Id);
    }
    public Integer getMinutes(String value){
        if(value == '15 Minutes'){
            return 15;
        } else if(value == '30 Minutes'){
            return 30;
        } else if(value == '45 Minutes'){
            return 45;
        } else if(value == '1 Hour'){
            return 60;
        } else if(value == '1 Hour 15 Minutes'){
            return 75;
        } else if(value == '1 Hour 30 Minutes'){
            return 90;
        } else if(value == '1 Hour 45 Minutes'){
            return 105;
        } else if(value == '2 Hours'){
            return 120;
        } 
        return 0;
        
    }
}