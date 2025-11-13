public without sharing class OrderTriggerHandler {       	    
    
    public static Boolean runOnceTrigger = false;
    public static Boolean updateAccountTrigger = false;
    public static Id qtyRecordType = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
    public static Date monday = Date.newInstance(1900, 1, 1);
    public static void bInsert(List<Order> newOrderList){
        Set<Id> accountIdSet = new Set<Id>();
        for(Order o: newOrderList){
            accountIdSet.add(o.AccountId);
        }
        Map<Id,Account> acctMap = new Map<Id,Account>([SELECT id, Account_Credit_Available__c,Default_Bill_To_Contact__c,Default_Bill_to_CC_Emails__c,Overdue_Invoices__c,Grace_Period__c, Order_Release_Status__c,
        (SELECT id, aging__c, Invoice_Balance_Remaining__c
        FROM Invoices__r)
        FROM Account
        WHERE id IN :accountIdSet]);
        List<Account> accountsToUpdate = new List<Account>();
        for(Order o: newOrderList){
            if(o.accountId != NULL && acctMap.get(o.AccountId) != null){
                o.BillToContactId = acctMap.get(o.AccountId).Default_Bill_To_Contact__c;
                o.Bill_To_CC_Emails__c = acctMap.get(o.AccountId).Default_Bill_to_CC_Emails__c;
                boolean credithold = false;
                credithold = checkAccountStanding(acctMap.get(o.AccountId));
                if(o.Portal_Order__c && o.Portal_Accepted__c != true){ o.Status = 'In Creation';
                } else if(credithold){  o.Status = 'Credit Hold';
                    if(!acctMap.get(o.AccountId).Overdue_Invoices__c){account accountToUpdate = acctMap.get(o.AccountId);accountToUpdate.Overdue_Invoices__c = true;accountToUpdate.Order_Release_Status__c = 'On hold – Do Not Release The Order';accountsToUpdate.add(accountToUpdate);
                    }
                } else {
                    if(o.Status == 'In Creation' || (o.Portal_Order__c && o.Portal_Accepted__c != true)){
                        o.Status = 'In Creation';
                    }
                    else{
                        o.Status = 'Created';
                    }
                    if(acctMap.get(o.AccountId).Overdue_Invoices__c){
                        account accountToUpdate = acctMap.get(o.AccountId);accountToUpdate.Overdue_Invoices__c = false;accountToUpdate.Order_Release_Status__c = 'Good Credit Standing';accountsToUpdate.add(accountToUpdate);
                    }
                }
            }
            if(o.Override_Due_Date__c != null && o.Override_Due_Date__c != o.Order_Due_Date__c){
                o.Order_Due_Date__c = o.Override_Due_Date__c;
            }
            if(!o.Override_Ship_To_Date__c){
                if(o.valCustomerPickupWillCall__c){
                    o.Ship_or_Pick_Up_Date__c = o.Order_Due_Date__c;
                } else {
                    o.Ship_or_Pick_Up_Date__c = o.Order_Due_Date__c != null ? o.Order_Due_Date__c.addDays(-1) : null;
                }
            }

        }
        if(accountsToUpdate.size()>0 && !updateAccountTrigger){
            runOnceTrigger = true;updateAccountTrigger = true;
            AccountTriggerHandler.runOnce = true;
            update accountsToUpdate;
        }
        setWillCallAddress(newOrderList, null);
    }
    
    public static void bUpdateSetStatus(List<Order> newOrderList,Map<Id,Order> oldOrderMap){
        Id profileId = userinfo.getProfileId();
		String profileName = QueryHelper.getProfileById(profileId).Name;
        Set<Id> accountIdSet = new Set<Id>();
        if(profileName != 'System Administrator'){
            Map<id,Order> orderMapWorkOrders = new Map<Id,Order>([SELECT id,(Select id FROM WorkOrders__r) FROM Order WHERE id IN: newOrderList]);
            for(Order o: newOrderList){
                accountIdSet.add(o.AccountId);
            }
            Map<Id,Account> acctMap = new Map<Id,Account>([SELECT id, Account_Credit_Available__c,Overdue_Invoices__c,Grace_Period__c, Order_Release_Status__c,
            (SELECT id, aging__c, Invoice_Balance_Remaining__c
            FROM Invoices__r)
            FROM Account
            WHERE id IN :accountIdSet]);
            for(Order o: newOrderList){
                boolean credithold = checkAccountStanding(acctMap.get(o.AccountId));
                if(o.Portal_Order__c && o.Is_Order_Approved__c != true && o.status != 'Completed' && o.status != 'Cancelled' && o.Status != 'Picked Up / Delivered' && o.status != 'Returned'){ 
                    o.Status = 'In Creation';
                } else if(credithold && !o.Order_in_Override_Credit__c && o.status != 'Completed' && o.status != 'Cancelled' && o.Status != 'Picked Up / Delivered' && o.status != 'Returned'){
                    o.Status = 'Credit Hold';
                }else if(o.status == 'Completed' || o.status == 'Cancelled' || o.status == 'Returned' || o.Status == 'Picked Up / Delivered' || o.Status == 'Partially Picked Up'){
                    // Let the order get completed, cancelled, or returned or Picked Up / Delivered                  
                }else if(o.Order_in_Override_Credit__c){
                    if(o.status == 'Credit Hold'){
                        o.Status = 'Created';
                        if(orderMapWorkOrders.get(o.Id) != null && orderMapWorkOrders.get(o.Id).workOrders__r.size()>0){  
                            o.Status = 'In Progress';
                        }
                    }
                    
                }else {
                    if(o.Status == 'In Creation' && o.Is_Order_Approved__c != true){
                        o.Status = 'In Creation';
                    }
                    else{
                        o.Status = 'Created';
                    }
                    if(orderMapWorkOrders.get(o.Id).workOrders__r.size()>0 && o.status != 'Completed' && o.status != 'Cancelled' && o.Status != 'Picked Up / Delivered' && o.status != 'Returned' && o.status != 'Partially Picked Up'){   
                        o.Status = 'In Progress';
                    }
                }
            }
        }
    }
    
    public static void bUpdate(List<Order> newOrderList,Map<Id,Order> oldOrderMap){
        system.debug('in bupdate');
        Date ThisWeek = System.today().toStartOfWeek();

        set<Date> Dates= new set<Date>();
        for(Order o: newOrderList){
            Dates.add(o.Ship_or_Pick_Up_Date__c);
        }
        List<Order> OrderToCompareList = new List<Order>();
        // add status in where clause to filter records
        // and shift pickup date not is past
        // Collect date of newOrderList and add in where clause 
        // Exclude records to update
        OrderToCompareList = [SELECT Id,Ship_or_Pick_Up_Date__c,Pick_Up_Time__c,Pickup_End_Time__c
        FROM Order
        WHERE Status NOT IN ('Completed')
        AND Ship_or_Pick_Up_Date__c >: System.today()
        AND Ship_or_Pick_Up_Date__c IN :Dates
        AND ID NOT IN :newOrderList];
        Map<Date,List<Order>> existingOrdersByDateMap = populateExistingOrdersByDateMap(OrderToCompareList);
        for(Order o: newOrderList){
            // Order Due Date - logic to update if lead time is different
            if ((o.Release_Order_into_Production__c == true && o.Release_Order_into_Production__c != oldOrderMap.get(o.id).Release_Order_into_Production__c)||
                    (o.Datetime_Order_Released__c != null && o.Datetime_Order_Released__c != oldOrderMap.get(o.id).Datetime_Order_Released__c)||
                    ((o.Portal_Accepted__c == true && o.Portal_Accepted__c != oldOrderMap.get(o.id).Portal_Accepted__c) && o.Portal_Order__c == true )) {

                integer noDays = 10;
                if (o.Lead_Time_In_Days__c != null && o.Lead_Time_In_Days__c != 0) {
                    noDays = (Integer)o.Lead_Time_In_Days__c;
                }

                Date monday = Date.newInstance(1900, 1, 1);
                    o.Order_Due_Date__c = Date.today();
                    /*if(noDays != null && noDays != 0){
                        System.debug('Before '+o.Order_Due_Date__c);
                        o.Order_Due_Date__c = o.Order_Due_Date__c.addDays(noDays);
                        System.debug('Before Weekend check '+o.Order_Due_Date__c);
                        System.debug('Saturday check ' + (Math.mod(monday.daysBetween(o.Order_Due_Date__c), 7) == 5));
                        System.debug('Sunday check ' + (Math.mod(monday.daysBetween(o.Order_Due_Date__c), 7) == 6));
                        if((Math.mod(monday.daysBetween(o.Order_Due_Date__c), 7) == 5)){
                            o.Order_Due_Date__c = o.Order_Due_Date__c.addDays(-1);
                        }
                        if((Math.mod(monday.daysBetween(o.Order_Due_Date__c), 7) == 6)){
                            o.Order_Due_Date__c = o.Order_Due_Date__c.addDays(1);
                        }
                        System.debug('After Weekend check '+o.Order_Due_Date__c);
                        
                    }*/
                    if(noDays != null && noDays != 0){
                        while (noDays > 0) {
                            o.Order_Due_Date__c = o.Order_Due_Date__c.addDays(1);
                            boolean isWeekend = (Math.mod(monday.daysBetween(o.Order_Due_Date__c), 7) == 5) || 
                                (Math.mod(monday.daysBetween(o.Order_Due_Date__c), 7) == 6);
                            
                            if (!isWeekend) {
                                noDays--;
                            }
                        }
                    }
                    
                    if (o.Freight_Type__c == 'Freight - Route Truck') {
                    // Push to Friday
                    while (Math.mod(monday.daysBetween(o.Order_Due_Date__c), 7) != 4) {
                        o.Order_Due_Date__c = o.Order_Due_Date__c.addDays(1);
                    }
                }
            }
            if(!o.Override_Ship_To_Date__c && o.Order_Due_Date__c != null){
                if(o.valCustomerPickupWillCall__c){
                    o.Ship_or_Pick_Up_Date__c = o.Order_Due_Date__c;
                } else {
                    if(Math.mod(monday.daysBetween(o.Order_Due_Date__c ), 7) == 0){
                        o.Ship_or_Pick_Up_Date__c = o.Order_Due_Date__c - 3;
                    }else{
                        o.Ship_or_Pick_Up_Date__c = o.Order_Due_Date__c - 1;
                    }
                }
                /*if(o.valCustomerPickupWillCall__c ){
                    //o.Ship_or_Pick_Up_Date__c = o.Order_Due_Date__c;
                } else {
                    //if(o.Order_Due_Date__c != null )	o.Ship_or_Pick_Up_Date__c = o.Order_Due_Date__c.addDays(-1);
                }

                if(o.Invoice_Status__c == 'Partial Invoiced' &&  o.Ship_or_Pick_Up_Date__c < ThisWeek ){
                    // o.Ship_or_Pick_Up_Date__c = System.today().addDays(7);
                } else if(o.Status != 'Completed' && o.status != 'Cancelled' && o.status != 'Returned' && o.Status != 'Picked Up / Delivered' && o.Ship_or_Pick_Up_Date__c < ThisWeek ){
                    // o.Ship_or_Pick_Up_Date__c = System.today().addDays(7);                
                }*/
            }
            if(o.Order_Contact__c == null && o.ShipToContactId != null){
                o.Order_Contact__c = o.ShipToContactId;
            }
            if(o.ShipToContactId == null && o.Order_Contact__c != null){  o.ShipToContactId = o.Order_Contact__c;
            }
            // Add End Time for pickup
            if(o.Total_Order_Line_Item__c != null && o.Total_Order_Line_Item__c != 0 &&
                    (o.Ship_or_Pick_Up_Date__c != oldOrderMap.get(o.Id).Ship_or_Pick_Up_Date__c || o.Pick_Up_Time__c != oldOrderMap.get(o.Id).Pick_Up_Time__c)){
                system.debug(' Filtered in Date time change ::');
                Integer totalOrderLineItemMinutes = 0;
                Integer modValue = math.mod(Integer.valueOf(o.Total_Order_Line_Item__c), 10);

                if( modValue == 0){
                    totalOrderLineItemMinutes = (Integer.valueOf(o.Total_Order_Line_Item__c) + 10);
                    system.debug('totalOrderLineItemMinutes ::'+totalOrderLineItemMinutes);
                    if(o.Pick_Up_Time__c!=null){
                        Time pickUpTime = o.Pick_Up_Time__c;
                        o.Pickup_End_Time__c = pickUpTime.addMinutes(totalOrderLineItemMinutes +10);
                    }
                }
                else{
                    totalOrderLineItemMinutes = (Integer.valueOf(o.Total_Order_Line_Item__c + (10 - (modValue))));
                    system.debug('totalOrderLineItemMinutes ::'+totalOrderLineItemMinutes);
                    if(o.Pick_Up_Time__c!=null){
                        Time pickUpTime = o.Pick_Up_Time__c;
                        o.Pickup_End_Time__c = pickUpTime.addMinutes(totalOrderLineItemMinutes +10);
                    }
                }
            }
            
            //Set Order Approve Date upon Approval
            if((o.Order_Approved__c == true && oldOrderMap.get(o.id).Order_Approved__c != true) || (o.Portal_Accepted__c == true && oldOrderMap.get(o.id).Portal_Accepted__c != true)){
                o.Order_Approve_Date__c = Date.today();
            }        
            //Set Order Projected Due Date
            if(o.Lead_Time_In_Days__c != null){
                if(o.Order_Approve_Date__c != null){
                    System.debug('Preparing to set the order projected due date.');                    
    
                    // Set the start date to the Order_Approve_Date__c field, at the start of the day
                    Datetime startDate = Datetime.newInstance(o.Order_Approve_Date__c.year(), o.Order_Approve_Date__c.month(), o.Order_Approve_Date__c.day(), 0, 0, 0);
                    // Add the number of business days to the start date, excluding the current day
                    Integer leadTime = (Integer)o.Lead_Time_In_Days__c;
                    Datetime dueDate = BusinessHours.add(BusinessHoursHelper.customerPickupBusinessHours.Id, startDate.addDays(1), (leadTime) * 8 * 60 * 60 * 1000L);
                    // Loop through the resulting dates until we find one that is not a weekend day
                    while (dueDate.format('E') == 'Sat' || dueDate.format('E') == 'Sun') {
                        dueDate = BusinessHours.add(BusinessHoursHelper.customerPickupBusinessHours.Id, dueDate, 1 * 8 * 60 * 60 * 1000L);
                    }
                    // Set the Order_Projected_Due_Date__c field to the resulting due date
                    o.Order_Projected_Due_Date__c = dueDate.date();
                }else{
                    System.debug('Preparing to set the order projected due date. No Approve Date Found');

                    DateTime todaysDate = DateTime.now();
                    // Set the start date to the Order_Approve_Date__c field, at the start of the day
                    Datetime startDate = Datetime.newInstance(todaysDate.year(), todaysDate.month(), todaysDate.day(), 0, 0, 0);
                    // Add the number of business days to the start date, excluding the current day
                    Integer leadTime = (Integer)o.Lead_Time_In_Days__c;
                    Datetime dueDate = BusinessHours.add(BusinessHoursHelper.customerPickupBusinessHours.Id, startDate.addDays(1), (leadTime) * 8 * 60 * 60 * 1000L);
                    // Loop through the resulting dates until we find one that is not a weekend day
                    while (dueDate.format('E') == 'Sat' || dueDate.format('E') == 'Sun') {
                        dueDate = BusinessHours.add(BusinessHoursHelper.customerPickupBusinessHours.Id, dueDate, 1 * 8 * 60 * 60 * 1000L);
                    }
                    o.Order_Projected_Due_Date__c = dueDate.date();
                }
            }
            if(o.Net_Amt_Remaining_to_be_Invoiced__c < 0.02 && o.Invoice_Status__c != 'Paid in Full' && o.Total_Amt_Invoiced__c > 0){
                if(o.Total_Invoices_Balance_Remaining__c < 0.02){
                    o.Invoice_Status__c = 'Paid in Full';
                } else {
                	o.Invoice_Status__c = 'Fully Invoiced';
                }
            }
            
        }
        if(!runOnceTrigger){
            Set<Id> accountIdSet = new Set<Id>();
            for(Order o: newOrderList){
                accountIdSet.add(o.AccountId);
            }
            Map<Id,Account> acctMap = new Map<Id,Account>([SELECT id, Account_Credit_Available__c,Overdue_Invoices__c,Grace_Period__c, Order_Release_Status__c,
            (SELECT id, aging__c, Invoice_Balance_Remaining__c
            FROM Invoices__r)
            FROM Account
            WHERE id IN :accountIdSet]);
            Map<id,Order> orderMapWorkOrders = new Map<Id,Order>([SELECT id,(Select id FROM WorkOrders__r) FROM Order WHERE id IN: newOrderList]);
            List<Account> accountsToUpdate = new List<Account>();

            for(Order o: newOrderList){
                boolean credithold = false;
                if(o.accountId != NULL && acctMap.get(o.AccountId) != null){
                    credithold = checkAccountStanding(acctMap.get(o.AccountId));
                    if(o.Portal_Order__c && o.Is_Order_Approved__c != true && o.status != 'Completed' && o.status != 'Cancelled' && o.Status != 'Picked Up / Delivered' && o.status != 'Returned'){ o.Status = 'In Creation';
                    } else if(credithold && !o.Order_in_Override_Credit__c && o.status != 'Completed' && o.status != 'Cancelled' && o.Status != 'Picked Up / Delivered' && o.status != 'Returned'){
                        o.Status = 'Credit Hold';
                        if(!acctMap.get(o.AccountId).Overdue_Invoices__c){
                            account accountToUpdate = acctMap.get(o.AccountId); accountToUpdate.Overdue_Invoices__c = true;
                            accountToUpdate.Order_Release_Status__c = 'On hold – Do Not Release The Order';
                            accountsToUpdate.add(accountToUpdate);
                        }
                    }else if(o.status == 'Completed' || o.status == 'Cancelled' || o.status == 'Returned' || o.Status == 'Picked Up / Delivered' || o.Status == 'Partially Picked Up'){
                        // Let the order get completed, cancelled, or returned or Picked Up / Delivered                  
                    }else if(o.Order_in_Override_Credit__c){
                        if(o.status == 'Credit Hold'){
                            o.Status = 'Created';
                            System.debug(orderMapWorkOrders.get(o.Id).workOrders__r);
                            if(orderMapWorkOrders.get(o.Id) != null && orderMapWorkOrders.get(o.Id).workOrders__r.size()>0){  o.Status = 'In Progress';
                            }
                        }

                    }else {
                        if(o.Status == 'In Creation' && o.Is_Order_Approved__c != true){
                            o.Status = 'In Creation';
                        }
                        else{
                            o.Status = 'Created';
                        }
                        System.debug(orderMapWorkOrders.get(o.Id).workOrders__r);
                        if(orderMapWorkOrders.get(o.Id).workOrders__r.size()>0){   o.Status = 'In Progress';
                        }
                        if(acctMap.get(o.AccountId).Overdue_Invoices__c){
                            account accountToUpdate = acctMap.get(o.AccountId);accountToUpdate.Overdue_Invoices__c = false;
                            accountToUpdate.Order_Release_Status__c = 'Good Credit Standing'; accountsToUpdate.add(accountToUpdate);
                        }
                    }
                }
                if(o.Override_Due_Date__c != null) {
                    if(o.Override_Due_Date__c != o.Order_Due_Date__c){
                        o.Order_Due_Date__c = o.Override_Due_Date__c;
                    }
                    if(o.Override_Due_Date__c != o.Ship_or_Pick_Up_Date__c){
                        o.Ship_or_Pick_Up_Date__c = o.Override_Due_Date__c;
                    }
                }
            }
            if(accountsToUpdate.size()>0 && !updateAccountTrigger){  runOnceTrigger = true;  update accountsToUpdate;
            }
        }
        populateShipOrPickupDate(newOrderList, oldOrderMap);
        setWillCallAddress(newOrderList, oldOrderMap);
        throwErrorForAddress(newOrderList, oldOrderMap);
    }

    public static Map<Date, List<Order>> populateExistingOrdersByDateMap(List<Order> orderList){
        Map<Date, List<Order>> existingOrdersByDateMap = new Map<Date, List<Order>>();
        if(!orderList.isEmpty()){

            for (Order orderRecord : orderList) {
                if (!existingOrdersByDateMap.containsKey(orderRecord.Ship_or_Pick_Up_Date__c)) {
                    existingOrdersByDateMap.put(orderRecord.Ship_or_Pick_Up_Date__c, new List<Order>());
                }
                existingOrdersByDateMap.get(orderRecord.Ship_or_Pick_Up_Date__c).add(orderRecord);
            }
        }
        return existingOrdersByDateMap;
    }


    public static void aUpdate(List<Order> newOrderList, Map<Id, Order> oldOrderMap) {
        Set<Id> orderIds = oldOrderMap.keySet();
        Map<Id, Order> ordersForTotalAmountRollup = new Map<Id, Order>();
        List<Order> ordersForFee = new List<Order>();
        Map<Id, Order> cancelledOrderMap = new Map<Id, Order>();
        for(Order o : newOrderList){
            //End of process before invoice is created. Move out of after update, and make it own method and called it out in trigger after the others run. ****Checkbox on Order, called Order Approved, key off of that.
            if(o.Override_Due_Date__c != oldOrderMap.get(o.Id).Override_Due_Date__c){
                System.debug('Order has been approved');
                ordersForFee.add(o);
            }
            System.debug('Order Status ' + o.Status);
            if(o.Status == 'Picked Up / Delivered' || test.isRunningTest()){
                ordersForTotalAmountRollup.put(o.Id, o);
            }
            if(o.Status == 'Cancelled' && oldOrderMap.get(o.Id).Status != 'Cancelled'){
                cancelledOrderMap.put(o.Id, o);
            }
        }
        SendOrderEmail(newOrderList, oldOrderMap);
        RollupToLoadingEvent(newOrderList,oldOrderMap);
        CreateApprovalRecords(newOrderList,oldOrderMap);
        UpdateDueDateWO(newOrderList,oldOrderMap);
        orderTotalAmountUpdate(ordersForTotalAmountRollup);
        if(!cancelledOrderMap.isEmpty()){
            cancelRelatingRecords(cancelledOrderMap);
        }
        if(ordersForFee.size() > 0 && runOnceTrigger == false){
            runOnceTrigger = true;
            List<Order_Line_Item__c> existingExpeditedFees = [SELECT Id, ProductID__r.Name, Order__c, Work_Order_Number__c, Invoiced__c  FROM Order_Line_Item__c WHERE Order__c IN: orderIds AND ProductId__r.Name = 'EXPEDITE FEE'];
            Map<Id, Order_Line_Item__c> orderIdToOLIMap = new Map<Id, Order_Line_Item__c>();
            if(existingExpeditedFees.size() > 0){
                for(Order_Line_Item__c fee : existingExpeditedFees){
                    orderIdToOLIMap.put(fee.Order__c, fee);
                }
            }
            ExpeditedFeeCheck(ordersForFee, oldOrderMap, orderIdToOLIMap);
        }
        // SendOrderAcknowledgementEmail(newOrderList, oldOrderMap);
    }


    private static void populateShipOrPickupDate(List<Order> newOrders, Map<Id, Order> oldOrders) {
        List<Order> ordersToProcess = new List<Order>();
        for (Order order : newOrders) {
            Order oldOrder = oldOrders.get(order.Id);

            if (order.Delivery_Area__c == oldOrder.Delivery_Area__c) { continue; }

            Boolean isOrderApproved = order.Order_Approved__c || order.Portal_Accepted__c;
            if (isOrderApproved == false) { continue; }

            ordersToProcess.add(order);
        }

        if (ordersToProcess.isEmpty()) { return; }
        
        List<Delivery_Area_Weekday_Mapping__mdt> mappings = Delivery_Area_Weekday_Mapping__mdt.getAll().values();
        for (Order order : ordersToProcess) {
            String weekday;
            for (Delivery_Area_Weekday_Mapping__mdt mapping : mappings) {
                if (order.Delivery_Area__c != mapping.Delivery_Area__c) { continue; }
                weekday = mapping.Weekday__c;
                break;
            }

            if (weekday == null) { continue; }

            Integer leadTime = order.Lead_Time_In_Days__c == null ? 0 : (Integer) order.Lead_Time_In_Days__c;
            Date shipOrPickupDate = DateUtil.getNextWeekday(order.EffectiveDate + leadTime, weekday);

            order.Ship_or_Pick_Up_Date__c = shipOrPickupDate;
        }
    }
    //Checks Due Dates, If there is no expedited fee it will create one, otherwise mark for deletion.
    public static void ExpeditedFeeCheck(List<Order> newOrders, Map<Id, Order> oldOrders, Map<Id, Order_Line_Item__c> orderIdToOLIMap){
        System.debug('ExpeditedFeeCheck called');
        list<Order_Line_Item__c> expeditedFees = new List<Order_Line_Item__c>();
        Set<Id> orderIds = oldOrders.keySet();
        List<Task> newTaskList = new List<Task>();
        List<Order_Line_Item__c> deleteFeeList = new List<Order_Line_Item__c>();
        String reviewer = System.Label.Expedited_Fee_Review_User;
        String expeditedFeeProductId = System.Label.Expedited_Fee_Product_Id;
        String expeditedFeeMaterialId = System.Label.Expedited_Fee_Material_Id;
        if(test.isRunningTest()){
            Product2 expeditedFeeProduct = [SELECT Id FROM Product2 WHERE Name =: 'EXPEDITE FEE' LIMIT 1];
            Material__c expeditedFeeMaterial = [SELECT Id FROM Material__c WHERE Name =: 'EXPEDITE FEE' LIMIT 1];
            expeditedFeeProductId = expeditedFeeProduct.Id;
            expeditedFeeMaterialId = expeditedFeeMaterial.Id;
        }
        runOnceTrigger = true;
        User reviewUser = [SELECT Id, Name FROM USER WHERE Name =: reviewer LIMIT 1];
        System.debug(reviewUser);
        if(expeditedFeeProductId != null && expeditedFeeMaterialId != null){
            for(Order o : newOrders){
                /*System.debug('Projected due date is ' + o.Order_Projected_Due_Date__c);
                System.debug('Order_Due_Date__c is ' + o.Order_Due_Date__c);
                System.debug('orderIdToOLIMap is ' + orderIdToOLIMap);*/
                if(o.Order_Projected_Due_Date__c != null && o.Order_Projected_Due_Date__c > o.Order_Due_Date__c && !orderIdToOLIMap.containsKey(o.Id)){
                    System.debug('We will make a new fee');
                    Order_Line_Item__c expeditedFee = new Order_Line_Item__c();
                    expeditedFee.Order__c = o.Id;
                    expeditedFee.ProductID__c = expeditedFeeProductId;
                    expeditedFee.Order_Line_WO_Status__c = 'Not Applicable';
                    expeditedFee.Qty_Ordered__c = 2;
                    expeditedFee.Order_Line_Description__c = 'Expedite Fee ($35/hr)';
                    expeditedFee.Tax_Exempt__c = true;
                    expeditedFee.Outsourced_Product__c = true;
                    expeditedFee.Create_PO__c = true;
                    expeditedFee.Sales_Price__c = 35;
                    expeditedFee.valMaterialID__c = expeditedFeeMaterialId;
                    expeditedFee.valueProductBaseCost__c = 35;
                    expeditedFee.RecordTypeId = qtyRecordType;
                    expeditedFees.add(expeditedFee);
                }else if(orderIdToOLIMap.size() > 0){
                    System.debug('A fee already exist');
                    if(orderIdToOLIMap.containsKey(o.Id) && (reviewUser != null || test.isRunningTest())){
                        Order_Line_Item__c currentFee = orderIdToOLIMap.get(o.Id);
                        if(currentFee.Invoiced__c == true || currentFee.Work_Order_Number__c != null ){
                            Task deleteTask = new Task();
                            deleteTask.WhatId = currentFee.Id;
                            deleteTask.Subject = 'Review Fee';
                            deleteTask.Description = 'Automation has ruled that this Expedited Fee needs to be reviewed for deletion due to it being invoiced. Please Review.';
                            if(test.isRunningTest()){
                                deleteTask.OwnerId  = null; 
                            }else{
                                deleteTask.OwnerId = reviewUser.Id;
                            }
                            newTaskList.add(deleteTask);
                        }else{
                            deleteFeeList.add(currentFee);
                        }
                    }
                }
            }
        }
        if(expeditedFees.size() > 0){
            insert expeditedFees;
        }
        if(deleteFeeList.size() > 0){
            System.debug('deleteFeeList from the Order is ' + deleteFeeList);
            delete deleteFeeList;
        }
        if(newTaskList.size() > 0){
            insert newTaskList;
        }
        
    }
    //This method Updates the Total Amounts to the Contact on the Order as a Roll Up summary field
    public static void orderTotalAmountUpdate(Map<Id, Order> newMap){
        if (newMap == null || newMap.values().isEmpty()) {return;}
        Set<Id> contactIds = new Set<Id>();

        for(Order ord : newMap.values()){
            contactIds.add(ord.Order_Contact__c);
        }

        Map<Id, Contact> contactsToUpdate = new Map<Id, Contact>([SELECT id, Total_Amount__c FROM Contact WHERE Id IN :contactIds]);

        for (AggregateResult result: [SELECT Order_Contact__c, SUM(Total_Amt_Invoiced__c) sum FROM Order WHERE Order_Due_Date__c = LAST_N_DAYS:365 AND Order_Contact__c IN :contactIds GROUP BY Order_Contact__c]) {
            Id contactId = (Id) result.get('Order_Contact__c');
            Decimal sum = (Decimal) result.get('sum');
            Contact con = contactsToUpdate.get(contactId);
            if(con != null){
                con.Total_Amount__c = sum;
            }
        }
        if(!contactsToUpdate.isEmpty()){
            update contactsToUpdate.values();   
        }
        
    }

    public static void UpdateDueDateWO(List<Order> newOrders, Map<Id, Order> oldOrders) {
        List<Order> orders = new List<Order>();
        List<Order> orders2 = new List<Order>();
        for (Order theOrder : newOrders) {
            if ((oldOrders == null && theOrder.Override_Due_Date__c != null) ||
                    (oldOrders != null && theOrder.Override_Due_Date__c != oldOrders.get(theOrder.id).Override_Due_Date__c)) {
                orders.add(theOrder);
            }
        }
        if (orders.size() > 0) {
            List<WorkOrder__c> wos = [
                    SELECT id, Order_No_SF__c, Order_No_SF__r.Override_Due_Date__c, Work_Order_Due_Date__c
                    from WorkOrder__c
                    where Order_No_SF__c in :orders AND
                    Status__c != 'Completed' and Status__c != 'Cancelled'
            ];
            date d = date.newInstance(1900,1,7);
            for (WorkOrder__c wo : wos) {
                Date overrideDate = wo.Order_No_SF__r.Override_Due_Date__c.addDays(-2);
                integer dayOfWeek = Math.abs(math.mod(overrideDate.daysBetween(d),7));
                if (dayOfWeek == 6) {  overrideDate = overrideDate.addDays(-1);
                } else if (dayOfWeek == 7 || dayofWeek ==0) {  overrideDate = overrideDate.addDays(1);
                }
                wo.Work_Order_Due_Date__c = overrideDate;
            }
            if(wos.size()>0){
                update wos;
            }
        }
    }

    public static void CreateApprovalRecords(List<Order> newOrderList, Map<Id, Order> oldOrderMap) {
        List<Order_Approval__c> createRecords = new List<Order_Approval__c>();
        for(Order o :newOrderList){
            if((oldOrderMap == null && o.Order_Approved__c) || (oldOrderMap != null && o.Order_Approved__c != oldOrderMap.get(o.id).Order_Approved__c)){
                Order_Approval__c newRecord = new Order_Approval__c();
                newRecord.Order__c = o.id;  newRecord.User__c = Userinfo.getUserId();
                newRecord.Approval_Set_To_True__c = o.Order_Approved__c; createRecords.add(newRecord);
            }
            if((oldOrderMap == null && o.Portal_Accepted__c) || (oldOrderMap != null && o.Portal_Accepted__c != oldOrderMap.get(o.id).Portal_Accepted__c)){
                Order_Approval__c newRecord = new Order_Approval__c();
                newRecord.Order__c = o.id; newRecord.User__c = Userinfo.getUserId();
                newRecord.Approval_Set_To_True__c = o.Portal_Accepted__c; createRecords.add(newRecord);
            }
        }
        if(createRecords.size()>0)   insert createRecords;

    }
    public static void RollupToLoadingEvent(List<Order> newOrderList, Map<Id, Order> oldOrderMap) {
        Set<Id> loadingEventIds = new Set<Id>();
        Set<Id> ordIds = new Set<Id>();
        for(Order ord : newOrderList){
            if(ord.Status != oldOrderMap.get(ord.id).status){
                ordIds.add(ord.id);
            }
        }
        if(ordIds.size()>0){
            List<Order_to_Loading_Event__c> updateSchedule = [SELECT id,Order__c,Order__r.status,Schedule_Loading_Event__c,Schedule_Loading_Event__r.Number_of_Orders_Not_Ready__c FROM Order_to_Loading_Event__c WHERE Order__c IN: ordIds AND Loader_Finished_Loading__c = null ];
            Set<Id> Schedule_Loading_EventIDs = new Set<Id>();
            for(Order_to_Loading_Event__c otl : updateSchedule){
                if(otl.Schedule_Loading_Event__c != null)
                    Schedule_Loading_EventIDs.add(otl.Schedule_Loading_Event__c);
            }
            updateSchedule = [SELECT id,Order__c,Order__r.status,Schedule_Loading_Event__c,Schedule_Loading_Event__r.Number_of_Orders_Not_Ready__c FROM Order_to_Loading_Event__c WHERE Schedule_Loading_Event__c IN: Schedule_Loading_EventIDs AND Loader_Finished_Loading__c = null ];
            Map<Id,List<Order_to_Loading_Event__c>> MapupdateSchedule = new Map<Id,List<Order_to_Loading_Event__c>>();
            for(Order_to_Loading_Event__c loadEvent : updateSchedule){
                List<Order_to_Loading_Event__c> addtoMap = new List<Order_to_Loading_Event__c>();
                if(MapupdateSchedule.get(loadEvent.Schedule_Loading_Event__c) != null){ addtoMap = MapupdateSchedule.get(loadEvent.Schedule_Loading_Event__c);
                }
                addtoMap.add(loadEvent);
                MapupdateSchedule.put(loadEvent.Schedule_Loading_Event__c,addtoMap);
            }
            List<Schedule_Loading_Event__c> scheduleUpdateList = new List<Schedule_Loading_Event__c>();
            for(List<Order_to_Loading_Event__c> listOrderSchedule : MapupdateSchedule.values()){
                Integer countNotReadyOrders = 0;
                for(Order_to_Loading_Event__c OrderSchedule : listOrderSchedule){
                    system.debug(OrderSchedule.Order__r.status);
                    if(OrderSchedule.Order__r.status != 'Completed' && OrderSchedule.Order__r.status != 'Cancelled' && OrderSchedule.Order__r.status != 'Returned' && OrderSchedule.Order__r.Status != 'Picked Up / Delivered')  countNotReadyOrders = countNotReadyOrders + 1;
                }
                if(listOrderSchedule[0].Schedule_Loading_Event__r.Number_of_Orders_Not_Ready__c != countNotReadyOrders ){
                    Schedule_Loading_Event__c scheduleUpdate = new Schedule_Loading_Event__c();
                    scheduleUpdate.id = listOrderSchedule[0].Schedule_Loading_Event__c;
                    scheduleUpdate.Number_of_Orders_Not_Ready__c = countNotReadyOrders;
                    scheduleUpdateList.add(scheduleUpdate);
                }
            }
            if(scheduleUpdateList.size()>0)
                update scheduleUpdateList;
        }
    }

    public static void SendOrderEmail(List<Order> newOrderList, Map<Id, Order> oldOrderMap) {
        Map<Id,Order> OrderMap = new Map<Id,Order>([SELECT id, Account.SO_Contact_Emails__c FROM Order WHERE id IN: newOrderList ]);
        EmailTemplate emailTemplate = QueryHelper.getEmailTemplateByName('Order Completed Email');
        List<Messaging.SingleEmailMessage> messages = new List<Messaging.SingleEmailMessage>();
        			        

        List<Order> toUpdate = new List<Order>();
        OrgWideEmailAddress fromEmail = QueryHelper.getOrgWideEmailAddressByEmail(Label.OrderReady_Email);
        Date goLiveDate = Date.newInstance(2022, 07, 12);
        for (Order newOrder : newOrderList) {
            Order oldOrder = oldOrderMap.get(newOrder.Id);
            if (newOrder.Status == 'Completed' && oldOrder.Status != 'Completed') {
                if (newOrder.Completed_Email_Sent__c == false && newOrder.valCustomerPickupWillCall__c == true && newOrder.ShipToContactId != null) {
                    String email=Label.OrderReady_Email;

                    List<String> ccEmails = new List<String>();
                    if(OrderMap.containsKey(newOrder.id) && OrderMap.get(newOrder.id) != null && OrderMap.get(newOrder.id).Account != null && OrderMap.get(newOrder.id).Account.SO_Contact_Emails__c != null){
                        ccEmails = OrderMap.get(newOrder.id).Account.SO_Contact_Emails__c.split(',');
                    }

                    Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
                    message.setTargetObjectId(newOrder.ShipToContactId);
                    message.setUseSignature(false);
                    message.setBccSender(false);
                    message.setSaveAsActivity(true);
                    message.setTemplateID(emailTemplate.Id);
                    message.setWhatId(newOrder.Id);
                    if(!ccEmails.isEmpty()){
                        message.setCCAddresses(ccEmails);
                    }
                    //message.toAddresses = new String[] { contact.email };
                    if (fromEmail != NULL)
                        message.setOrgWideEmailAddressId(fromEmail.Id);
                    messages.add(message);

                    toUpdate.add(new Order(Id = newOrder.Id, Completed_Email_Sent__c = true));

                }
            }
            /*
            if (!confirmationEmailsSent.contains(newOrder.id) && newOrder.Flag_Order_is_Being_Created__c == false
                && (newOrder.Release_Order_into_Production__c == true ||
                       (newOrder.Portal_Accepted__c == true && newOrder.Portal_Order__c == true )) && newOrder.Number_of_WorkOrder_on_Hold__c == 0
                && newOrder.OLI_Count_Without_WO__c == 0 && newOrder.Confirmation_Email_Sent__c == null && newOrder.Order_Contact__c != null){
                
                         
                   if(newOrder.Status=='In Progress' && newOrder.CreatedDate > goLiveDate) {
                        OrderIds.add(newOrder.id); 
                   }
                    
                   confirmationEmailsSent.add(newOrder.id);                                    
                    
                }
*/
        }


        if (messages.size() > 0 && !Test.isRunningTest()) {  
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        }
        system.debug('toUpdate: '+toUpdate);
        if (toUpdate.size() > 0) {
            update toUpdate;
        }
        //if(OrderIds.size()>0){ 
        //SaveAndSendOrderConfirmation(OrderIds);
        //}
    }

    /*
    public static set<Id> confirmationEmailsSent;
    @future(callout=true)
    public static void SaveAndSendOrderConfirmation(Set<Id> orderIds){
        List<Order> toUpdate = new List<Order>();
        EmailTemplate emailTemplate = null; EmailTemplate et = null;  OrgWideEmailAddress owa = null;
        List<Messaging.SingleEmailMessage> messages = new List<Messaging.SingleEmailMessage>();
        Map<Id,Order> OrderMap = new Map<Id,Order>([SELECT id,Order_Contact__c,Order_Contact_Email__c,Account.Owner.email, OrderNumber,Confirmation_Email_Sent__c, Number_of_WorkOrder_on_Hold__c FROM Order WHERE id IN: orderIds ]);
        Map<Id, Attachment> attachments = new Map<Id, Attachment>();
        for(ID ordId : orderIds){
            Order newOrder = OrderMap.get(ordId);  PageReference pdfPage = Page.PDFGenerator;
            pdfPage.getParameters().put('id', newOrder.Id); pdfPage.getParameters().put('templateName', 'OrderWithoutDiscount'); pdfPage.getParameters().put('fileName', newOrder.OrderNumber+'.pdf');
            pdfPage.getParameters().put('contactId', newOrder.Order_Contact__c); pdfPage.getParameters().put('recordIds', JSON.serialize(new List<Id> {newOrder.Id} ));
            
            Attachment att = new Attachment(); Blob body;
            try { body = pdfPage.getContentAsPDF();
                
                // need to pass unit test -- current bug    
            } catch (VisualforceException e) { body = Blob.valueOf('The file was not properly generated!');
            }
            
            att.Body = body;  att.ContentType = 'application/pdf';
            // add the user entered name
            
            att.Name = newOrder.OrderNumber; att.IsPrivate = false;
            att.ParentId = newOrder.Id;attachments.put(newOrder.Id, att);
        }
        if(attachments.size()>0) insert attachments.values();
        for(ID ordId : orderIds){ 
            Order newOrder = OrderMap.get(ordId); 
            if(newOrder.Number_of_WorkOrder_on_Hold__c == 0 && newOrder.Confirmation_Email_Sent__c == null){
                if (et == null)   et = [SELECT Id FROM EmailTemplate WHERE Name = 'Order Confirmation Email'];
                if (owa == null) owa = [select id, Address, DisplayName from OrgWideEmailAddress WHERE Address = 'info@fontana.metroll.com' limit 1];
                
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new List<String> { newOrder.Order_Contact_Email__c });
                email.setCCAddresses(new List<String> { newOrder.Account.Owner.email });  
                //email.setOrgWideEmailAddressId(owa.id);
                email.setReplyTo('info@fontana.metroll.com'); email.setInReplyTo('info@fontana.metroll.com');
                email.setTemplateId(et.Id);   email.setTargetObjectId(newOrder.Order_Contact__c);
                email.setWhatId(newOrder.Id);  email.setBccSender(false);
                email.setUseSignature(false);  email.setSaveAsActivity(true);
                
                List<Messaging.Emailfileattachment> fileAttachments = new List<Messaging.Emailfileattachment>();
                Messaging.Emailfileattachment efa = new Messaging.Emailfileattachment();
                efa.setFileName(attachments.get(ordId).Name);   efa.setBody(attachments.get(ordId).Body);
                efa.setContentType(attachments.get(ordId).ContentType);  fileAttachments.add(efa);
                email.setFileAttachments(fileAttachments); messages.add(email); toUpdate.add(new Order(Id = newOrder.Id, Confirmation_Email_Sent__c = System.now()));
            }
        }
        
        
        if (messages.size() > 0 && !Test.isRunningTest()) { Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        }
        if (toUpdate.size() > 0) { update toUpdate;
        }
        
    }*/

    public static boolean checkAccountStanding(Account acc){
        boolean creditHold = false;
        Decimal gracePeriod = acc.Grace_Period__c != null ? acc.Grace_Period__c : 0;
        System.debug(acc.Account_Credit_Available__c);
        if(acc.Account_Credit_Available__c < 0 || acc.Order_Release_Status__c == 'On hold – Do Not Release The Order'){ creditHold = true;
        }
        for(Invoice__c inv : acc.Invoices__r){  if(inv.Aging__c > gracePeriod && inv.Invoice_Balance_Remaining__c > 0){  creditHold = true;
        }
        }
        return creditHold;
    }
    public static void RollUps (List<Order> newList,Map<id,Order> oldMap){
        Set<Id> accIds = new Set<Id>();
        for(Order ord : newList){
            if(!ord.Flag_Order_is_Being_Created__c && (oldMap == null || ord.Net_Amt_Remaining_to_be_Invoiced__c != oldMap.get(ord.id).Net_Amt_Remaining_to_be_Invoiced__c
                    || ord.Flag_Order_is_Being_Created__c != oldMap.get(ord.id).Flag_Order_is_Being_Created__c))
                accIds.add(ord.AccountId);
        }
        if(accIds.size() > 0)
            forceUpdateAccount(accIds,'update');
    }
    // Roll up TotalOrderBalanceDue: Sum the total order balance due on the account. 
    public static void forceUpdateAccount(Set<ID> accIds, String updateType){
        List<Account> accountsToUpdate = [SELECT id,Total_Order_Balance_Due__c,
        (SELECT Net_Amt_Remaining_to_be_Invoiced__c FROM Orders WHERE Net_Amt_Remaining_to_be_Invoiced__c > 0)
        FROM Account WHERE Id IN: accIds ];
        for(Account acc : accountsToUpdate){
            Decimal balance = 0;
            for(Order ord : acc.Orders){ if(ord.Net_Amt_Remaining_to_be_Invoiced__c != null)  balance = balance + ord.Net_Amt_Remaining_to_be_Invoiced__c;
            }
            acc.Total_Order_Balance_Due__c = balance;
        }
        if(accountsToUpdate.size()>0 && !updateAccountTrigger){
            updateAccountTrigger = true;
            AccountTriggerHandler.runOnce = true;
            update accountsToUpdate;
        }
    }
    public static void cancelRelatingRecords(Map<Id, Order> cancelledOrders){

        for(Order o : cancelledOrders.values()){
            if( UserInfo.getProfileId() != Label.Profile_Metroll_Accountant && o.Invoice_Status__c != null && o.Invoice_Status__c != 'Invoice Not Created'){
                o.Status.addError('Cannot cancel order as one or more line items have been invoiced.');
            }
        }
        List<Order_Line_Item__c> olis = [SELECT Id, Order_Line_WO_Status__c, Invoiced__c, Work_Order_Number__c
                                             FROM Order_Line_Item__c
                                             WHERE Order__c IN: cancelledOrders.keySet()];

        Set<Id> workOrderIds = new Set<Id>();
        // If none are invoiced, mark all OLIs as 'Cancelled'
        for (Order_Line_Item__c oli : olis) {
            oli.Order_Line_WO_Status__c = 'Cancelled';
            workOrderIds.add(oli.Work_Order_Number__c);

        }
        update olis;

        // Mark related Work Orders as 'Cancelled'
        List<WorkOrder__c> workOrders = [SELECT Id, Status__c
                                            FROM WorkOrder__c
                                            WHERE Id IN: workOrderIds];
        for(WorkOrder__c wo : workOrders) {
            wo.Status__c = 'Cancelled';
        }
        update workOrders;
    }
        
    public static void setWillCallAddress(List<Order> orders, Map<Id, Order> oldMap) {

        List<Order> relevantOrders = new List<Order>();
        for(Order o : orders){
            if((oldMap == null && o.valCustomerPickupWillCall__c) ||
               (oldMap != null && !oldMap.get(o.Id).valCustomerPickupWillCall__c && o.valCustomerPickupWillCall__c)) {
                   relevantOrders.add(o);
            }
        }
        if(relevantOrders == null || relevantOrders.isEmpty()) { return; }
        
        List<Will_Call_Address__mdt> address = Will_Call_Address__mdt.getAll().values();
        if(address.isEmpty()) { return; }

        for(Order order : relevantOrders){
            if(oldMap == null || 
               (oldMap != null && (order.Ship_to_Name__c != address[0].Ship_To_Name__c ||
                                   order.ShippingStreet != address[0].Street__c ||
                                   order.ShippingCity != address[0].City__c ||
                                   order.ShippingState != address[0].State__c ||
                                   order.ShippingPostalCode != address[0].Zip_Code__c))) {

                order.Ship_to_Name__c = address[0].Ship_To_Name__c;
                order.ShippingStreet = address[0].Street__c;
                order.ShippingCity = address[0].City__c;
                order.ShippingState = address[0].State__c;
                order.ShippingPostalCode = address[0].Zip_Code__c;
            }
        }
    }

    public static void throwErrorForAddress(List<Order> orders, Map<Id, Order> oldMap) {

        if (Label.enablethrowErrorForAddress_Orders!= 'true'){
            return;
        }
        List<Order> relevantOrders = new List<Order>();
        for(Order o : orders){
            if(o.valCustomerPickupWillCall__c && oldMap != null &&
                (o.Ship_to_Name__c != oldMap.get(o.Id).Ship_to_Name__c ||
                o.ShippingStreet != oldMap.get(o.Id).ShippingStreet || 
                o.ShippingCity != oldMap.get(o.Id).ShippingCity ||
                o.ShippingState != oldMap.get(o.Id).ShippingState ||
                o.ShippingPostalCode != oldMap.get(o.Id).ShippingPostalCode)) {
                relevantOrders.add(o);
            }
        }
        if(relevantOrders.isEmpty()) { return; }
        List<Will_Call_Address__mdt> address = Will_Call_Address__mdt.getAll().values();
        if(address.isEmpty()) { return; }

        for(Order order : relevantOrders){
            if(order.Ship_to_Name__c != address[0].Ship_To_Name__c ||
               order.ShippingStreet != address[0].Street__c ||
               order.ShippingCity != address[0].City__c ||
               order.ShippingState != address[0].State__c ||
               order.ShippingPostalCode != address[0].Zip_Code__c) {
                order.addError('Address cannot be changed if the order is Will-Call.');
            }
        }

    }

    /**
 * @MethodName:SendOrderAcknowledgementEmailOnInsert
 * @Purpose:Check the Order details if order does not meet requirements send Acknowledgement Email
 * @Parameter:List<Order> newOrderList
 * @Return:none
 **/
    /*
    public static set<Id> ackEmailsSent;
    public static void SendOrderAcknowledgementEmailOnInsert(List<Order> newOrderList){
        Set<Id> orderIds=new Set<Id>();
        if(ackEmailsSent == null)
        	ackEmailsSent = new Set<Id>();
        for(Order newOrder:newOrderList){
            if(ackEmailsSent == null || !ackEmailsSent.contains(newOrder.id)){
            if(newOrder.Number_of_WorkOrder_on_Hold__c!=null || newOrder.OLI_Count_Without_WO__c!=null){
                if (newOrder.Status == 'Credit Hold' || newOrder.Number_of_WorkOrder_on_Hold__c > 0 || newOrder.OLI_Count_Without_WO__c > 0){
                    
                    if(newOrder.Work_Orders_Being_Generated__c == false && newOrder.Release_Order_into_Production__c == true &&
                       newOrder.Portal_Accepted__c == true && newOrder.Portal_Order__c == true ){
                           
                           orderIds.add(newOrder.Id);
                           ackEmailsSent.add(newOrder.Id);
                       }
                }
            }else{
                if (newOrder.Status == 'Credit Hold'){
                    
                    if(newOrder.Acknowledge_Email_Sent__c == null && newOrder.Confirmation_Email_Sent__c == null && newOrder.Work_Orders_Being_Generated__c == false && (newOrder.Release_Order_into_Production__c == true ||
                       (newOrder.Portal_Accepted__c == true && newOrder.Portal_Order__c == true ))){
                           
                           
                           orderIds.add(newOrder.Id);
                           ackEmailsSent.add(newOrder.Id);
                       }
                }
            }
            }
            
        }
           
        if(orderIds!=null && orderIds.size()>0 && !System.isFuture()){
            //SaveAndSendOrderAcknowledge(orderIds);
        }
    }    
    */

    /**
   * @MethodName:SendOrderAcknowledgementEmail
   * @Purpose:Check the Order details if order does not meet requirements send Acknowledgement Email
   * @Parameter:List<Order> newOrderList,Map<Id, Order> oldOrderMap
   * @Return:none
   **/
    /*
       public static void sendOrderAcknowledgementEmail(List<Order> newOrderList, Map<Id, Order> oldOrderMap){
           Set<Id> orderIds=new Set<Id>();
           if(ackEmailsSent == null)
               ackEmailsSent = new Set<Id>();
           Date goLiveDate = Date.newInstance(2022, 07, 12);
           for(Order newOrder:newOrderList){
               Order oldOrder = oldOrderMap.get(newOrder.Id);
               if(ackEmailsSent == null || !ackEmailsSent.contains(newOrder.id)){
                   if (newOrder.createddate.Date() > goLiveDate && ((newOrder.Status == 'Credit Hold' && oldOrder.Status != 'Credit Hold')
                                                                    || newOrder.Number_of_WorkOrder_on_Hold__c > 0 || newOrder.OLI_Count_Without_WO__c > 0)){

                                                                        if(newOrder.Acknowledge_Email_Sent__c == null && newOrder.Confirmation_Email_Sent__c == null
                                                                           && newOrder.Work_Orders_Being_Generated__c == false && (newOrder.Release_Order_into_Production__c == true ||
                          (newOrder.Portal_Accepted__c == true && newOrder.Portal_Order__c == true ))){
                              orderIds.add(newOrder.Id);
                              ackEmailsSent.add(newOrder.Id);
                          }
                   }
               }
           }

           if(orderIds!=null && orderIds.size()>0 && !System.isFuture()){
               //SaveAndSendOrderAcknowledge(orderIds);
           }
       }

   @future(callout=true)
    public static void SaveAndSendOrderAcknowledge(Set<Id> orderIds){
        List<Order> toUpdate = new List<Order>();
        Map<Id, Attachment> attachments = new Map<Id, Attachment>();

        List<Messaging.SingleEmailMessage> messages = new List<Messaging.SingleEmailMessage>();

        Map<Id,Order> OrderMap = new Map<Id,Order>([SELECT id,Order_Contact__c,Status,Order_Contact_Email__c,Account.Owner.email, OrderNumber,Acknowledge_Email_Sent__c, Number_of_WorkOrder_on_Hold__c FROM Order WHERE id IN: orderIds ]);

         String orderOrgEmail=Label.OrderReady_Email;
         OrgWideEmailAddress owa = [select id, Address, DisplayName from OrgWideEmailAddress WHERE Address = :orderOrgEmail limit 1];
         EmailTemplate emailTemplate = [SELECT Id FROM EmailTemplate WHERE Name = 'Order Acknowledge Email'];

        for(ID ordId : orderIds){
            Order newOrder = OrderMap.get(ordId);
            if(newOrder.Acknowledge_Email_Sent__c == null && newOrder.Order_Contact__c!=null && newOrder.Status == 'Credit Hold'){
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new List<String> { newOrder.Order_Contact_Email__c });
                email.setCCAddresses(new List<String> { newOrder.Account.Owner.email });
                //email.setOrgWideEmailAddressId(owa.id);
                email.setReplyTo(orderOrgEmail);
                email.setInReplyTo(orderOrgEmail);
                email.setTemplateId(emailTemplate.Id);
                email.setTargetObjectId(newOrder.Order_Contact__c);
                email.setWhatId(newOrder.Id);
                email.setBccSender(false);
                email.setUseSignature(false);
                email.setSaveAsActivity(true);

                messages.add(email);
                toUpdate.add(new Order(Id = newOrder.Id, Acknowledge_Email_Sent__c = System.now()));
            }
        }

        if (messages.size() > 0 && !Test.isRunningTest()){
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
         }

        if (toUpdate.size() > 0) {
           update toUpdate;
        }

       }*/
}