/**
 * Developer: Colby Flye - colby@omnivodigital.com
 * Purpose: To provide various functionality for the release for loading page.
 */
public class ReleaseForLoading {
    
    public String orderSearch { get; set; }
    public List<Order> Orders { get; set; }
    public List<Bundle__c> Bundles { get; set; }
    public Map<Id, Bundle__c> SelectedBundles { get; set; }
    public List<Order> OrdersNotAbleToRelease { get; set; }
    public List<Order> SelectedOrders { get; set;}
    public Id recordId {get;set;}
    public String selectedOrderID {get;set;}
    public Decimal weight {get;set;}
    public boolean AccountStatusHold {get;set;}
    public boolean AccountStatusHoldOverrideUser {get;set;}
    public boolean firstStep {get;set;}
    public boolean secondStep {get;set;}
    public boolean thirdStep {get;set;}
    public String OrderNumbers {get;set;}
    public String OrderNotes {get;set;}
    public String AccountName {get;set;}
    public Boolean error {get;set;}
    public Boolean OLISelect {get;set;}
    public Boolean BundleSelect {get;set;}
    public String message {get;set;}
    public Date startDate {get;set;}
    public Time startTime {get;set;}
    Map<Id, Order> ordersMap {get;set;}
    public Integer OLIsToLoad {get;set;}
    public Integer OLIsLoaded {get;set;}
    public Map<Id, Order_Line_Item__c> OLIsSelected {get;set;}
    public List<Order_Line_Item__c> OLIsNotSelected {get;set;}
    public List<DeliveryDocketLoaderBundles.OrderLineItemWrapper> allOLIs {get;set;}
    public List<Bundle__c> BundlesSelected {get;set;}
    public String selectedOLIId {get;set;}
    public String selectedBundleId {get;set;}
    public boolean hasOrders {
        get {
            return Orders != null && Orders.size() > 0;
        }
    }
    public boolean hasBundles {
        get {
            return Bundles != null && Bundles.size() > 0;
        }
    }
    public boolean hasOrdersNotAbleToRelease {
        get {
            return OrdersNotAbleToRelease != null && OrdersNotAbleToRelease.size() > 0;
        }
    }
    public integer noColumns {
        get {
            return SObjectType.Order.FieldSets.ReleaseForLoading.getFields().size();
        }
    }
    public Task tas {get;set;}
    public Schedule_Loading_Event__c eve {get;set;}

    public List<DeliveryDocketLoaderBundles.currentOrderWrapper> wrapperOrders {get;set;}
    //Constructor that initializes list and variables
    public ReleaseForLoading() {
        error = false;
        message = '';
        firstStep =  true;
        secondStep = false;
        thirdStep = false;
        
        AccountStatusHoldOverrideUser =false;        
        AccountStatusHold = false;
        OrderNumbers = '';
        OrderNotes = '';
        startDate = Date.today();
        startTime = System.now().time();
        recordId = apexpages.currentpage().getparameters().get('id');
        wrapperOrders = new List<DeliveryDocketLoaderBundles.currentOrderWrapper>();
        SelectedBundles = new Map<Id, Bundle__c>();
        OLIsSelected = new Map<Id, Order_Line_Item__c>();
        Set<String> statuses = new Set<String> { 'Activated', 'Created', 'In Progress', 'Credit Hold'};
            Set<String> terms = new Set<String> { 'Prepay', '50% Prepay & 50% C.O.D.', '25% Prepay & 75% C.O.D.', '60% Prepay & 40% C.O.D.','C.O.D.'};
                
                String query = 'SELECT Id,Selected__c,Account.name,Account.Bypass_Account_Hold_Loading__c,Account.Terms__c,Invoice_Paid__c,Order_in_Override_Credit__c ';
        for (Schema.FieldSetMember fsm : SObjectType.Order.FieldSets.ReleaseForLoading.getFields()) {
            if (fsm.getFieldPath() != 'Id') {
                query += ', ' + fsm.getFieldPath();
            }
        }
        query += ', (SELECT id, Invoice_Status__c FROM Invoices__r) FROM Order WHERE AccountId  =: recordId AND Order_Line_Item_Not_Completed__c > 0'; 
        query += ' Order By Order_Due_Date__c LIMIT 1000';
        List<Order> OrdersQueried = Database.query(query);
        Orders = new List<Order>();
        OrdersNotAbleToRelease = new List<Order>();
        if(OrdersQueried.size()==0 || OrdersQueried == null){
            error = true;
            message = 'No Applicable Orders to Display.';
        }
        else{
            if(OrdersQueried[0].Account_Status_Formula__c == 'On hold – Do Not Release The Order' && !OrdersQueried[0].Account.Bypass_Account_Hold_Loading__c){
                AccountStatusHold = true;
                if(label.Override_Permission.Contains(UserInfo.getUserName())){
                    AccountStatusHoldOverrideUser = true;
                    AccountStatusHold = false;
                }
            }
            if(terms.contains(OrdersQueried[0].Account.Terms__c) && !label.Override_Permission.Contains(UserInfo.getUserName())){
                // Check for invoice paid
                for(Order ord: OrdersQueried){
                    if(ord.Invoices__r == null || ord.Invoices__r.size()==0 || ord.Invoice_Paid__c == 0 || ord.Invoice_Status__c != 'Paid in Full'){
                        OrdersNotAbleToRelease.add(ord);
                    } else if(ord.Status != 'Picked Up / Delivered'){
                        Orders.add(ord);
                    }
                }
            } else {
                for(Order ord: OrdersQueried){
                    if(ord.Status != 'Picked Up / Delivered'){
                        Orders.add(ord);
                    }
                }
            }
            AccountName = OrdersQueried[0].Account.name;
            weight = 0.00;
            eve = new Schedule_Loading_Event__c();
            eve.Subject__c = 'Schedule Truck for Loading';
        }
        if(Orders.size()==0 || Orders == null){
            error = true;
            message = 'No Applicable Orders to Display.';
        }
        //Find the WorkOrder from the AccountId and then find the Bundles from the Work Order Ids
        
    }
    //Updates the Tally for the Orders
    public void updateTally(){
        for(Order ord : Orders){
            if(ord.Selected__c == true)
                weight = weight + ord.Estimated_Total_Order_Weight__c;
        }
    }
    
