public with sharing class PackingSlipController {
    public List<String> types {get;set;}
    public List<DeliveryDocketLoaderBundles.currentOrderWrapper> wrapperOrders {get;set;}
    public Schedule_Loading_Event__c eve {get;set;}
    public List<Bundle_Line_Item__c> bundleLineItems {get; set;}
    public Set<Id> orderIds {get;set;}
    Map<Id, Order> ordersMap {get;set;}
    public String recordId {get;set;}
    public boolean purchaseOrderExist {get; set;}
    public boolean isScheduleLoadingEvent { get; set; }
    public List<Bundle__c> bundleList {get; set;}
    public Integer currentIndex {get; set;}
    public Packing_Slip__c currentPackingSlip {get; set;}
    public Attachment scheduleLoadingEventSignature { get; set; }
    public Schedule_Loading_Event__c scheduleLoadingEvent { get; set; }
    public PackingSlipController() {
        types = new List<String>();
        currentIndex = 0 ;
        recordId = apexpages.currentpage().getparameters().get('id');
        orderIds = new Set<Id>();

        isScheduleLoadingEvent = ((Id)recordId).getSObjectType() == Schedule_Loading_Event__c.getSObjectType();

        if (isScheduleLoadingEvent) {
            List<Schedule_Loading_Event__c> scheduleLoadingEvents = [SELECT Id, Signature_Name__c, (SELECT Id, CreatedDate FROM Attachments WHERE Name = 'Signature.png' LIMIT 1) FROM Schedule_Loading_Event__c WHERE Id = :recordId LIMIT 1];
            scheduleLoadingEvent = scheduleLoadingEvents.size() > 0 ? scheduleLoadingEvents[0] : null;
            scheduleLoadingEventSignature = scheduleLoadingEvent != null ? !scheduleLoadingEvent.Attachments.isEmpty() ? scheduleLoadingEvent.Attachments[0] : null : null;
        }

        List<Packing_Slip__c> packingSlip = [SELECT Order__c, Signature__c, Signature_Date__c, Signer_Name__c,Ship_or_Pick_Up_Date__c,SignatureURL__c FROM Packing_Slip__c WHERE Id =: recordId LIMIT 1];

        List<Order_to_Loading_Event__c> relatingOLE = [SELECT Order__c FROM Order_to_Loading_Event__c WHERE Schedule_Loading_Event__c =: recordId];
        
        if(!packingSlip.isEmpty()){
            Packing_Slip__c packSlip = packingSlip[0];
            currentPackingSlip = packSlip;
            
            if(packSlip.Order__c != null){
                Set<Id> orderId = new Set<Id>(); 
                orderId.add(packSlip.Order__c);
                loadFromPackingSlip(orderId);
            }
        }

        if(!relatingOLE.isEmpty()){
            Schedule_Loading_Event__c currentEvent = [SELECT Id, RFQ_Purchase_Order__c FROM Schedule_Loading_Event__c WHERE Id =: recordId];
            loadFromLoadingEvent(currentEvent, relatingOLE);
        }
    }
    public void loadFromPackingSlip(Set<Id> orderIds){
        types.add('Customer');
        purchaseOrderExist = false;
        ordersMap = new Map<Id, Order> ([SELECT id,Name,Selected__c,ShipToContact.Phone,OrderNumber,Loading_Notes__c,Signature_Name__c,Signature_Date__c,OLI_Picked_Up_Or_Delivered__c,ShipToContactId, Account.AccountNumber, Account.Name, OrderReferenceNumber,Order_Due_Date__c,valCustomerPickupWillCall__c,
                Most_Recent_Signature__c, SignatureURL__c,Logo__c, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode, (SELECT id, ownerid, Schedule_Loading_Event__c, Loader_Began_Loading__c, Loader_Finished_Loading__c, Schedule_Loading_Event__r.Tarp_Required__c  FROM Order_to_Loading_Events__r 
                WHERE Start_Time__c = TODAY AND Loader_Finished_Loading__c = null Order By Schedule_Loading_Event__r.Scheduled_Time_for_Truck_Loading__c ASC),(SELECT Id, Name, Order_No_SF__c FROM WorkOrders__r),(SELECT Id, Name, Picked_Up__c, Weight__c, Order__c, Is_Scanned__c, Finished_Bundle_Location__c, Schedule_Loading_Event__c, Selected__c, Packing_Slip__c FROM Bundles__r),(SELECT Id, Name, Selected__c, Order_Line_WO_Status__c, Line_Item_Number__c, Order_Line_Description__c, Total_Estimated_Weight__c, Qty_Ordered__c, Metroll_Loader_Initial__c, Driver_Initial__c, Schedule_Loading_Event__c, Packing_Slip__c FROM Order_Line_Items__r) FROM Order WHERE id IN: orderIds]);
        wrapperOrders = new List<DeliveryDocketLoaderBundles.currentOrderWrapper>();
        System.debug(ordersMap.values().size());
        bundleList = [SELECT Id, Name, Picked_Up__c, Weight__c, Order__c, Is_Scanned__c, Finished_Bundle_Location__c, Schedule_Loading_Event__c, Selected__c,Packing_Slip__c,(SELECT Id, Name, Quantity__c, Length_Dimensions__c, Product_Description__c, Piece_Mark__c, Order_Line_Item_Description__c FROM Bundle_Line_Items__r) FROM Bundle__c WHERE Order__c IN: ordersMap.keySet() AND Packing_Slip__c =: recordId ORDER BY Name];
        List<WorkOrder__c> workOrdersWithLineItems = new List<WorkOrder__c>();
        workOrdersWithLineItems = [SELECT Id, Order_No_SF__c, Name, Bundles__c,Finished_Material_Location__c, Status__c, Date_Order_Released__c, (SELECT Id, Name, Selected__c, Order_Line_WO_Status__c, Line_Item_Number__c, Order_Line_Description__c, Total_Estimated_Weight__c, Qty_Ordered__c, Metroll_Loader_Initial__c, Driver_Initial__c, Schedule_Loading_Event__c  FROM Order_Line_Items__r) FROM WorkOrder__c WHERE Order_No_SF__c IN: ordersMap.keySet()];
        System.debug('workOrdersWithLineItems size is ' + workOrdersWithLineItems.size());
        Map<String, WorkOrder__c> OrderToWorkOrderMap = new Map<String, WorkOrder__c>();
        for(WorkOrder__c w : workOrdersWithLineItems){
            String id = String.valueOf(w.Order_No_SF__c) + String.valueOf(w.Id);
            OrderToWorkOrderMap.put(id, w);
        }
        List<Order> orderList = ordersMap.values();
        for(Integer i = 0; i < orderList.size(); i++){
            Order ord = orderList[i];
            System.debug(ord.Most_Recent_Signature__c);
            DeliveryDocketLoaderBundles.currentOrderWrapper orderInfo = new DeliveryDocketLoaderBundles.currentOrderWrapper(ord);           
            orderInfo.workOrders = new List<DeliveryDocketLoaderBundles.workOrderWrapper>();
            orderInfo.Bundles = new List<DeliveryDocketLoaderBundles.BundleWrapper>();
            for(Bundle__c b : bundleList){
                if(b.Order__c == ord.Id){
                    System.debug('size of bundles is ' + ord.Bundles__r.Size());
                    if(b.Packing_Slip__c == recordId){
                        System.debug('this is apart of the schedule loading event');
                        DeliveryDocketLoaderBundles.BundleWrapper wrappedBundle = new DeliveryDocketLoaderBundles.BundleWrapper(b);
                        orderInfo.Bundles.add(wrappedBundle);
                    }
                }
            }    
            System.debug('current orderInfo is ' + orderInfo);
            orderInfo.isLastOrder = (i == orderList.size() - 1);
            wrapperOrders.add(orderInfo);
        }
    }    

    public void loadFromLoadingEvent(Schedule_Loading_Event__c currentEvent, List<Order_to_Loading_Event__c> relatingOLE){
        for(Order_to_Loading_Event__c OLE : relatingOLE){
            orderIds.add(OLE.Order__c);
        }
        //If the Purchase Order exist then we set the boolean and change the types
        if(currentEvent.RFQ_Purchase_Order__c != null){
            types.add('Driver');
            types.add('Customer');
            types.add('Metroll');
            purchaseOrderExist = true;
        }else{
            types.add('Driver');
            types.add('Metroll');
            purchaseOrderExist = false;
        }
        ordersMap = new Map<Id, Order> ([SELECT id,Name,Selected__c,OrderNumber,Loading_Notes__c,ShipToContact.Phone,Signature_Name__c,Signature_Date__c,OLI_Picked_Up_Or_Delivered__c,ShipToContactId, Account.AccountNumber, Account.Name, OrderReferenceNumber,Order_Due_Date__c,valCustomerPickupWillCall__c,
                Most_Recent_Signature__c, SignatureURL__c,Logo__c, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode, (SELECT id, ownerid, Schedule_Loading_Event__c, Loader_Began_Loading__c, Loader_Finished_Loading__c, Schedule_Loading_Event__r.Tarp_Required__c  FROM Order_to_Loading_Events__r 
                WHERE Start_Time__c = TODAY AND Loader_Finished_Loading__c = null Order By Schedule_Loading_Event__r.Scheduled_Time_for_Truck_Loading__c ASC),(SELECT Id, Name, Order_No_SF__c FROM WorkOrders__r),(SELECT Id, Name, Picked_Up__c, Weight__c, Order__c, Is_Scanned__c, Finished_Bundle_Location__c, Schedule_Loading_Event__c, Selected__c, Packing_Slip__c FROM Bundles__r),(SELECT Id, Name, Selected__c, Order_Line_WO_Status__c, Line_Item_Number__c, Order_Line_Description__c, Total_Estimated_Weight__c, Qty_Ordered__c, Metroll_Loader_Initial__c, Driver_Initial__c, Schedule_Loading_Event__c FROM Order_Line_Items__r) FROM Order WHERE id IN: orderIds]);
        wrapperOrders = new List<DeliveryDocketLoaderBundles.currentOrderWrapper>();
        System.debug(ordersMap.values().size());
        bundleList = [SELECT Id, Name, Picked_Up__c, Weight__c, Order__c, Is_Scanned__c, Finished_Bundle_Location__c, Schedule_Loading_Event__c, Selected__c, Packing_Slip__c,(SELECT Id, Name, Quantity__c, Length_Dimensions__c, Product_Description__c, Piece_Mark__c, Order_Line_Item_Description__c FROM Bundle_Line_Items__r) FROM Bundle__c WHERE Order__c IN: ordersMap.keySet() AND Schedule_Loading_Event__c =: recordId ORDER BY Name];
        List<WorkOrder__c> workOrdersWithLineItems = new List<WorkOrder__c>();
        workOrdersWithLineItems = [SELECT Id, Order_No_SF__c, Name, Bundles__c,Finished_Material_Location__c, Status__c, Date_Order_Released__c, (SELECT Id, Name, Selected__c, Order_Line_WO_Status__c, Line_Item_Number__c, Order_Line_Description__c, Total_Estimated_Weight__c, Qty_Ordered__c, Metroll_Loader_Initial__c, Driver_Initial__c, Schedule_Loading_Event__c  FROM Order_Line_Items__r) FROM WorkOrder__c WHERE Order_No_SF__c IN: ordersMap.keySet()];
        System.debug('workOrdersWithLineItems size is ' + workOrdersWithLineItems.size());
        Map<String, WorkOrder__c> OrderToWorkOrderMap = new Map<String, WorkOrder__c>();
        for(WorkOrder__c w : workOrdersWithLineItems){
            String id = String.valueOf(w.Order_No_SF__c) + String.valueOf(w.Id);
            OrderToWorkOrderMap.put(id, w);
        }
        List<Order> orderList = ordersMap.values();
        for(Integer i = 0; i < orderList.size(); i++){
            Order ord = orderList[i];
            System.debug(ord.Most_Recent_Signature__c);
            DeliveryDocketLoaderBundles.currentOrderWrapper orderInfo = new DeliveryDocketLoaderBundles.currentOrderWrapper(ord);           
            orderInfo.workOrders = new List<DeliveryDocketLoaderBundles.workOrderWrapper>();
            orderInfo.Bundles = new List<DeliveryDocketLoaderBundles.BundleWrapper>();
            for(Bundle__c b : bundleList){
                if(b.Order__c == ord.Id){
                    System.debug('size of bundles is ' + ord.Bundles__r.Size());
                    if(b.Schedule_Loading_Event__c == recordId){
                        System.debug('this is apart of the schedule loading event');
                        DeliveryDocketLoaderBundles.BundleWrapper wrappedBundle = new DeliveryDocketLoaderBundles.BundleWrapper(b);
                        orderInfo.Bundles.add(wrappedBundle);
                    }
                }
            }    
            System.debug('current orderInfo is ' + orderInfo);
            orderInfo.isLastOrder = (i == orderList.size() - 1);
            wrapperOrders.add(orderInfo);
        }
    }
}