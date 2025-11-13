public class OrderLineItemHandler {
    public static Id qtyRecordType = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();

    //Handles After Update Operations
    public static void aUpdate(List<Order_Line_Item__c> newOLIs, Map<Id, Order_Line_Item__c> oldOLIMap){
        List<Order_Line_Item__c> olisWithLeadTimeChanges = new List<Order_Line_Item__c>();
        //Check for field changes
        for(Order_Line_Item__c OLI : newOLIs){
            Order_Line_Item__c oldOLI = oldOLIMap.get(OLI.Id);
            System.debug(OLI.Lead_Time_In_Days__c);
            System.debug(oldOLI.Lead_Time_In_Days__c);
            System.debug('Product Name is ' + OLI.ProductId__r.Name);
            //Check if Lead Time in Days has changed
            if(OLI.Lead_Time_In_Days__c != oldOLI.Lead_Time_In_Days__c && (OLI.ProductId__r.Name != null || test.isRunningTest())){
                olisWithLeadTimeChanges.add(oldOLI);
            }
        }
        if(!olisWithLeadTimeChanges.isEmpty()){
            CheckForExpediteFee(olisWithLeadTimeChanges);
        }
        setFieldsOnBundle(newOLIs, oldOLIMap);
    }
    
    public static void SortLineItems(List<Order_Line_Item__c> olisList, Map<Id, Order_Line_Item__c> oldOLIS) {

        Set<Id> orderIds = new Set<Id>();
        Set<Id> orderIdsSortByList = new Set<Id>();
        Map<Id, Order_Line_Item__c> OLIToUpdate = new Map<Id, Order_Line_Item__c>();

        for (Order_Line_Item__c oli : olisList) {
            orderIds.add(oli.Order__c);
            Order_Line_Item__c oldOlItem;
            if( oldOLIS != null ) {
                oldOlItem = oldOLIS.get(oli.Id);
            }
            if(oldOlItem == null ||
              (   oli.Total_Length_in_Inches__c != oldOlItem.Total_Length_in_Inches__c ||
                  oli.Length_Fraction_of_an_Inch__c != oldOlItem.Length_Fraction_of_an_Inch__c ||
                  oli.Length_Feet__c != oldOlItem.Length_Feet__c ||
                  oli.Length_Inches__c != oldOlItem.Length_Inches__c )){
                orderIdsSortByList.add(oli.Order__c);
            }
        }
        List<Order_Line_Item__c> toUpdate = new List<Order_Line_Item__c>();
        if(orderIds.size()>0) {
            toUpdate.addAll(SortLineItems(orderIds));
            for( Order_Line_Item__c oli : toUpdate){
                OLIToUpdate.put(oli.Id,oli);
            }
        }

        if(orderIdsSortByList.size()>0) {
            toUpdate = SortByListOrder(orderIdsSortByList);
            for( Order_Line_Item__c oli : toUpdate){
                Order_Line_Item__c updatedOLI = OLIToUpdate.get(oli.Id);
                if(updatedOLI == null) {
                    OLIToUpdate.put(oli.Id, oli);
                }
                else {
                    updatedOLI.List_Sort_Order__c = oli.List_Sort_Order__c;
                }
            }
        }

        if(OLIToUpdate.size()>0){
            update OLIToUpdate.values();
        }

    }
    
    public static List<Order_Line_Item__c> SortByListOrder(Set<Id> orderIds) {
        List<Order> orders = [SELECT Id, Disable_Automatic_Line_Sorting__c,
                                (SELECT Id, Name, ProductID__r.Family, Total_Length_in_Inches__c,Item_Ordered__c, Qty_Ordered__c, Sort_Order__c
                                FROM Order_Line_Items__r ORDER BY  Total_Length_in_Inches__c desc, name asc)
                                FROM Order WHERE Id IN :orderIds ];
        List<Order_Line_Item__c> toUpdate = new List<Order_Line_Item__c>();
        if(orders.size()>0) {
            for (Order ord : orders) {
                integer i = 1;
                for (Order_Line_Item__c oli : ord.Order_Line_Items__r) {
                    oli.List_Sort_Order__c = i;
                    toUpdate.add(oli);
                    i++;
                }
            }
        }

        return toUpdate;
    }

    public static List<Order_Line_Item__c> SortLineItems(Set<Id> orderIds) {

        List<Order> orders = [SELECT Id, Disable_Automatic_Line_Sorting__c,
                              (SELECT Id, Name, ProductID__r.Family, Total_Length_in_Inches__c,Item_Ordered__c, Qty_Ordered__c, Sort_Order__c
                               FROM Order_Line_Items__r ORDER BY Item_Ordered__c) 
                              FROM Order WHERE Id IN :orderIds ];
        List<Order_Line_Item__c> toUpdate = new List<Order_Line_Item__c>();
        if(orders.size()>0){
            for (Order ord : orders) {
                if(ord.Disable_Automatic_Line_Sorting__c == false){
                    List<OLIWrapper> items = new List<OLIWrapper>();
                    for (Order_Line_Item__c oli : ord.Order_Line_Items__r) {
                        items.add(new OLIWrapper(oli));
                    }
                    items.sort();
                    integer i = 1;
                    for (OLIWrapper item : items) {
                        if (item.oli.Sort_Order__c != i) {
                            item.oli.Sort_Order__c = i;
                            toUpdate.add(item.oli);
                        }
                        i++;
                    }
                } else {
                    Decimal sortOrderNumber = 0;
                    for (Order_Line_Item__c oli : ord.Order_Line_Items__r) {
                        if(sortOrderNumber<oli.Sort_Order__c){
                            sortOrderNumber = oli.Sort_Order__c;
                        }
                    }
                    sortOrderNumber++;
                    for (Order_Line_Item__c oli : ord.Order_Line_Items__r) {
                        if(oli.Sort_Order__c == null){
                            oli.Sort_Order__c = sortOrderNumber;
                            sortOrderNumber++;
                            toUpdate.add(oli);
                        }
                    }
                }
            }
            
            /*if (toUpdate.size() > 0)
                update toUpdate;*/

        }
        return toUpdate;
    }
    
    private static Map<String, decimal> familyOrderPrivate;
    public static Map<String, decimal> familyOrder {
        get {
            if (familyOrderPrivate == null) {
                familyOrderPrivate = new Map<String, decimal>();
                for (Product_Family_Order__mdt mdt : [SELECT Family__c, Order__c FROM Product_Family_Order__mdt]) {
                    familyOrderPrivate.put(mdt.Family__c, mdt.Order__c);
                }
            }
            return familyOrderPrivate;
        }
    }
    
    private class OLIWrapper implements Comparable {
        public Order_Line_Item__c oli { get; set; }
        
        public OLIWrapper(Order_Line_Item__c oli) {
            this.oli = oli;
        }
        
        public Integer compareTo(Object compareTo) {
            OLIWrapper comp = (OLIWrapper)compareTo;
            
            decimal thisFamilyOrder = familyOrder.containsKey(this.oli.ProductID__r.Family) ? familyOrder.get(this.oli.ProductID__r.Family) : 1000;
            decimal compFamilyOrder = familyOrder.containsKey(comp.oli.ProductID__r.Family) ? familyOrder.get(comp.oli.ProductID__r.Family) : 1000;
            if (thisFamilyOrder > compFamilyOrder) return 1;
            if (thisFamilyOrder < compFamilyOrder) return -1;
            
            
            String thisColor = this.oli.Item_Ordered__c != null  ? this.oli.Item_Ordered__c : 'a';
            String compColor = comp.oli.Item_Ordered__c != null  ? comp.oli.Item_Ordered__c : 'a';
            Integer comparisonResult = thisColor.compareTo(compColor);
            if (comparisonResult < 0) return -1;
            if (comparisonResult > 0) return 1;
            
            
            decimal thisLength = this.oli.Total_Length_in_Inches__c != null && this.oli.Total_Length_in_Inches__c != 0 ? this.oli.Total_Length_in_Inches__c : this.oli.Qty_Ordered__c;
            decimal compLength = comp.oli.Total_Length_in_Inches__c != null && comp.oli.Total_Length_in_Inches__c != 0 ? comp.oli.Total_Length_in_Inches__c : comp.oli.Qty_Ordered__c;
            if (thisLength > compLength) return -1;
            if (thisLength < compLength) return 1;
            
            return 0;
        }
        
    }
    public integer leadTime {
            get {
                
                return leadTime;
            }
        }
    private static List<Lead_Times__c> LeadTimesCache = null;
    public static List<Lead_Times__c> LeadTimes {
        get {
            if (LeadTimesCache == null) {
                LeadTimesCache = [SELECT Id, Account_Override__c, Days__c, Product_Type__c FROM Lead_Times__c];
            }
            return LeadTimesCache;
        }
    }
    public static void OLIBeforeTriggerInsert(List<Order_Line_Item__c> newList) {
        Map<Id,Id> AccountIds = new Map<Id,Id>();
        Set<Id> orderIds = new Set<Id>();
        for(Order_Line_Item__c oli : newList){
            if(oli.Order__c != null)
            	orderIds.add(oli.Order__c);
        }
		List<Order> ords = new List<Order>();
        ords = [Select Id, Accountid FROM Order WHERE id IN :orderIds];
        for(Order_Line_Item__c oli : newList){
            for(order ord : ords){
                if(oli.Order__c == ord.id){
                    AccountIds.put(oli.Id,ord.AccountId);
                }
            }
        }
        for(Order_Line_Item__c oli : newList){
            if(oli.Item_Ordered__c != null && oli.Item_Ordered__c.contains('Freight')){
                //oli.Is_Freight__c = true;
            }
            // Set Lead Time
            if(oli.Lead_Time_In_Days__c == null || oli.Lead_Time_In_Days__c == 0){
                integer leadTime = 0;
                boolean accountOverrideFound = false;
                string accountId = AccountIds.get(oli.Id);
                for (Lead_Times__c lt : LeadTimes) {
                    if (lt.Account_Override__c != null && lt.Account_Override__c == accountId && lt.Product_Type__c == oli.Product_Products__c) {
                        leadTime = (integer)lt.Days__c; accountOverrideFound = true;
                    }
                }
                if (!accountOverrideFound) {
                    for (Lead_Times__c lt : LeadTimes) { if (lt.Account_Override__c == null && lt.Product_Type__c == oli.Product_Products__c) {  leadTime = (integer)lt.Days__c;
                        }
                    }
                }
                if (oli.Product_Lead_Time_Override__c != null) {  leadTime += Math.max(0, Date.today().daysBetween(oli.Product_Lead_Time_Override__c));
                }
                oli.Lead_Time_In_Days__c = leadTime;
            }
        }
            
    }
    
    
    private static final ID CUSTOMTRIM = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByName().get('CUSTOMTRIM').getRecordTypeId();
    public static void OLIBeforeTriggerUpdate(List<Order_Line_Item__c> newList) {
        Set<Id> ordIds = new Set<Id>();
        Set<Id> prdIds = new Set<Id>();
        for(Order_Line_Item__c oli : newList){
            if(oli.Sales_Price__c != null && !oli.createdFromQuoteLine_Setting__c && oli.Order__c != null && oli.ProductID__c != null && oli.OneTimeUpdate__c){
                ordIds.add(oli.Order__c);
            }
            if(oli.RecordTypeId == CUSTOMTRIM){ prdIds.add(oli.ProductID__c);
            }
            // Set Lead Time
            if(oli.Lead_Time_In_Days__c == null || oli.Lead_Time_In_Days__c == 0){
                integer leadTime = 0;
                boolean accountOverrideFound = false;
                for (Lead_Times__c lt : LeadTimes) {
                    if (lt.Account_Override__c == oli.Account_Id__c && lt.Product_Type__c == oli.Product_Products__c) {
                        leadTime = (integer)lt.Days__c; accountOverrideFound = true;
                    }
                }
                if (!accountOverrideFound) {
                    for (Lead_Times__c lt : LeadTimes) { if (lt.Product_Type__c == oli.Product_Products__c) {  leadTime = (integer)lt.Days__c;
                        }
                    }
                }
                if (oli.Product_Lead_Time_Override__c != null) {  leadTime += Math.max(0, Date.today().daysBetween(oli.Product_Lead_Time_Override__c));
                }
                oli.Lead_Time_In_Days__c = leadTime;
            }
        }
        if(ordIds.size()>0){
            List<Order> ordList = [SELECT id, AccountId FROM Order WHERE Id IN: ordIds];
            Set<Id> AccIds = new Set<Id>();
            Map<Id,Id> ordtoAccIds = new Map<Id,Id>();
            for(Order ord : ordList){
                if(ord.AccountId != null){
                    AccIds.add(ord.AccountId);
                    ordtoAccIds.put(ord.id,ord.AccountId);
                }
            }
            if(AccIds.size()>0){
                Map<Id,Account> mapAccounts = new Map<Id,Account>([SELECT id,(SELECT id, Account__c, Product_Name__c, Reduce_Price_by__c FROM Price_Product_Overrides__r) FROM Account WHERE Id IN: Accids]);
                for(Order_Line_Item__c oli : newList){
                    if(oli.Sales_Price__c != null && !oli.createdFromQuoteLine_Setting__c && oli.Order__c != null && oli.ProductID__c != null ){
                        if(mapAccounts != null && oli.Order__c != null && ordtoAccIds != null && ordtoAccIds.get(oli.Order__c) != null && mapAccounts.get(ordtoAccIds.get(oli.Order__c)) != null){
                            Account acc = mapAccounts.get(ordtoAccIds.get(oli.Order__c));
                            if(acc.Price_Product_Overrides__r != null && acc.Price_Product_Overrides__r.size()>0){
                                for(Product_Price_Override__c ppo : acc.Price_Product_Overrides__r){
                                    if(ppo.Product_Name__c == oli.ProductID__c){
                                        if(oli.Sales_Price__c != null && oli.OneTimeUpdate__c){ oli.Sales_Price__c = oli.Sales_Price__c - (oli.Sales_Price__c * ppo.Reduce_Price_by__c/100);
                                            
                                        }
                                    }
                                }
                            }
                            oli.OneTimeUpdate__c = false;
                        }
                    }
                    
                }
            }
            
        }
        // Set Weight Per UM for Custom Trim OLIs
        if(prdIds.size()>0){ Map<Id,Product2> mapProducts = new Map<Id,Product2>([SELECT id, Raw_Material_Assigned__c,Raw_Material_Assigned__r.Coil_Gauge__c FROM Product2 WHERE Id IN: prdIds]);
                            Map<String,Gauge_Thickness__c> gaugeThicknessMasterMap = new Map<String,Gauge_Thickness__c>();
                            for(Gauge_Thickness__c gauge: [SELECT id, Name, Thickness_In_Inch__c FROM Gauge_Thickness__c]){ gaugeThicknessMasterMap.put(gauge.name,gauge);
                                                                                                                          }
                            for(Order_Line_Item__c oli : newList){
                                if(oli.RecordTypeId == CUSTOMTRIM && mapProducts.get(oli.ProductID__c) != null && mapProducts.get(oli.ProductID__c).Raw_Material_Assigned__c != null){
                                    Gauge_Thickness__c gaugeThick = new Gauge_Thickness__c();
                                    if(gaugeThicknessMasterMap != null && mapProducts.get(oli.ProductID__c).Raw_Material_Assigned__r.Coil_Gauge__c != null  && gaugeThicknessMasterMap.get(mapProducts.get(oli.ProductID__c).Raw_Material_Assigned__r.Coil_Gauge__c) != null){
                                        gaugeThick = gaugeThicknessMasterMap.get(mapProducts.get(oli.ProductID__c).Raw_Material_Assigned__r.Coil_Gauge__c);
                                        if(oli.Custom_Trim_Girth__c != null)  oli.Weight_per_UM__c = gaugeThick.Thickness_In_Inch__c * 40.8 * (Decimal.ValueOf(oli.Custom_Trim_Girth__c) / 12 ) ;
                                    }
                                }
                            }
                           }
    }
    
    
    private static final ID StockKeeping = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Stock Keeping').getRecordTypeId();
    private static final ID Manufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
    private static final ID NonManufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Non-Manufactured').getRecordTypeId();
    private static final ID Outsourced = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Outsourced').getRecordTypeId();
    public static void OLIafterTrigger(Map<id,Order_Line_Item__c> olisList,Map<id,Order_Line_Item__c> oldList) {
        Set<Id> workOrderIds = new Set<Id>();
        Set<Id> OLIidsMoveAttachments = new Set<Id>();
        for (Order_Line_Item__c oli : olisList.values()) {
            Boolean skipRecalculation = false;
            if(oli.Work_Order_Completed__c == true)  skipRecalculation = true;
            if(oldList != null && oli.Invoice_Number__c != oldList.get(oli.id).Invoice_Number__c)
                skipRecalculation = true;
            if(oli.Work_Order_Number__c != null && !workOrderIds.contains(oli.Work_Order_Number__c) && !skipRecalculation ){
                workOrderIds.add(oli.Work_Order_Number__c);
                
            }
            if(!skipRecalculation && oli.Work_Order_Number__c != null && (oldList == null || oli.Work_Order_Number__c != oldList.get(oli.id).Work_Order_Number__c)){
                workOrderIds.add(oli.Work_Order_Number__c);
            }
            if(oldList != null && oli.Force_Update_Backfill__c != oldList.get(oli.id).Force_Update_Backfill__c){  workOrderIds.add(oli.Work_Order_Number__c);
            }
            if(oldList != null && oli.Work_Order_Number__c != null && oli.Work_Order_Number__c != oldList.get(oli.id).Work_Order_Number__c){ OLIidsMoveAttachments.add(oli.id);
            }
        }
        Map<Id,WorkOrder__c> workOrdersToUpdate = new Map<Id,WorkOrder__c>();
        Map<Id,Decimal> woQuantityOrdered = new Map<Id,Decimal>();
        if(workOrderIds.Size()>0){
            Map<Id,WorkOrder__c> workOrders = new Map<Id,WorkOrder__c>( [SELECT id, Sum_of_QTY_Ordered__c, Total_LF_Raw_Mat_Coil_Require__c,Half_LF_Needed_to_Produce__c,Product_Name__c,Product_Name__r.Half_LF_Needed_to_Produce__c,Is_this_a_Trim_Work_Order__c, (SELECT id FROM Order_Line_Items__r where isDeleted = false) FROM WorkOrder__c 
                                                                         WHERE id IN: workOrderIds AND (RecordTypeId = :Manufactured OR RecordTypeId = :StockKeeping)]);
            List<Order_Line_Item__c> OLIs = [SELECT Qty_Ordered__c,ProductID__c,Half_LF_Needed_to_Produce__c,Total_LF_Available_on_Product__c,Work_Order_Number__c FROM Order_Line_Item__c 
                                             WHERE Work_Order_Number__c IN: workOrderIds ];
            for(Order_Line_Item__c oli : OLIs){
                if(workOrders.get(oli.Work_Order_Number__c) != null){
                    WorkOrder__c workOrder = workOrders.get(oli.Work_Order_Number__c);
                    if(workOrdersToUpdate.get(workOrder.Id) != null){
                        workOrder = workOrdersToUpdate.get(workOrder.Id);
                        woQuantityOrdered.put(workOrder.Id,woQuantityOrdered.get(workOrder.Id)+(oli.Qty_Ordered__c == null ? 0 : oli.Qty_Ordered__c));
                    }
                    if(workOrdersToUpdate.get(workOrder.Id) == null){ 
                        woQuantityOrdered.put(workOrder.Id,(oli.Qty_Ordered__c == null ? 0 : oli.Qty_Ordered__c));
                        workOrder.Product_Name__c = oli.ProductID__c;
                        workOrder.Total_LF_Raw_Mat_Coil_Require__c = oli.Total_LF_Available_on_Product__c;
                        workOrder.Half_LF_Needed_to_Produce__c = oli.Half_LF_Needed_to_Produce__c;
                        workOrder.Sum_of_QTY_Ordered__c = oli.Qty_Ordered__c;
                        workOrdersToUpdate.put(workOrder.id,workOrder);
                    }
                }
            }
            for(WorkOrder__c wo : workOrdersToUpdate.values()){
                if(woQuantityOrdered.get(wo.Id) != null){
                    if(wo.Half_LF_Needed_to_Produce__c || wo.Is_this_a_Trim_Work_Order__c){  wo.Work_Order_Total_Linear_Ft__c = math.ceil(woQuantityOrdered.get(wo.Id)/2);
                    } else
                        wo.Work_Order_Total_Linear_Ft__c = math.ceil(woQuantityOrdered.get(wo.Id));
                    wo.Sum_of_QTY_Ordered__c = woQuantityOrdered.get(wo.Id);
                }
            }
            for(WorkOrder__c wo : workOrders.values()){
                System.debug(wo.Order_Line_Items__r);
                if(wo.Order_Line_Items__r.size() <= 0 || wo.Order_Line_Items__r == null ){  wo.Work_Order_Total_Linear_Ft__c = 0; workOrdersToUpdate.put(wo.id,wo);
                }
            }
            
        }

        List<Attachment> attachsToUpdate = new List<Attachment>();
        List<contentdocumentlink> cdlsToUpdate = new List<contentdocumentlink>();
        if(OLIidsMoveAttachments.size()>0){
            
            // Attachments first
            List<Attachment> attachs = [SELECT id, ParentId, name, Body FROM Attachment WHERE ParentID IN :OLIidsMoveAttachments];
            
            Map<Id, List<Attachment>> mapAttach = new Map<Id, List<Attachment>>();
            for (Attachment att : attachs) {
                if (!mapAttach.containsKey(att.ParentId)) {
                    mapAttach.put(att.ParentId, new List<Attachment>());
                }
                mapAttach.get(att.ParentId).add(att);
            }

            for (Order_Line_Item__c oli : olisList.values()) {
                if (oldList != null && oli.Work_Order_Number__c != null && oli.Work_Order_Number__c != oldList.get(oli.id).Work_Order_Number__c && mapAttach.containsKey(oli.Id)) {
                    for (Attachment oldAttach : mapAttach.get(oli.Id)) {
                        Attachment attach = new Attachment(ParentId = oli.Work_Order_Number__c);
                        attach.name = oldAttach.name;
                        attach.body = oldAttach.body;
                        attachsToUpdate.add(attach);
                    }
                }
            }
            
            // Files second
            List<contentdocumentlink> cdls = [SELECT id, linkedentityId, ContentDocumentId FROM contentdocumentlink WHERE linkedentityId IN: OLIidsMoveAttachments];
            
            Map<Id, List<ContentDocumentLink>> mapcdls = new Map<Id, List<ContentDocumentLink>>();
            for (contentdocumentlink cdl : cdls) {
                if (!mapcdls.containsKey(cdl.linkedentityId)) {
                    mapcdls.put(cdl.linkedentityId, new List<ContentDocumentLink>());
                }
                mapcdls.get(cdl.linkedentityId).add(cdl);
            }

            for (Order_Line_Item__c oli : olisList.values()) {
                if (oldList != null && oli.Work_Order_Number__c != null && oli.Work_Order_Number__c != oldList.get(oli.id).Work_Order_Number__c && mapcdls.containsKey(oli.Id)) {
                    for (ContentDocumentLink oldCDL : mapcdls.get(oli.Id)) {
                        ContentDocumentLink cdl = new ContentDocumentLink(linkedentityId = oli.Work_Order_Number__c);
                        cdl.ContentDocumentId = oldCDL.ContentDocumentId;
                        cdlsToUpdate.add(cdl);
                    }
                }
            }
        }
        if (attachsToUpdate.size() > 0) {
            insert attachsToUpdate;
        }
        if (cdlsToUpdate.size() > 0) {
            insert cdlsToUpdate;
        }

        Map<Id,Id> workOrderIdsAttachmentCheck = new Map<Id,Id>();
        for (Order_Line_Item__c oli : olisList.values()) {
            if(oli.Work_Order_Number__c != null && (oldList == null || oli.Work_Order_Number__c != oldList.get(oli.id).Work_Order_Number__c) && oli.Work_Order_Attachment_Required__c){
                workOrderIdsAttachmentCheck.put(oli.Work_Order_Number__c,oli.Id);
            }
        }
        if(workOrderIdsAttachmentCheck.size()>0){
            List<Attachment> attachs = [SELECT id,ParentId,name,Body FROM Attachment WHERE ParentID IN: workOrderIdsAttachmentCheck.keyset()];
            Set<Id> attachmentParentIds = new Set<Id>();
            for(Attachment att : attachs){attachmentParentIds.add(att.ParentId);
                                         }
            List<contentdocumentlink> cdls = [SELECT id, linkedentityId, ContentDocumentId FROM contentdocumentlink WHERE linkedentityId IN: workOrderIdsAttachmentCheck.keyset()];
            Set<Id> mapcdls = new Set<Id>();
            for(contentdocumentlink cdl : cdls){ mapcdls.add(cdl.linkedentityId);
                                               }
            
            for(id workordId : workOrderIdsAttachmentCheck.keyset()){
                if(!attachmentParentIds.contains(workordId) && !test.isRunningTest() && !mapcdls.contains(workordId) ){
                    olisList.get(workOrderIdsAttachmentCheck.get(workordId)).addError('Must add a drawing before work order can be created: '+ olisList.get(workOrderIdsAttachmentCheck.get(workordId)).name);
                    /*Task ta =  new Task();
                	ta.OwnerId = workOrderIdsAttachmentCheck.get(workordId);
                	ta.WhatId = workordId;
                	ta.Subject = 'Work order needs an attachment/drawing.';
                	ta.ActivityDate = System.today();
                    ta.ReminderDateTime = System.now();
                    ta.IsReminderSet = true;
                	checkTask.add(ta);*/
                }
            }
            /*Database.DMLOptions notifyOption = new Database.DMLOptions();
            notifyOption.EmailHeader.triggerUserEmail = true;
            if(checkTask.size()>0){
                Database.insert(checkTask, notifyOption);
            }*/
            
        }
        
        if(workOrdersToUpdate.size()>0)
            update workOrdersToUpdate.values();
        
    }
    private static final map<string, integer> termsMap = new Map<string, integer>{ 'Net 5 Days' => 5, 
        'Net 10 Days' => 10, 
        'Net 15 Days' => 15, 
        'Net 30 Days' => 30, 
        'Net 45 Days' => 45, 
        'Net 60 Days' => 60, 
        'Net 30, 1% off Net 10' => 30, 
        'Net 45, 1% off Net 10' => 45, 
        'Net 60, 1% off Net 10' => 60       
        };
            
            
            public static void GenerateInvoice(List<Order_Line_Item__c> newList, Map<Id, Order_Line_Item__c> oldMap) {
                
                List<Order_Line_Item__c> eligibleOLIs = new List<Order_Line_Item__c>();
                Set<Id> eligibleOLIIds = new Set<Id>();
                Set<Id> orderIds = new Set<Id>();
                Set<Id> packingSlipIds = new Set<Id>();
                for (Order_Line_Item__c newOLI : newList) {
                    Order_Line_Item__c oldOLI = oldMap.get(newOLI.Id);
                    if (newOLI.Date_Order_Released__c != null && oldOLI.Date_Order_Released__c == null) {
                        if (newOLI.Order__c != null) {
                            eligibleOLIs.add(newOLI);
                            orderIds.add(newOLI.Order__c);
                            eligibleOLIIds.add(newOLI.Id);
                        }
                        if(newOLI.Packing_Slip__c != null){  packingSlipIds.add(newOLI.Packing_Slip__c);
                        }
                    }
                }
                
                if (eligibleOLIs.size() > 0) {
                    Map<Id,Invoice__c> invoicesToInsertMap = new Map<Id,Invoice__c>();
                    List<Invoice_Line_Item__c> ilisToInsert = new List<Invoice_Line_Item__c>();
                    Map<Id,Order_Line_Item__c> olisToUpdateMap = new Map<Id,Order_Line_Item__c>();
                    
                    Map<Id, Order> orderMap = new Map<Id, Order>([SELECT Id, Invoice_Status__c, Net_Amt_Remaining_to_be_Invoiced__c, Payment_Terms__c, AccountId,
                                                                  valSalesTaxPercentage__c, Tax_Exempt_Order__c, Order_Payment_Discount__c, BillToContactId,
                                                                  (SELECT Id, ProductID__c, valMaterialID__c, Order_Line_Description__c, Qty_Ordered__c, Sort_Order__c,
                                                                   Tax_Exempt__c, Sales_Price__c, Discount_Amt__c, Invoiced__c, valMaterialRecordTypeForWorkOrder__c,
                                                                   ProductID__r.Family, ProductID__r.Sub_Family_1__c, ProductID__r.Sub_Family_2__c, Order__c
                                                                   FROM Order_Line_Items__r WHERE Invoiced__c = false AND (Id IN :eligibleOLIs OR ProductID__r.Does_not_require_a_workorder__c = TRUE ) ORDER BY Sort_Order__c ASC)
                                                                  FROM Order WHERE Id IN :orderIds]);
                    Map<Id,Id> oliToCustOrderIdMap = new Map<Id,Id>();
                    Id currentCustOrderId = null;           
                    for (Order_Line_Item__c oli : eligibleOLIs) {
                        Order order = orderMap.get(oli.Order__c);
                        if(oli.Order__c == currentCustOrderId){
                            continue;
                        }
                        else{
                            currentCustOrderId = oli.Order__c;
                        }
                        
                        if (order.Invoice_Status__c != 'Fully Invoiced' && order.Invoice_Status__c != 'Paid in Full' 
                            && order.Order_Line_Items__r != null && order.Order_Line_Items__r.size()>0) {
                                
                                if (order.Payment_Terms__c != null /*&& order.Payment_Terms__c.StartsWith('Net ')*/) {
                                    string paymentTerms = order.Payment_Terms__c;
                                    integer netDays = 0;
                                    
                                    if(termsMap.get(paymentTerms) != NULL){  netDays = integer.valueOf(termsMap.get(paymentTerms));
                                    }
                                    
                                    
                                    Invoice__c inv = new Invoice__c();
                                    inv.Customer_Order_ID__c = order.Id;
                                    inv.Account_ID__c = order.AccountId;
                                    inv.Sales_Tax__c = order.valSalesTaxPercentage__c;
                                    inv.Tax_Exempt_Order__c = order.Tax_Exempt_Order__c;
                                    inv.Invoice_Due_Date__c = Date.today().addDays(netDays);
                                    inv.Payment_Terms__c = order.Payment_Terms__c;
                                    inv.Payment_Discount__c = order.Order_Payment_Discount__c;
                                    inv.Date_Invoiced__c = Date.today();
                                    inv.Flag_Invoice_is_being_Created__c = true;
                                    inv.Bill_To_Contact__c = order.BillToContactId;
                                    inv.Invoice_Status__c = 'Sent';
                                    invoicesToInsertMap.put(order.Id,inv);
                                    
                                    for (Order_Line_Item__c olis : order.Order_Line_Items__r) {
                                        Invoice_Line_Item__c ili = new Invoice_Line_Item__c();
                                        ili.Order_Line_Item__c = olis.Id;
                                        ili.Invoice__r = inv;
                                        ili.Material__c = olis.valMaterialID__c;
                                        ili.Product__c = olis.ProductID__c;
                                        ili.Description__c = olis.Order_Line_Description__c;
                                        ili.Discount_Amount__c = olis.Discount_Amt__c;
                                        ili.Price__c = olis.Sales_Price__c;
                                        ili.Qty__c = olis.Qty_Ordered__c;
                                        ili.Tax_Exempt__c = olis.Tax_Exempt__c;
                                        ili.Material_Record_Type__c = olis.valMaterialRecordTypeForWorkOrder__c;
                                        ili.Product_Family__c = olis.ProductID__r.Family;
                                        ili.Sub_Family_1__c = olis.ProductID__r.Sub_Family_1__c;
                                        ili.Sub_Family_2__c = olis.ProductID__r.Sub_Family_2__c;
                                        ili.Sort_Order__c = olis.Sort_Order__c;
                                        ilisToInsert.add(ili);
                                        
                                        olis.Invoiced__c = true;
                                        olis.Invoice_Number__r = inv;
                                        olisToUpdateMap.put(olis.Id,olis);
                                        oliToCustOrderIdMap.put(olis.Id,order.Id);
                                    }
                                }
                            }
                    }
                    
                    if (invoicesToInsertMap.size() > 0) {
                        OrderTriggerHandler.updateAccountTrigger = true;
                        insert invoicesToInsertMap.values();
                        OrderTriggerHandler.updateAccountTrigger = false;
                        system.debug('invoicesToInsertMap---' + invoicesToInsertMap);
                        if (ilisToInsert.size() > 0) {
                            for (Invoice_Line_Item__c ili : ilisToInsert) {
                                ili.Invoice__c = invoicesToInsertMap.get(oliToCustOrderIdMap.get(ili.Order_Line_Item__c)).Id;
                                system.debug('oli get invoicesToInsertMap---' + invoicesToInsertMap.get(oliToCustOrderIdMap.get(ili.Order_Line_Item__c)));
                            }
                            OrderTriggerHandler.updateAccountTrigger = true;
                            insert ilisToInsert;
                            OrderTriggerHandler.updateAccountTrigger = false;
                        }
                    }
                    
                    if (olisToUpdateMap.size() > 0) {
                        for (Order_Line_Item__c oli : olisToUpdateMap.values()) {
                            oli.Invoice_Number__c = oli.Invoice_Number__r.Id;
                        }
                        OrderTriggerHandler.updateAccountTrigger = true;
                        update olisToUpdateMap.values();
                        OrderTriggerHandler.updateAccountTrigger = false;
                    }
                    
                    if (invoicesToInsertMap.size() > 0) {
                        List<Invoice_QB_Item__c> qbItems = new List<Invoice_QB_Item__c>();
                        List<Invoice__c> invoicesInserted = new List<Invoice__c>();
                        invoicesInserted = [SELECT Id, Name, Toll_Processing_Total__c, Manufactured_Item_Total__c, Non_Manufactured_Item_Total__c, Freight_Total__c,
                                            Packaging_Total__c, Misc_Services_Total__c, Sales_Tax__c, Shipping_State__c, Tax_Amount__c,
                                            Customer_Order_ID__r.OrderNumber, Customer_Order_ID__r.Invoice_Status__c, 
                                            Customer_Order_ID__r.Net_Amt_Remaining_to_be_Invoiced__c, Customer_Order_ID__r.BillToContact.Email
                                            FROM Invoice__c WHERE Customer_Order_ID__c IN :orderMap.keyset() AND CreatedDate >= :datetime.now().addminutes(-1)];
                        
                        Map<Id,Order> ordersToUpdateMap = new Map<Id,Order>();
                        Set<String> statesForSalesTax = new Set<String> { 'California', 'Arizona', 'Nevada', 'Washington', 'Oregon', 'Idaho', 
                            'Utah', 'Montana', 'Wyoming', 'Colorado', 'New Mexico', 'Texas' };
                                Set<Id> invoiceIds = new Set<Id>();
                        system.debug('---invoicesInserted---' + invoicesInserted);
                        for (Invoice__c inv : invoicesInserted) {
                            inv.Flag_Invoice_is_being_Created__c = false;
                            
                            if (inv.Manufactured_Item_Total__c != null && inv.Manufactured_Item_Total__c != 0) { Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                                qbItem.Description__c = 'Manufactured Items Sold';
                                qbItem.InvoiceID__c = inv.Id;  qbItem.Name = inv.Name;
                                qbItem.QB_Invoice_Item_Name__c = 'SF Manufactured Item';
                                qbItem.Total_Amount__c = inv.Manufactured_Item_Total__c;  qbItems.add(qbItem);
                            }
                            
                            if (inv.Non_Manufactured_Item_Total__c != null && inv.Non_Manufactured_Item_Total__c != 0) { Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                                qbItem.Description__c = 'Part Items Sold';
                                qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                                qbItem.QB_Invoice_Item_Name__c = 'SF Part';
                                qbItem.Total_Amount__c = inv.Non_Manufactured_Item_Total__c;  qbItems.add(qbItem);
                            }
                            
                            if (inv.Freight_Total__c != null && inv.Freight_Total__c != 0) { Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                                qbItem.Description__c = 'Delivery Charge';
                                qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                                qbItem.QB_Invoice_Item_Name__c = 'SF Delivery Charge';
                                qbItem.Total_Amount__c = inv.Freight_Total__c;  qbItems.add(qbItem);
                            }
                            
                            if (inv.Packaging_Total__c != null && inv.Packaging_Total__c != 0) { Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                                qbItem.Description__c = 'Packaging Fees';
                                qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                                qbItem.QB_Invoice_Item_Name__c = 'SF Packaging';
                                qbItem.Total_Amount__c = inv.Packaging_Total__c; qbItems.add(qbItem);
                            }
                            
                            if (inv.Toll_Processing_Total__c != null && inv.Toll_Processing_Total__c != 0) {  Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                                qbItem.Description__c = 'Toll Processing Fees';
                                qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                                qbItem.QB_Invoice_Item_Name__c = 'SF Toll Processing';
                                qbItem.Total_Amount__c = inv.Toll_Processing_Total__c; qbItems.add(qbItem);
                            }
                            
                            if (inv.Misc_Services_Total__c != null && inv.Misc_Services_Total__c != 0) { Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                                qbItem.Description__c = 'Misc Fees Total';
                                qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                                qbItem.QB_Invoice_Item_Name__c = 'SF Misc Services';
                                qbItem.Total_Amount__c = inv.Misc_Services_Total__c;  qbItems.add(qbItem);
                            }
                            
                            if (inv.Sales_Tax__c != null && inv.Sales_Tax__c != 0) {  if (statesForSalesTax.contains(inv.Shipping_State__c)) { Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                                    qbItem.Description__c = inv.Shipping_State__c + ' State Agency Tax Payable';
                                    qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                                    qbItem.QB_Invoice_Item_Name__c = 'SF ' + inv.Shipping_State__c + ' Sales Tax';
                                    qbItem.Total_Amount__c = inv.Tax_Amount__c;  qbItems.add(qbItem);
                                }
                            }
                            
                            if (inv.Customer_Order_ID__r.Net_Amt_Remaining_to_be_Invoiced__c > 0) {  inv.Customer_Order_ID__r.Invoice_Status__c = 'Partial Invoiced';
                            } else {
                                inv.Customer_Order_ID__r.Invoice_Status__c = 'Fully Invoiced';
                            }
                            ordersToUpdateMap.put(inv.customer_Order_Id__c,inv.Customer_Order_ID__r);
                            
                            invoiceIds.add(inv.Id);
                        }
                        OrderTriggerHandler.updateAccountTrigger = true;
                        update invoicesInserted;
                        OrderTriggerHandler.updateAccountTrigger = false;
                        if (qbItems.size() > 0) {   insert qbItems;
                        }
                        
                        if (ordersToUpdateMap.size() > 0) {
                            OrderTriggerHandler.updateAccountTrigger = true;
                            update ordersToUpdateMap.values();
                            OrderTriggerHandler.updateAccountTrigger = false;
                        }
                        system.debug('---invoiceIds---line 216---' + invoiceIds);
                        SaveAndSendInvoices(invoiceIds,packingSlipIds);
                    }
                }
            }           
    
    @future(callout=true)
    public static void SaveAndSendInvoices(Set<Id> invoiceIds,set<Id> packingSlipIds) {
        Map<Id,Attachment> attachmentPackingSlip = new Map<Id,Attachment>();
        for (Attachment a : [select Name, Body, ContentType, BodyLength, TYPEOF Parent
                             WHEN Packing_Slip__c THEN Order__c 
                             END from Attachment where ParentId IN :packingSlipIds]){
                                 if(a.Parent instanceof Packing_Slip__c){ Packing_Slip__c packSlip = a.Parent;
                                     attachmentPackingSlip.put(packSlip.Order__c,a);
                                 }                         
                             }
        
        Map<Id, Attachment> attachments = new Map<Id, Attachment>();
        for (Id invId : invoiceIds) {
            PageReference pdfPage = Page.PDFGenerator;
            pdfPage.getParameters().put('id', invId);
            pdfPage.getParameters().put('templateName', Label.AutoInvoice_Template_Name);
            pdfPage.getParameters().put('recordIds', '["' + invId + '"]');
            pdfPage.getParameters().put('fileName', 'Invoice from ' + DateTime.now().format() + '.pdf');
            
            Attachment att = new Attachment();
            Blob body;
            try {
                body = pdfPage.getContentAsPDF();  
            } catch (VisualforceException e) {
                body = Blob.valueOf('The file was not properly generated!');
            }
            
            att.Body = body;
            att.ContentType = 'application/pdf';
            att.Name = 'Invoice from ' + DateTime.now().format() + '.pdf';
            
            att.IsPrivate = false;
            att.ParentId = invId;
            attachments.put(invId, att);
        }
        insert attachments.values();
        
        Map<Id, Invoice__c> invMap = new Map<Id, Invoice__c>([SELECT Customer_Order_ID__c, Account_ID__r.Default_Bill_to_Contact__c, Account_ID__r.Default_Bill_to_Contact__r.Email,
                                                              Account_ID__r.Default_Bill_to_CC_Emails__c
                                                              FROM Invoice__c WHERE Id IN :invoiceIds]);
        
        EmailTemplate et = [SELECT Id FROM EmailTemplate WHERE Name = :Label.AutoInvoice_Email_Template];
        
        List<OrgWideEmailAddress> fromEmails = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :Label.AutoInvoice_Accounting_Email];
        
        Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage>();
        
        for (Id invId : attachments.keyset()) {
            
            List<string> ccEmails = new List<String>();
            //ccEmails.add(UserInfo.getUserEmail());
            //ccEmails.add(LABEL.AutoInvoice_Accounting_Email);
            ccEmails.add('packingslips@fontana.metroll.com');
            if(invMap.get(invId).Account_ID__r.Default_Bill_to_CC_Emails__c != null && invMap.get(invId).Account_ID__r.Default_Bill_to_CC_Emails__c != ''){                    
                List<string> customCCEmails = invMap.get(invId).Account_ID__r.Default_Bill_to_CC_Emails__c.replaceAll( '\\s+', '').split(',');
                ccEmails.addAll(customCCEmails);
            }
            system.debug('ccEmails---' + ccEmails);
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            if (invMap.get(invId).Account_ID__r.Default_Bill_to_Contact__r.Email != null) {
                email.setToAddresses(new List<String> { invMap.get(invId).Account_ID__r.Default_Bill_to_Contact__r.Email });
            } else {
                email.setToAddresses(new List<String> { LABEL.AutoInvoice_Accounting_Email });
            }
            email.setCCAddresses(ccEmails);  
            email.setInReplyTo(UserInfo.getUserEmail());
            email.setTemplateId(et.Id); 
            email.setTargetObjectId(invMap.get(invId).Account_ID__r.Default_Bill_to_Contact__c);
            email.setWhatId(invId); 
            email.setBccSender(false);
            email.setUseSignature(false); 
            email.setSaveAsActivity(true);
            if (fromEmails.size() > 0)
                email.setOrgWideEmailAddressId(fromEmails[0].Id);
            
            List<Messaging.Emailfileattachment> fileAttachments = new List<Messaging.Emailfileattachment>();
            Messaging.Emailfileattachment efa = new Messaging.Emailfileattachment();
            efa.setFileName(attachments.get(invId).Name);
            efa.setBody(attachments.get(invId).Body);
            efa.setContentType(attachments.get(invId).ContentType);
            fileAttachments.add(efa);
            if(attachmentPackingSlip.get(invMap.get(invId).Customer_Order_ID__c) != null){
                Messaging.Emailfileattachment efaPackingSlip = new Messaging.Emailfileattachment();
                efaPackingSlip.setFileName(attachmentPackingSlip.get(invMap.get(invId).Customer_Order_ID__c).Name);
                efaPackingSlip.setBody(attachmentPackingSlip.get(invMap.get(invId).Customer_Order_ID__c).Body);
                efaPackingSlip.setContentType(attachmentPackingSlip.get(invMap.get(invId).Customer_Order_ID__c).ContentType);
                fileAttachments.add(efaPackingSlip);
            }
            email.setFileAttachments(fileAttachments);
            
            
            messages.add(email);
            
        }
        
        if (messages.size() > 0 && !Test.isRunningTest()) Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
    }
    public static void RollUps (List<Order_Line_Item__c> newList,Map<Id,Order_Line_Item__c> oldMap){
        Set<Id> matIds = new Set<Id>();
        for(Order_Line_Item__c OLI : newList){
            matIds.add(OLI.valMaterialID__c);
        }
        Set<Id> prodIds = new Set<Id>();
        for(Order_Line_Item__c OLI : newList){
            if(oldmap == null || oli.Qty_Ordered__c != oldMap.get(oli.id).Qty_Ordered__c || OLI.ProductID__c != oldMap.get(oli.id).ProductID__c 
               || OLI.Inventory_Deducted__c != oldMap.get(oli.id).Inventory_Deducted__c || oli.Order_Line_WO_Status__c != oldMap.get(oli.id).Order_Line_WO_Status__c)
                prodIds.add(OLI.ProductID__c);
        }
        if(prodIds.size()>0)
        	forceUpdateMaterial(prodIds,'update');
        Set<Id> rfqIds = new Set<id>();
        Set<Id> sdgIds = new Set<id>();
        Set<Id> orderIds = new Set<id>();
        for(Order_Line_Item__c OLI : newList){
            if(OLI.Shipment__c != null && (oldMap == null || oli.Total_Estimated_Weight__c != oldMap.get(OLI.id).Total_Estimated_Weight__c)) rfqIds.add(OLI.Shipment__c);
            if(oldMap != null && oldMap.get(OLI.id) != null && oldMap.get(OLI.id).Shipment__c != null && oldMap.get(OLI.id).Shipment__c != OLI.Shipment__c) { rfqIds.add(oldMap.get(OLI.id).Shipment__c);}
            if(oldMap != null && oldMap.get(OLI.id) != null && OLI.Shipment__c != null && oldMap.get(OLI.id).Shipment__c != OLI.Shipment__c) { rfqIds.add(OLI.Shipment__c);}
            if(OLI.Shipment_Delivery_Group__c != null && (oldMap == null || oli.Total_Length_in_Inches__c != oldMap.get(OLI.id).Total_Length_in_Inches__c)) sdgIds.add(OLI.Shipment_Delivery_Group__c);
            if(OLI.Shipment_Delivery_Group__c != null && (oldMap == null || oli.Total_Estimated_Weight__c != oldMap.get(OLI.id).Total_Estimated_Weight__c)) sdgIds.add(OLI.Shipment_Delivery_Group__c);
            if(OLI.Shipment_Delivery_Group__c != null && (oldMap == null || oli.Line_Item_Total__c != oldMap.get(OLI.id).Line_Item_Total__c)) sdgIds.add(OLI.Shipment_Delivery_Group__c);
            if(oldMap != null && oldMap.get(OLI.id) != null && oldMap.get(OLI.id).Shipment_Delivery_Group__c != null && oldMap.get(OLI.id).Shipment_Delivery_Group__c != OLI.Shipment_Delivery_Group__c) { sdgIds.add(oldMap.get(OLI.id).Shipment_Delivery_Group__c);}
            if(oldMap != null && oldMap.get(OLI.id) != null && OLI.Shipment_Delivery_Group__c != null && oldMap.get(OLI.id).Shipment_Delivery_Group__c != OLI.Shipment_Delivery_Group__c) { sdgIds.add(OLI.Shipment_Delivery_Group__c);}
        	if(oldMap != null && oldMap.get(OLI.id) != null && OLI.Shipment_Delivery_Group__c != null && oldMap.get(OLI.id).Force_Update_Backfill__c  != OLI.Force_Update_Backfill__c ) { sdgIds.add(OLI.Shipment_Delivery_Group__c);}
            if(oldMap == null || (oli.Qty_Ordered__c != oldMap.get(OLI.id).Qty_Ordered__c)){ orderIds.add(oli.Order__c);}
        }
        if(rfqIds.size()>0) forceUpdateRFQs(rfqIds);
        if(sdgIds.size()>0) forceUpdateSDGs(sdgIds);
        if(orderIds.size()>0) forceUpdateOrder(orderIds);
    }
    // Roll up TotalPartQTYonSalesOrder: Used to determine reserved qty that is not released yet
    // 8-29-2018 - combined MSTOCK and PRODUCT and updated query
    // 5/21/2019 - Update Relationship criteria to address RETURNED or CANCELLEd items
    public static void forceUpdateMaterial(Set<ID> prodIdsInput, String updateType){
        Map<id,Product2> mapProducts = new Map<id,Product2>([SELECT id, Raw_Material_Assigned__c FROM Product2 WHERE Id IN: prodIdsInput]);
        Set<Id> matIds = new Set<Id>();
        for( Product2 prod:  mapProducts.values()){
            if(prod.Raw_Material_Assigned__c != null){
                matIds.add(prod.Raw_Material_Assigned__c);
            }
        }
        if(matIds.size()>0){
            Map<id,Material__c> materialsToUpdate = new Map<Id,Material__c>([SELECT id,Qty_on_Sales_Order_Not_Deducted__c, Product_Catalog_Name__c,
                                                                             (SELECT id, Raw_Material_Assigned__c FROM Products__r) 
                                                                             FROM Material__c WHERE Id IN: matIds ]);
            Set<Id> prodIds = new Set<Id>();
            
            for(Material__c mat :   materialsToUpdate.values()){
                for(Product2 prod : mat.Products__r){
                    prodIds.add(prod.id);
                }
            }
            Map<id,Product2> mapProductsWithOLIs = new Map<id,Product2>([SELECT id, Raw_Material_Assigned__c,(SELECT id,Qty_Ordered__c,Order_Line_WO_Status__c,Inventory_Deducted__c FROM Order_Line_Items__r WHERE Order_Line_WO_Status__c != 'CANCELLED' AND Order_Line_WO_Status__c != 'RETURNED' 
                                                                                                              AND (valMaterialRecordTypeForWorkOrder__c = 'PRODUCT' OR valMaterialRecordTypeForWorkOrder__c = 'MANUFACTURED STOCK KEEPING' 
                                                                                                                   OR valMaterialRecordTypeForWorkOrder__c = 'MANUFACTURED')) FROM Product2 WHERE Id IN: prodIds]);
            
            
            Map<Id,Decimal> prodIdToQtyOnSalesOrder = new Map<Id,Decimal>();
            for(Material__c mat : materialsToUpdate.values()){
                Decimal balanceNotDeducted = 0;
                Decimal Total_LF_on_Sales_Orders = 0;
                Decimal balanceDeducted = 0;
                for(Product2 prod : mat.Products__r){
                    Product2 prodWithOlis = mapProductsWithOLIs.get(prod.Id);
                    for(Order_Line_Item__c OLI : prodWithOlis.Order_Line_Items__r){
                        if(OLI.Qty_Ordered__c != null && OLI.Inventory_Deducted__c == false)
                            balanceNotDeducted = balanceNotDeducted + OLI.Qty_Ordered__c;
                        if(OLI.Qty_Ordered__c != null && OLI.Order_Line_WO_Status__c == 'Pending Work Order')
                            Total_LF_on_Sales_Orders = Total_LF_on_Sales_Orders + OLI.Qty_Ordered__c;
                        if(OLI.Qty_Ordered__c != null && OLI.Inventory_Deducted__c == true)  balanceDeducted = balanceDeducted + OLI.Qty_Ordered__c;
                    }
                }
                
                mat.Qty_on_Sales_Order_Not_Deducted__c = balanceNotDeducted;
                mat.Qty_on_Sales_Order_Deducted__c = balanceDeducted;
                mat.Total_LF_on_Sales_Orders2__c = Total_LF_on_Sales_Orders;
                
            }
            
            /**
            List<Product2> products = [SELECT id,Raw_Material_Assigned__c FROM Product2 WHERE id in: prodIds];
            for(Product2 pro : products){
            if(pro.Raw_Material_Assigned__c != null){
            Material__c toUpdate = new Material__c();
            if(materialsToUpdate.get(pro.Raw_Material_Assigned__c) != null)
            toUpdate = materialsToUpdate.get(pro.Raw_Material_Assigned__c);
            toUpdate.id = pro.Raw_Material_Assigned__c;
            toUpdate.Total_LF_on_Sales_Orders2__c = prodIdToQtyOnSalesOrder.get(pro.Id);
            materialsToUpdate.put(pro.Raw_Material_Assigned__c,toUpdate);
            }
            }
            **/
            
            if(materialsToUpdate.size()>0)
                update materialsToUpdate.values();
            if(prodIdsInput.size()>0 && !test.isRunningTest() && !System.isFuture() && !System.isBatch())CoilRequirementTriggerHandler.forceUpdateProduct(prodIdsInput,'update');
        }
    }
    
    public static void forceUpdateRFQs(Set<ID> rfqIds){
        List<Shipment__c> rfqs = [SELECT id,Total_Weight_of_the_Load__c,(SELECT id,Total_Estimated_Weight__c FROM Order_Line_Items__r) FROM Shipment__c WHERE id IN :rfqIds];
        for(Shipment__c rfq: rfqs){ Decimal totalWeight = 0;
            for(Order_Line_Item__c oli :rfq.Order_Line_Items__r){
                if(oli.Total_Estimated_Weight__c != null)  totalWeight = totalWeight + oli.Total_Estimated_Weight__c;
            }
            rfq.Total_Weight_of_the_Load__c = totalWeight;
        }
        if(rfqs.size()>0){update rfqs;
        }
    }
    public static void forceUpdateOrder(Set<ID> orderIds){
        List<Order> orders = [SELECT id,Order_Approved__c  FROM Order WHERE id IN :orderIds];
        List<Order> ordersToUpdate = new List<Order>();
        for(Order ord: orders){
            if(ord.Order_Approved__c){ ord.Order_Approved__c = false;
                ord.Confirmation_Email_Sent__c = null; ordersToUpdate.add(ord);            
            }
        }
        if(ordersToUpdate.size()>0){
            // update ordersToUpdate;
        }
    }
    public static void forceUpdateSDGs(Set<ID> SDGsId){
        List<Shipment_Delivery_Group__c> sdgs = [SELECT id,Longest_Length_in_This_Group__c,(SELECT id, Total_Length_in_Inches__c, Total_Estimated_Weight__c, Line_Item_Total__c, Item_Ordered__c FROM Order_Line_Items__r) FROM Shipment_Delivery_Group__c WHERE id IN :SDGsId];
        for(Shipment_Delivery_Group__c sdg: sdgs){
            Decimal longestLength = 0; Decimal totalWeight = 0; Decimal freightSalesPrice = 0;
            for(Order_Line_Item__c oli :sdg.Order_Line_Items__r){
                if(oli.Total_Length_in_Inches__c > longestLength) longestLength = oli.Total_Length_in_Inches__c;
                if(oli.Total_Estimated_Weight__c != null) totalWeight = totalWeight + oli.Total_Estimated_Weight__c;
                if(oli.Item_Ordered__c != null && oli.Item_Ordered__c.contains('Freight') && oli.Line_Item_Total__c != null)  freightSalesPrice = freightSalesPrice + oli.Line_Item_Total__c;
            }
            sdg.Longest_Length_in_This_Group__c = longestLength; sdg.Drop_Group_Weight__c = totalWeight; sdg.Freight_Sales_Price_in_this_Group__c = freightSalesPrice;
        }
        if(sdgs.size()>0){update sdgs;
        }
    }

    public static void requiredRoofPitch(List<Order_Line_Item__c> newOLI, Map<Id, Order_Line_Item__c> oldOLI) {
        List<task> tasks = new List<Task>();

        for (Order_Line_Item__c oli : newOLI) {
            boolean isNew = oldOLI == null;
            
            if (isNew && string.isNotBlank(oli.Order__c) &&
                string.isNotBlank(oli.ProductID__c) &&
                oli.Product_Requires_Roof_Pitch__c && oli.Work_Order_Number__c != null) {
                    if (string.isBlank(oli.Roof_pitch__c)){
                        Task theTask = new Task(); theTask.Subject = 'Order Line Item needs roof pitch';
                        theTask.ActivityDate = system.today(); theTask.WhatId = oli.id;
                        theTask.OwnerId = oli.CreatedById;
                        tasks.add(theTask);
                    }
                } else if(!isNew && string.isNotBlank(oli.Order__c) &&
                          string.isNotBlank(oli.ProductID__c) &&
                          oli.Product_Requires_Roof_Pitch__c && oli.Work_Order_Number__c != null && oli.Work_Order_Number__c != oldOLI.get(oli.id).Work_Order_Number__c){
                              if (string.isBlank(oli.Roof_pitch__c)){ Task theTask = new Task();
                                  theTask.Subject = 'Order Line Item needs roof pitch';
                                  theTask.ActivityDate = system.today();
                                  theTask.WhatId = oli.id; theTask.OwnerId = oli.CreatedById;
                                  tasks.add(theTask);
                              }
                          }
            
        }
        Database.DMLOptions notifyOption = new Database.DMLOptions();
        notifyOption.EmailHeader.triggerUserEmail = true;
        if(tasks.size()>0){  Database.insert(tasks, notifyOption);
        }
        
        
    }
    
 /**
 * @MethodName:AfterInsertUpdateOrderStatus
 * @Purpose:After Insert Get all Order and Order line items and update Order status
 * @Parameter:List<Order_Line_Item__c> newOrderLineItemList
 * @Return:none
 * @Update: Colby Flye updated to include new status of Partially picked up.
 **/   