    public void selectAll(){
        weight = 0.00;
        for(Order ord : Orders){
            ord.Selected__c = true;
            weight = weight + ord.Estimated_Total_Order_Weight__c;
        }
    }
    public void deselectAll(){
        weight = 0.00;
        for(Order ord : Orders){
            ord.Selected__c = false;
        }
    }
    public PageReference cancel() {
        return new PageReference('/'+ recordId);
    }
    public void back1(){
        firstStep =  true;
        secondStep = false;
        error = false;
        message = '';
    }
    public void back2(){
        firstStep =  true;
        thirdStep = false;
        error = false;
        message = '';
    }
    public void ReleaseSelectedOrders(){
        Set<Id> orderIds = new Set<Id>();
        error = false;
        message = '';
        OrderNumbers = '';
        OrderNotes = '';
        SelectedOrders = new List<Order>();
        for(Order ord : Orders){
            if(ord.Selected__c == true){
                SelectedOrders.add(ord);
                OrderNumbers = OrderNumbers + ord.OrderNumber + '; ';
                if(ord.Loading_Notes__c != null)
                    OrderNotes = OrderNotes + ord.Loading_Notes__c + '; ';
            }
            orderIds.add(ord.Id);
        }
        if(SelectedOrders.size()>0){
            //may need to adjust
            firstStep =  false;
            thirdStep = true;
            eve.Start_Time__c = System.now();
            }
        else{
            error = true;
            message = 'No Orders were selected.';
        }
        
    }
    public void ReleaseSelectedOrdersOverrideMode(){
        Set<Id> orderIds = new Set<Id>();
        tas = new Task();
        tas.Subject = 'Override mode used while releasing orders';
        tas.status = 'Completed';
        tas.WhatId = recordId;
        OrderNumbers = '';
        OrderNotes = '';
        SelectedOrders = new List<Order>();
        for(Order ord : Orders){
            if(ord.Selected__c == true){
                SelectedOrders.add(ord);
                OrderNumbers = OrderNumbers + ord.OrderNumber + '; ';
                if(ord.Loading_Notes__c != null)
                    OrderNotes = OrderNotes + ord.Loading_Notes__c + '; ';
            }
            orderIds.add(ord.Id);
        }
        //need to change the orders of steps heres
        firstStep =  false;
        thirdStep = true;
        eve.Start_Time__c = System.now();
    }
    public void save(){
        secondStep =  false;
        thirdStep = true;
    }
    public PageReference save1() {
        eve.Start_Time__c = DateTime.valueOf(string.valueOf(startDate)+' '+string.valueOf(startTime));
        eve.Scheduled_Time_for_Truck_Loading__c = eve.Start_Time__c;
        eve.Account__c = recordId;
        eve.Name = 'Truck Loading for ' + Orders[0].Account.name;
        Integer Minutes = getMinutes(eve.Total_Estimated_Time__c);
        eve.End_Time__c = eve.Start_Time__c.addMinutes(minutes);
        eve.Order_Loading_Notes__c = OrderNotes;
        eve.Order_Numbers__c = OrderNumbers;
        insert eve;
        System.debug(eve);
        if(AccountStatusHoldOverrideUser){
            tas.Schedule_Loading_Event__c = eve.Id;
            insert tas;
        }
        List<Order_to_Loading_Event__c> oToLs = new List<Order_to_Loading_Event__c>();
        List<Order> updateOrders = new List<Order>();
        Set<Id> orderIds = new Set<Id>();
        for(Order ord : SelectedOrders){
            Order_to_Loading_Event__c oToL = new Order_to_Loading_Event__c();
            oToL.Order__c = ord.id;
            oToL.Schedule_Loading_Event__c = eve.id;
            oToL.Account__c = recordId;
            oToL.name = ord.OrderNumber + ' - ' + eve.Name;
            oToLs.add(oToL);
            orderIds.add(ord.Id);
            ord.Selected__c = false;
            updateOrders.add(ord);
        }
        if(oToLs.size()>0){
            insert oToLs;
        }
        //Update the orders to deselect them
        if(updateOrders.size() > 0){
            update updateOrders;
        }
        List<Bundle__c> bundlesToUpdate = new List<Bundle__c>();
        List<Bundle__c> bundlersOnOrder = [SELECT Id, Schedule_Loading_Event__c, Order__c FROM Bundle__c WHERE Order__c IN: orderIds AND Picked_Up__c = false];
        //Deselects the Bundles
        if(!bundlersOnOrder.isEmpty()){
            for(Bundle__c bund : bundlersOnOrder){
                if(bund.Schedule_Loading_Event__c == null){
                    bund.Schedule_Loading_Event__c = eve.Id;
                    bund.Selected__c = false;
                    bundlesToUpdate.add(bund);
                }
            }
        }

        if(bundlesToUpdate.size() > 0){
            update bundlesToUpdate;
        }

        Event even = new Event();
        User u = [SELECT id FROM User WHERE UserRole.name = 'Operator' AND IsActive = true LIMIT 1];
        even.OwnerId = u.id;
        even.EndDateTime = eve.End_Time__c;
        even.StartDateTime = eve.Start_Time__c;
        even.WhatId = eve.id;
        even.Subject = eve.Subject__c;
        insert even;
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