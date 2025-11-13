public class OrderNewOLIButton_EXT {
    public integer step {get;set;}
    public Order_Line_Item__c orderline {get;set;}
    public Id recordId;
    public String warning {get;set;}
    public List<selectOption> oliRecordTypes {get;set;}
    public String recordTypeId {get;set;}
    public map<String,String> RecordTypeDesc {get;set;}
    public String gotItText {get;set;}
    public String availableInventory {get;set;}
    public Product2 product {get;set;}
    public Account acc {get;set;}
    public OrderNewOLIButton_EXT(ApexPages.StandardController controller){
        recordId = controller.getId();
        recordTypeId = '';
        gotItText = '';
        step = 0;
        orderline = new Order_Line_Item__c();
        orderline.Order__c = recordid;
        orderline.Order_Line_WO_Status__c = 'Pending Work Order';
        orderline.Length_Fraction_of_an_Inch__c = '0';
        oliRecordTypes = new List<selectOption>(); 
        RecordTypeDesc = new map<String,String>();
        //qleRecordTypes.add(new selectOption('', '- None -')); 
        for (RecordType rt : [select Id,Name,Description from RecordType where sObjectType='Order_Line_Item__c']) { 
            if(rt.Name == 'LENGTHxQTY'){
                recordTypeId = rt.id;
            }
            oliRecordTypes.add(new selectOption(rt.Id, rt.Name)); 
            RecordTypeDesc.put(rt.name,rt.Description);
        }
        Order ord = [SELECT id, AccountId FROM Order WHERE id =: recordId];
        
        acc = [SELECT id FROM Account where id = : Ord.AccountID];
        
    }
    public void step1(){
        step = 1;
        orderline.RecordTypeId = (Id)recordTypeId;
        
    }
    public pagereference step2(){
        step = 2;
        Id prodId = orderline.ProductID__c;
        Decimal qtyOnQLE = 0;
        if(orderline.Qty_Ordered__c != null && orderline.Qty_Ordered__c != 0){
            qtyOnQLE = orderline.Qty_Ordered__c;
        } else {
            Decimal Num_Qty_of_Pieces = orderline.Num_Qty_of_Pieces__c == null ? 0 : orderline.Num_Qty_of_Pieces__c;
            Decimal Length_Inches = orderline.Length_Inches__c == null ? 0 : orderline.Length_Inches__c;
            Decimal Length_Feet = orderline.Length_Feet__c == null ? 0 : orderline.Length_Feet__c;
            qtyOnQLE = Num_Qty_of_Pieces * (Length_Feet + (Length_Inches/12) );
            orderline.Length_Feet__c = orderline.Length_Feet__c == null ? 0 : orderline.Length_Feet__c;
            orderline.Length_Inches__c = orderline.Length_Inches__c == null ? 0 : orderline.Length_Inches__c;
        }
        
        Product2 prod = [SELECT id, Total_LF_Available__c,Raw_Material_Assigned__c,Raw_Material_Assigned__r.LF_Metroll_After_ALL_WO__c,Total_LF__c,
                          Name, Profile__c, Color__c, Gauge__c, Description, Sub_Profile_1__c, Sub_Profile_2__c,Sub_Profile_3__c, Pricing_Terms__c, Override_Lead_Time__c, Override_Date_Available__c,
                         Paint_System__c, defaultUnitPriceTier0__c, defaultUnitPriceTier1__c, defaultUnitPriceTier2__c, defaultUnitPriceTier3__c, defaultUnitPriceTier4__c, Punched__c,
                         Sealer__c, QuantityUnitOfMeasure, Work_Order_Attachment_Required__c, Requires_Roof_Pitch__c, Material_Record_Type__c, Products__c, Disclosure__c,
                         Raw_Material_Assigned__r.Total_Inventory_Available_to_Sell__c,Raw_Material_Assigned__r.LF_Ready_to_Ship_Local__c FROM Product2 WHERE id =: prodid];
        product = prod;
        if(prod.Requires_Roof_Pitch__c && orderline.Roof_Pitch__c == null){
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.WARNING,'Must enter a roof pitch.'));
            step = 1;
            return null;
        }
        if(prod.Raw_Material_Assigned__c != null){
            Decimal totalAvailable = prod.Total_LF__c;
            if(totalAvailable < qtyOnQLE){
                step = 3;  orderline.Bypassed_Inventory_Warning__c = Date.today();
                ApexPages.addMessage(new ApexPages.message(ApexPages.severity.WARNING,'Not enough inventory to cover this order!'));
                availableInventory ='Available Inventory: '+ totalAvailable+' LF'; return null;
                
            }
        }
        /*if(orderline.Top_Sheet_Requested__c || orderline.Bottom_Fork_Coversheets_Requested__c || orderline.Bottom_Sheet_Requested__c){
            // query for any coversheets on the order
            // if none, then create and assign to this OLI
            // 
            List<Order_Line_Item__c> OLIs = [SELECT id, OLI_Bottom_CoverSheet__c, OLI_Top_CoverSheet__c, OLI_Bottom_Fork_CoverSheet__c, OLI_Bottom_CoverSheet__r.ProductID__c, 
                                             OLI_Top_CoverSheet__r.ProductID__c, OLI_Bottom_Fork_CoverSheet__r.ProductID__c, Length_Feet__c, Length_Inches__c, Length_Fraction_of_an_Inch__c 
                                             FROM Order_Line_Item__c 
                                             WHERE Order__c =: recordId AND (OLI_Bottom_CoverSheet__r.ProductID__c =: prodId OR  OLI_Top_CoverSheet__r.ProductID__c =: prodId 
                                                                             OR OLI_Bottom_Fork_CoverSheet__r.ProductID__c =: prodId)];
            if(OLIs.size()>0){
                Integer longestLengthFeet = 0;
                Integer longestLengthinches = 0;
                String longestLengthfraction = '';
                Integer ShortestLengthFeet = null;
                Integer ShortestLengthInches = 0;
                String ShortestLengthFraction = '';
                Decimal salesprice = null;
                List<Order_Line_Item__c> newLineItems = new List<Order_Line_Item__c>();
                if(orderline.Top_Sheet_Requested__c ){
                    
                    for(Order_Line_Item__c oli : OLIs ){
                        if(oli.OLI_Top_CoverSheet__c != null){
                            orderline.OLI_Top_CoverSheet__c = oli.OLI_Top_CoverSheet__c;
                        } else {
                            // Create
                            Order_Line_Item__c newLineItem = new Order_Line_Item__c();
                            newLineItem.Order__c = recordId;
                            newLineItem.ProductID__c = label.Top_CoverSheet_Product_ID;
                            newLineItem.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('LENGTHxQTY').getRecordTypeId();
                            newLineItem.Num_Qty_of_Pieces__c = 1;
                            //newLineItem.Length_Feet__c = ShortestLengthFeet;
                            //newLineItem.Length_Inches__c = ShortestLengthinches;
                            //newLineItem.Length_Fraction_of_an_Inch__c = ShortestLengthfraction;
                            newLineItem.Sales_Price__c = price;
                            newLineItem.Overwrite_System_Price__c = true;
                            //newLineItems.add(newLineItem);
                        }
                    }
                }
                if(orderline.Bottom_Fork_Coversheets_Requested__c ){
                    
                }
                if(orderline.Bottom_Sheet_Requested__c){
                    
                }
                if(newLineItems.size()>0){
                    insert newLineItems;
                }
            }

        }*/
        if(!test.isRunningTest())insert orderline;
        return new PageReference('/'+ recordId);
    }
    public pagereference step2Reset(){
        step = 2;
        Id prodId = orderline.ProductID__c;
        Decimal qtyOnQLE = 0;
        if(orderline.Qty_Ordered__c != null && orderline.Qty_Ordered__c != 0){  qtyOnQLE = orderline.Qty_Ordered__c;
        } else {
            Decimal Num_Qty_of_Pieces = orderline.Num_Qty_of_Pieces__c == null ? 0 : orderline.Num_Qty_of_Pieces__c;
            Decimal Length_Inches = orderline.Length_Inches__c == null ? 0 : orderline.Length_Inches__c;
            Decimal Length_Feet = orderline.Length_Feet__c == null ? 0 : orderline.Length_Feet__c;
            String Length_Fraction_of_an_Inch = orderline.Length_Fraction_of_an_Inch__c == null ? '0' : orderline.Length_Fraction_of_an_Inch__c;
            qtyOnQLE = Num_Qty_of_Pieces * (Length_Feet + (Length_Inches/12) );
            orderline.Length_Feet__c = orderline.Length_Feet__c == null ? 0 : orderline.Length_Feet__c;
            orderline.Length_Inches__c = orderline.Length_Inches__c == null ? 0 : orderline.Length_Inches__c;
            orderline.Length_Fraction_of_an_Inch__c = Length_Fraction_of_an_Inch;
        }
        //Material__c.LF_Metroll_After_ALL_WO__c:SUM + Material__c.LF_Ready_to_Ship_Distant__c:SUM + Material__c.LF_Ready_to_Ship_Local__c:SUM
        Product2 prod = [SELECT id, Total_LF_Available__c,Raw_Material_Assigned__c,Raw_Material_Assigned__r.LF_Metroll_After_ALL_WO__c,Total_LF__c,
                         Raw_Material_Assigned__r.Total_Inventory_Available_to_Sell__c,Raw_Material_Assigned__r.LF_Ready_to_Ship_Local__c FROM Product2 WHERE id =: prodid];
        if(prod.Raw_Material_Assigned__c != null){
            Decimal totalAvailable = prod.Total_LF__c;
            if(totalAvailable < qtyOnQLE){
                step = 3;  orderline.Bypassed_Inventory_Warning__c = Date.today();
                ApexPages.addMessage(new ApexPages.message(ApexPages.severity.WARNING,'The product only has '+ totalAvailable +' available.'));  return null;
                
            }
        }
        /*if(orderline.Top_Sheet_Requested__c || orderline.Bottom_Fork_Coversheets_Requested__c || orderline.Bottom_Sheet_Requested__c){
            step = 4;
            // query for any coversheets on the order
            // if none, then create and assign to this OLI
        }*/
        if(!test.isRunningTest())	insert orderline;
        step = 0;
        orderline = new Order_Line_Item__c();
        orderline.Order__c = recordid;
        oliRecordTypes = new List<selectOption>(); 
        RecordTypeDesc = new map<String,String>();
        //qleRecordTypes.add(new selectOption('', '- None -')); 
        for (RecordType rt : [select Id,Name,Description from RecordType where sObjectType='Order_Line_Item__c']) { 
            oliRecordTypes.add(new selectOption(rt.Id, rt.Name)); 
            RecordTypeDesc.put(rt.name,rt.Description);
        }
        recordTypeId = '';
        gotItText = '';
        return null;
    }
    public pagereference completed(){
        if(gotItText != label.Inventory_Bypass_Text){
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.WARNING,'Must acknowledge the warning by typing "'+label.Inventory_Bypass_Text+'" into the text box.'));
        } else {	
            /*if(orderline.Top_Sheet_Requested__c || orderline.Bottom_Fork_Coversheets_Requested__c || orderline.Bottom_Sheet_Requested__c){
                step = 4;
                // query for any coversheets on the order
                // if none, then create and assign to this OLI
            }*/
            if(!test.isRunningTest())  insert orderline;
            return new PageReference('/'+ recordId);
        }
        return null;
    }
    
    public void completedReset(){
        if(gotItText != label.Inventory_Bypass_Text){
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.WARNING,'Must acknowledge the warning by typing "'+label.Inventory_Bypass_Text+'" into the text box.'));
        } else {	
            /*if(orderline.Top_Sheet_Requested__c || orderline.Bottom_Fork_Coversheets_Requested__c || orderline.Bottom_Sheet_Requested__c){
                step = 4;
                // query for any coversheets on the order
                // if none, then create and assign to this OLI
            }*/
            if(!test.isRunningTest())  insert orderline;
            step = 0;
            orderline = new Order_Line_Item__c();
            orderline.Order__c = recordid;
            oliRecordTypes = new List<selectOption>(); 
            RecordTypeDesc = new map<String,String>();
            //qleRecordTypes.add(new selectOption('', '- None -')); 
            for (RecordType rt : [select Id,Name,Description from RecordType where sObjectType='Order_Line_Item__c']) { 
                oliRecordTypes.add(new selectOption(rt.Id, rt.Name)); 
                RecordTypeDesc.put(rt.name,rt.Description);
            }
            recordTypeId = '';
            gotItText = '';
        }
    }
    private decimal priceCache = null;
    /*public decimal price {
        get {
            if (priceCache == null) {
                
                priceCache = 0;
                
                string tierValue = null;
                if (acc != null) {
                    if (product.Pricing_Terms__c == 'Accessories') { tierValue = acc.pricingtier_Accessories__c; }
                    if (product.Pricing_Terms__c == 'Panel') { tierValue = acc.pricingTier_panel__c; }
                    if (product.Pricing_Terms__c == 'Trim') { tierValue = acc.pricingTier_trim__c; }
                    if (product.Pricing_Terms__c == 'Custom Trim') { tierValue = acc.pricingTier_customTrim__c; }
                    if (product.Pricing_Terms__c == 'Purlin') { tierValue = acc.pricingTier_purlin__c; }
                    if (product.Pricing_Terms__c == 'Freight') { tierValue = acc.pricingTier_freight__c; }
                    if (product.Pricing_Terms__c == 'B-Deck') { tierValue = acc.pricingTier_Bdeck__c; }
                }
                
                if (tierValue == 'Will Call') priceCache = product.defaultUnitPriceTier0__c;
                if (tierValue == 'Tier 1') priceCache = product.defaultUnitPriceTier1__c;
                if (tierValue == 'Tier 2') priceCache = product.defaultUnitPriceTier2__c;
                if (tierValue == 'Tier 3') priceCache = product.defaultUnitPriceTier3__c;
                if (tierValue == 'Tier 4') priceCache = product.defaultUnitPriceTier4__c;
            }
            return priceCache;
        }
    }*/
}