public static void AfterInsertUpdateOrderStatus(List<Order_Line_Item__c> newOrderLineItemList){
    Set<String> endStateStatus = new Set<String>{'Picked Up Or Delivered','Not Applicable','CANCELLED','RETURNED'};
    Set<Id> orderIds = new  Set<Id>();
    List<Order> orderListToUpdate = new List<Order>();  
     
    if (newOrderLineItemList != null) {
        for (Order_Line_Item__c orderLineItem : newOrderLineItemList) {
            if(orderLineItem.Order_Line_WO_Status__c == 'Picked Up Or Delivered'){
                orderIds.add(orderLineItem.Order__c);
            }
        }
        
        // Get Order Line Items
        List<Order> orderList = [SELECT Id, Name, Status, (SELECT Id, Order_Line_WO_Status__c FROM Order_Line_Items__r) FROM Order WHERE Id IN: orderIds];
        if(orderList.isEmpty()){return;}
        for (Order order : orderList) {
            if (order.Order_Line_Items__r != null && order.Order_Line_Items__r.size() > 0) {
                Boolean allPickedUp = true;
                Boolean anyPickedUp = false;
                Boolean anyCompleted = false;
                //Set 
                for (Order_Line_Item__c orderItem : order.Order_Line_Items__r) {
                    if(!endStateStatus.contains(orderItem.Order_Line_WO_Status__c)){
                        allPickedUp = false;
                    }

                    if (orderItem.Order_Line_WO_Status__c == 'Picked Up Or Delivered') {
                        anyPickedUp = true;
                    }
                }

                if (allPickedUp) {
                    order.Status = 'Picked Up / Delivered';
                } else if (anyPickedUp) {
                    order.Status = 'Partially Picked Up';
                } 
                orderListToUpdate.add(order);
            }
        }
        
        if (!orderListToUpdate.isEmpty()) {
            // Update Order
            update orderListToUpdate;
        }
    }          
}

 
/**
 * @MethodName:AfterUpdateUpdateOrderStatus
 * @Purpose:After update Get all Order and Order line items related to PackagingSlip and update Order status
 * @Parameter:List<Order_Line_Item__c> newPackagingSlip,Map<Id, Order_Line_Item__c> oldOrderLineItemMap
 * @Return:none
 **/   
 public static void AfterUpdateUpdateOrderStatus(List<Order_Line_Item__c> newOrderLineItemList,Map<Id, Order_Line_Item__c> oldOrderLineItemMap){
    Set<String> endStateStatus = new Set<String>{'Picked Up Or Delivered','Not Applicable','CANCELLED','RETURNED'};
    Set<Id> OrderIds=new  Set<Id>();
    List<Order> orderListToUpdate=new List<Order>();  
     
     if(newOrderLineItemList!=null && oldOrderLineItemMap!=null ){
         for(Order_Line_Item__c orderLineItem:newOrderLineItemList){
             if(oldOrderLineItemMap.get(orderLineItem.Id).Order_Line_WO_Status__c != orderLineItem.Order_Line_WO_Status__c && orderLineItem.Order_Line_WO_Status__c == 'Picked Up Or Delivered'){ OrderIds.add(orderLineItem.Order__c);
             }
         }
         System.debug('OrderIds'+OrderIds);
         
         if(OrderIds!=null){
         //Get Order Line Items
           List<Order> orderList = [SELECT Id, Name,Status, (SELECT Id, Order_Line_WO_Status__c FROM Order_Line_Items__r) FROM Order WHERE Id IN:OrderIds];
           
           //System.debug('orderList'+orderList);
           System.debug('orderList'+orderList);
          
           for(Order order:orderList){              
              if(order.Order_Line_Items__r!=null && order.Order_Line_Items__r.size()>0){  
                    Boolean allPickedUp = true;
                    Boolean anyPickedUp = false;
                    Boolean anyCompleted = false;

                    for (Order_Line_Item__c orderItem : order.Order_Line_Items__r) {
                        if(!endStateStatus.contains(orderItem.Order_Line_WO_Status__c)){
                            allPickedUp = false;
                        }
    
                        if (orderItem.Order_Line_WO_Status__c == 'Picked Up Or Delivered') {
                            anyPickedUp = true;
                        }
                    }
    
                    if (allPickedUp) {
                        order.Status = 'Picked Up / Delivered';
                    } else if (anyPickedUp) {
                        order.Status = 'Partially Picked Up';
                    } 
                    orderListToUpdate.add(order);
               }
           }
         
         if(orderListToUpdate!=null){
             System.debug('orderListToUpdate'+orderListToUpdate);
             //Update Order
             update orderListToUpdate;
         }
     }          
   }
 }
    
    
    

/*public static void PieceMarkUpdate(List<Order_Line_Item__c> newOLI, Map<Id, Order_Line_Item__c> oldOLI) {
        List<String> pieceMarks = new list<String> {'*** PIECE MARK' , '***PIECE MARK' , 'PIECE MARK'};
        string formattedPiece = '*** PIECE MARK: {0} ***';

        for (Order_Line_Item__c oli: newOLI ){
            if (string.isNotBlank(oli.Piece_Mark__c) &&
                    (oldOLI== null || (oldOLI.get(oli.id).Piece_Mark__c != oli.Piece_Mark__c))){


                System.debug(OLI);
                List<Object> newPieceMark = new List<Object> {oli.Piece_Mark__c};

                list<string> description = new List<String>();
                if(OLI.Order_Line_Description__c!= null) {
                    description.addAll( OLI.Order_Line_Description__c.split('\n'));
                }

                System.debug(description);
                integer position = 0;

                Boolean found=false;
                for(string piecemark: pieceMarks) {
                    system.debug(piecemark);
                    if (!found) {
                        found = description.contains(piecemark);
                        if (found) {
                            break;
                        }
                    }
                }



                for (string s : description) {
                    System.debug(s);
                    found = false;
                    for (string piecemark : pieceMarks) {
                        found = s.startsWith(piecemark);
                        break;
                    }
                    if (found) {
                        description[position] = String.format(formattedPiece,newPieceMark);
                        break;
                    }
                    position++;
                }
                if (!found){
                    description.add(String.format(formattedPiece,newPieceMark));
                }

                System.debug(description);
                oli.Order_Line_Description__c = '';
                for(string s: description) {
                    oli.Order_Line_Description__c = oli.Order_Line_Description__c + s + '\n' ;
                }
            }
        }

    }*/

    public static void CheckForExpediteFee(List<Order_Line_Item__c> oliList){
        //List<Order> newOrders, Map<Id, Order> oldOrders, Map<Id, Order_Line_Item__c> orderIdToOLIMap
        System.debug('CheckForExpediteFee called');
        Set<Id> orderIds = new Set<Id>();
        for(Order_Line_Item__c oli : oliList){
            orderIds.add(oli.Order__c);
        }
        List<Order> orders = [SELECT Id, Order_Projected_Due_Date__c, Order_Due_Date__c FROM Order WHERE Id IN: orderIds];
        if(orders.isEmpty()){return;} 
        List<Order_Line_Item__c> existingExpeditedFees = [SELECT Id, ProductID__r.Name, Order__c, Work_Order_Number__c, Invoiced__c  FROM Order_Line_Item__c WHERE Order__c IN: orderIds AND ProductId__r.Name = 'EXPEDITE FEE'];
        System.debug(existingExpeditedFees);
        Map<Id, Order_Line_Item__c> orderIdToOLIMap = new Map<Id, Order_Line_Item__c>();
        if(existingExpeditedFees.size() > 0){
            for(Order_Line_Item__c fee : existingExpeditedFees){
                orderIdToOLIMap.put(fee.Order__c, fee);
            }
        }
        list<Order_Line_Item__c> expeditedFees = new List<Order_Line_Item__c>();
        List<Task> newTaskList = new List<Task>();
        List<Order_Line_Item__c> deleteFeeList = new List<Order_Line_Item__c>();
        String reviewer = System.Label.Expedited_Fee_Review_User;
        String expeditedFeeProductId = System.Label.Expedited_Fee_Product_Id;
        String expeditedFeeMaterialId = System.Label.Expedited_Fee_Material_Id;
        if(test.isRunningTest()){
            List<Product2> expeditedFeeProductList = [SELECT Id FROM Product2 WHERE Name =: 'EXPEDITE FEE'];
            if(expeditedFeeProductList.isEmpty()){return;}
            Product2 expeditedFeeProduct = expeditedFeeProductList[0];
            List<Material__c> expeditedFeeMaterialList = [SELECT Id FROM Material__c WHERE Name =: 'EXPEDITE FEE'];
            if(expeditedFeeMaterialList.isEmpty()){return;}
            Material__c expeditedFeeMaterial = expeditedFeeMaterialList[0];
            expeditedFeeProductId = expeditedFeeProduct.Id;
            expeditedFeeMaterialId = expeditedFeeMaterial.Id;
        }
        User reviewUser = [SELECT Id, Name FROM USER WHERE Name =: reviewer LIMIT 1];
        System.debug(reviewUser);
        if(expeditedFeeProductId != null && expeditedFeeMaterialId != null){
            for(Order o : orders){
                System.debug('Projected due date is ' + o.Order_Projected_Due_Date__c);
                System.debug('Order_Due_Date__c is ' + o.Order_Due_Date__c);
                System.debug('orderIdToOLIMap is ' + orderIdToOLIMap);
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
                    System.debug(orderIdToOLIMap);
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
            System.debug('Will delete expedite fee ' + deleteFeeList);
            delete deleteFeeList;
        }
        if(newTaskList.size() > 0){
            insert newTaskList;
        }
        
    }

    public static void ApplyBulkDiscounts(List<Order_Line_Item__c> newList, Map<Id, Order_Line_Item__c> oldMap) {

        Set<Id> orderIds = new Set<Id>();
        for (Order_Line_Item__c newOLI : newList) {
            if (oldMap == null) {
                if (newOLI.Total_Length_in_Inches__c != null && newOLI.Num_Qty_of_Pieces__c != null && newOLI.ProductID__c != null) {
                    orderIds.add(newOLI.Order__c);
                }
            } else {
                Order_Line_Item__c oldOLI = oldMap.get(newOLI.Id);
                Boolean somethingChanged = newOLI.Total_Length_in_Inches__c != oldOLI.Total_Length_in_Inches__c || 
                                           newOLI.Num_Qty_of_Pieces__c != oldOLI.Num_Qty_of_Pieces__c || 
                                           newOLI.ProductID__c != oldOLI.ProductID__c;
                if (somethingChanged) {
                    orderIds.add(newOLI.Order__c);
                }
            }
        }

        if (orderIds.size() > 0) {
            ApplyBulkDiscounts(orderIds);
        }
    }
    public static void ApplyBulkDiscounts(Set<Id> orderIds) {
                            
        // Extract discount metadata
        Map<String, List<Bulk_Discount__mdt>> discountsMap = new Map<String, List<Bulk_Discount__mdt>>();
        for (Bulk_Discount__mdt mdt : Bulk_Discount__mdt.getAll().values()) {
            if (!discountsMap.containsKey(mdt.Product_Family__c)) {
                discountsMap.put(mdt.Product_Family__c, new List<Bulk_Discount__mdt>());
            }
            discountsMap.get(mdt.Product_Family__c).add(mdt);
        }

        // Extract orders with line items
        List<Order> orders = [SELECT Id, CreatedBy.ContactId, Quote.CreatedBy.ContactId,
                                    (SELECT Id, Total_Length_in_Inches__c, Num_Qty_of_Pieces__c, Discount__c,
                                            ProductID__r.Family, ProductID__r.Raw_Material_Assigned__c
                                        FROM Order_Line_Items__r WHERE Clearance_Product__c = null)
                                FROM Order WHERE Id IN :orderIds];

        // List of line items we will update
        List<Order_Line_Item__c> olisToUpdate = new List<Order_Line_Item__c>();

        for (Order order : orders) {

            if (order.CreatedBy.ContactId != null || order.Quote?.CreatedBy.ContactId != null || Test.isRunningTest()) {
                // Group the items by material
                Map<Id, List<Order_Line_Item__c>> lineItemsMap = new Map<Id, List<Order_Line_Item__c>>();

                for (Order_Line_Item__c oli : order.Order_Line_Items__r) {
                    if (oli.ProductID__r?.Family != null && oli.ProductID__r?.Raw_Material_Assigned__c != null) {
                        if (!lineItemsMap.containsKey(oli.ProductID__r.Raw_Material_Assigned__c)) {
                            lineItemsMap.put(oli.ProductID__r.Raw_Material_Assigned__c, new List<Order_Line_Item__c>());
                        }
                        lineItemsMap.get(oli.ProductID__r.Raw_Material_Assigned__c).add(oli);
                    }
                }

                // For each material
                for (Id materialId : lineItemsMap.keySet()) {

                    string family = lineItemsMap.get(materialId)[0].ProductID__r.Family;
                    system.debug(family);
                    // If there are discounts for this family
                    if (discountsMap.containsKey(family)) {

                        // Calculate the total number of feet
                        decimal total = 0;
                        for (Order_Line_Item__c oli : lineItemsMap.get(materialId)) {
                            decimal current = (oli.Num_Qty_of_Pieces__c == null ? 0 : oli.Num_Qty_of_Pieces__c) *
                                            (oli.Total_Length_in_Inches__c == null ? 0 : oli.Total_Length_in_Inches__c / 12);
                            total += current;
                        }
                        System.debug(total);
                        // Find a discount percent to use
                        Bulk_Discount__mdt discountUsed = null;
                        for (Bulk_Discount__mdt mdt : discountsMap.get(family)) {
                            if (mdt.Linear_Feet__c <= total) {
                                if (discountUsed == null || mdt.Linear_Feet__c > discountUsed.Linear_Feet__c) {
                                    discountUsed = mdt;
                                }
                            }
                        }
                        system.debug(discountUsed);
                        // Which line items need to be updated?
                        if (discountUsed != null) {
                            for (Order_Line_Item__c oli : lineItemsMap.get(materialId)) {
                                if (oli.Discount__c != discountUsed.Discount__c) {
                                    oli.Discount__c = discountUsed.Discount__c;
                                    olisToUpdate.add(oli);
                                }
                            }
                        }
                    }
                }
            }
        }

        if (olisToUpdate.size() > 0) {
            update olisToUpdate;
        }
    }
    public static void setFieldsOnBundleLineItems(List<Order_Line_Item__c> newOLI, Map<Id, Order_Line_Item__c> oldMap) {
        Set<Id> relevantOLIIds = new Set<Id>();
        for(Order_Line_Item__c item : newOLI){
            if(item.Order_Line_Description__c != oldMap.get(item.Id).Order_Line_Description__c){
                relevantOLIIds.add(item.Id);
            }
        }
        if(relevantOLIIds.size() > 0){
            BundleLineItemTriggerHandler.setFieldsFromOrderLineItem(null, null, relevantOLIIds);
        }
    }
    private static void setFieldsOnBundle(List<Order_Line_Item__c> newOLI, Map<Id, Order_Line_Item__c> oldMap) {
        Set<Id> relevantOLIIds = new Set<Id>();
        for(Order_Line_Item__c item : newOLI){
            // look for changes on all fields that contribute to formula in Total_Length_in_Inches__c
            if(item.Length_Inches__c != oldMap.get(item.Id).Length_Inches__c ||
               item.Length_Feet__c != oldMap.get(item.Id).Length_Feet__c ||
               item.Length_Fraction_of_an_Inch__c != oldMap.get(item.Id).Length_Fraction_of_an_Inch__c){
                relevantOLIIds.add(item.Id);
            }
        }
        if(relevantOLIIds.isEmpty()){ return; }
        List<Bundle_Line_Item__c> bundleLineItems = [SELECT Id, Bundle__c
                                                        FROM Bundle_Line_Item__c 
                                                        WHERE Order_Line_Item__c IN :relevantOLIIds];
        if(bundleLineItems.size() > 0){
            BundleLineItemTriggerHandler.setMachineFieldsOnBundle(bundleLineItems, null, null);
        }
    }
}