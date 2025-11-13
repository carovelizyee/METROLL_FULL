public class MassUpdatePricing {
    public List<SObject> lineItems {get;set;}
    public List<SObject> toUpdateLineItems {get;set;}
    public Id recordId {get;set;}
    public String SObjectName {get;set;}
    public String lookupField {get;set;}
    public String displayField {get;set;}
    public String sortField {get;set;}
    public integer step {get;set;}
    public integer display200 {get;set;}
    public List<String> fieldNames {get;set;}    
    
    public MassUpdatePricing() {
        display200 = 0;
        recordId = apexpages.currentpage().getparameters().get('recordId');
        SObjectName = apexpages.currentpage().getparameters().get('SObjectName');
        lookupField = apexpages.currentpage().getparameters().get('lookupField');
        displayField = apexpages.currentpage().getparameters().get('displayField').trim();
        sortField = apexpages.currentpage().getparameters().get('sortField');
        lineItems = getLineItems();
        for(SObject rec : lineItems){
            rec.put('Selected__c', false);
        }
        step = 0;
        fieldNames = new List<String>();
        fieldNames.add('Selected__c');
        fieldNames.add('Sort_Order__c');
        fieldNames.add(displayField);
        fieldNames.add('Num_Qty_of_Pieces__c');
        if(SObjectName == 'Order_Line_Item__c'){  fieldNames.add('Select_Different_Pricing_Tier__c');
        }
        if(SObjectName == 'Quote_Line_Estimate__c'){
            fieldNames.add('Select_Different_Price_Tier__c');
        }
        fieldNames.add('Overwrite_System_Price__c');
        fieldNames.add('Sales_Price__c');
        fieldNames.add('New_Sales_Price__c');
        setNewPrice();
        
    }
    public List<SObject> getLineItems() {
        String query = 'SELECT Id, RecordTypeId, Name, Selected__c, Sort_Order__c, Num_Qty_of_Pieces__c, Sales_Price__c, Overwrite_System_Price__c, Off_Gauge_Mother_Coil__c, New_Sales_Price__c, Custom_Trim_Material__c, ' + displayField;
        if(SObjectName == 'Quote_Line_Estimate__c'){
            query += ', Select_Different_Price_Tier__c, Product__c, valQty__c, Material_ID__c, Quote__r.AccountId, valCustomTrimBends__c, Quote__c, valCustomTrimGirth__c';
        }
        if(SObjectName == 'Order_Line_Item__c'){ query += ', Select_Different_Pricing_Tier__c, ProductID__c, Qty_Ordered__c, valMaterialID__c, Order__r.AccountId, Order__c, Custom_Trim_Bends__c, Custom_Trim_Girth__c, numCustomTrimBends__c, numCustomTrimGirth__c';
        }
        query += ' FROM ' + SObjectName;
        query += ' WHERE ' + lookupField + ' = :recordId';
        if(SObjectName == 'Order_Line_Item__c') query += ' AND Invoiced__c = False';
        query += ' ORDER BY ' + sortField;
        query += ' LIMIT 200';
        system.debug(query);
        return database.query(query);

    }
    Public Void Next200(){
        display200 = display200 + 200;
        String query = 'SELECT Id, RecordTypeId, Name, Selected__c, Sort_Order__c, Num_Qty_of_Pieces__c, Sales_Price__c, Overwrite_System_Price__c, Off_Gauge_Mother_Coil__c, New_Sales_Price__c, Custom_Trim_Material__c, ' + displayField;
        if(SObjectName == 'Quote_Line_Estimate__c'){
            query += ', Select_Different_Price_Tier__c, Product__c, valQty__c, Material_ID__c, Quote__r.AccountId, valCustomTrimBends__c, Quote__c, valCustomTrimGirth__c';
        }
        if(SObjectName == 'Order_Line_Item__c'){ query += ', Select_Different_Pricing_Tier__c, ProductID__c, Qty_Ordered__c, valMaterialID__c, Order__r.AccountId, Order__c, Custom_Trim_Bends__c, Custom_Trim_Girth__c, numCustomTrimBends__c, numCustomTrimGirth__c';
        }
        query += ' FROM ' + SObjectName;
        query += ' WHERE ' + lookupField + ' = :recordId';
        if(SObjectName == 'Order_Line_Item__c')  query += ' AND Invoiced__c = False';
        query += ' ORDER BY ' + sortField;
        query += ' LIMIT 200';
        query += ' OFFSET '+ (display200);
        system.debug(query);
        lineItems = database.query(query);
        for(SObject rec : lineItems){   rec.put('Selected__c', false);
        }
        setNewPrice();
    }
    Public Void confirm(){
        toUpdateLineItems = new List<SObject>();
        for(SObject rec : lineItems){
            if(rec.get('Selected__c') == true){ toUpdateLineItems.add(rec);
            }
        }
        step = 1;
    }
    public PageReference updateLines(){
        for(SObject rec : toUpdateLineItems){  rec.put('Sales_Price__c',rec.get('New_Sales_Price__c'));
        }
        if(toUpdateLineItems.size()>0)update toUpdateLineItems;
        return new PageReference('/'+ recordId);
    }
    public PageReference cancel(){
        return new PageReference('/'+ recordId);
    }
    Public Void selectAll(){
        for(SObject rec : lineItems){
            rec.put('Selected__c', true);
        }
    }
    public void setNewPrice(){
        Id orderRecordTypeCustomTrim = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('CUSTOMTRIM').getRecordTypeId();
        Id quoteRecordTypeCustomTrim = Schema.SObjectType.Quote_Line_Estimate__c.getRecordTypeInfosByDeveloperName().get('CUSTOMTRIM').getRecordTypeId();
        // Product Id to Product (Pricing_Terms__c)
        Map<Id, Product2> ProductMap = new Map<Id, Product2>();
        // Product Id to Material Id
        Map<Id, Id> ProductIdtoMaterialId = new Map<Id, Id>();
        // Pricing terms per product family on the account 
        Map<String, String> accountPricingTier = new Map<String,String>();
        Id AccountId;
        Set<Id> productIds = new Set<Id>();
        for(SObject rec : lineItems){
            if(SObjectName == 'Order_Line_Item__c'){
            	productIds.add((Id)rec.get('ProductID__c'));
                AccountId = (ID)rec.getSobject('Order__r').get('AccountId');
            }
            if(SObjectName == 'Quote_Line_Estimate__c'){
            	productIds.add((Id)rec.get('Product__c'));
                AccountId = (ID)rec.getSobject('Quote__r').get('AccountId');
            }
        }
        ProductMap = new Map<Id, Product2>([SELECT id, Outsourced_Product__c, Tax_Exempt__c, defaultUnitPriceTier0__c, defaultUnitPriceTier1__c,
                                   defaultUnitPriceTier2__c, defaultUnitPriceTier3__c, defaultUnitPriceTier4__c, Current_Cost_Price__c,
                                   Material_Record_Type__c, Weight_per_UM__c, Pricing_Terms__c, Does_not_require_a_workorder__c
                                   FROM Product2 WHERE id IN: productIds]);
        List<Material__c> materials = [SELECT Id, Product_Catalog_Name__c FROM Material__c WHERE Product_Catalog_Name__c IN: productIds];
        List<Account> acc = [SELECT id, pricingTier_purlin__c, pricingTier_freight__c, pricingTier_Bdeck__c,
                             pricingTier_customTrim__c, pricingTier_panel__c, pricingTier_trim__c, pricingtier_Accessories__c 
                             FROM Account WHERE ID = : AccountId];
        if(acc != null && acc.size()>0){
            accountPricingTier.put('Purlin',acc[0].pricingTier_purlin__c);
            accountPricingTier.put('Freight',acc[0].pricingTier_freight__c);
            accountPricingTier.put('Custom Trim',acc[0].pricingTier_customTrim__c);
            accountPricingTier.put('Panel',acc[0].pricingTier_panel__c);
            accountPricingTier.put('Trim',acc[0].pricingTier_trim__c);
            accountPricingTier.put('Accessories',acc[0].pricingtier_Accessories__c);
            accountPricingTier.put('B-Deck',acc[0].pricingTier_Bdeck__c);
        }
        // Custom trim pricing:
        List<Custom_Trim_Price_Matrix__c> ctrimpriceMat = [SELECT id, Name, Custom_Trim_Material__c, Labor_Cost_Per_Hour__c, Scrap_Factor__c, Substrate_Material_Cost_per_inch_foot__c, T1__c,
                                                          T2__c, T3__c, T4__c FROM Custom_Trim_Price_Matrix__c];
        Map<String,Custom_Trim_Price_Matrix__c> cTrimMatNameMap = new Map<String,Custom_Trim_Price_Matrix__c>();
        for(Custom_Trim_Price_Matrix__c mat :  ctrimpriceMat){  cTrimMatNameMap.put(mat.name, mat);
        }
        List<CustomTrimLaborMatrix__c> ctrimlaborMat = [SELECT id, Name, Bend_Value__c, Girth_End_Number__c, Girth_Range__c, Girth_Start_Number__c, Labor_Per_Hr_Factor__c
                                                        FROM CustomTrimLaborMatrix__c];
        
        for(SObject rec : lineItems){
            String productingPricingTier = '';
            String tierlevel;
            Id productId;
            if(SObjectName == 'Order_Line_Item__c'){
            	productingPricingTier = ProductMap.get(((Id)rec.get('ProductID__c'))).Pricing_Terms__c;
                productId = ((Id)rec.get('ProductID__c'));
                if(rec.get('Select_Different_Pricing_Tier__c') != null){ tierlevel = (String)rec.get('Select_Different_Pricing_Tier__c');
                } else if(rec.get('Select_Different_Pricing_Tier__c') == null){ tierlevel = accountPricingTier.get(productingPricingTier);
                }
            }
            if(SObjectName == 'Quote_Line_Estimate__c'){
                productingPricingTier = ProductMap.get(((Id)rec.get('Product__c'))).Pricing_Terms__c;
                productId = ((Id)rec.get('Product__c'));
                if(rec.get('Select_Different_Price_Tier__c') != null){ tierlevel = (String)rec.get('Select_Different_Price_Tier__c');
                } else if(rec.get('Select_Different_Price_Tier__c') == null){
                    tierlevel = accountPricingTier.get(productingPricingTier);
                }
            }
            if(rec.get('Overwrite_System_Price__c') == true){  rec.put('New_Sales_Price__c',rec.get('Sales_Price__c'));
            } 
            if(rec.get('Overwrite_System_Price__c') == false){
                if(tierlevel == 'Will Call'){  rec.put('New_Sales_Price__c',ProductMap.get(productId).defaultUnitPriceTier0__c);
                } else if(tierlevel == 'Tier 1'){  rec.put('New_Sales_Price__c',ProductMap.get(productId).defaultUnitPriceTier1__c);
                } else if(tierlevel == 'Tier 2'){  rec.put('New_Sales_Price__c',ProductMap.get(productId).defaultUnitPriceTier2__c);
                } else if(tierlevel == 'Tier 3'){  rec.put('New_Sales_Price__c',ProductMap.get(productId).defaultUnitPriceTier3__c);
                } else {  rec.put('New_Sales_Price__c',ProductMap.get(productId).defaultUnitPriceTier4__c);
                }
            }
            if(SObjectName == 'Order_Line_Item__c'){
                rec.put('Weight_per_UM__c',ProductMap.get(productId).Weight_per_UM__c);
                rec.put('valueProductBaseCost__c',ProductMap.get(productId).Current_Cost_Price__c);
                // Custom trim:
                if(rec.get('RecordTypeId') == orderRecordTypeCustomTrim){
                    System.debug((String)rec.get('Custom_Trim_Material__c') + ' (String)rec.get Custom_Trim_Material__c');
                    Custom_Trim_Price_Matrix__c cusTrimPrice = cTrimMatNameMap.get((String)rec.get('Custom_Trim_Material__c'));
                    CustomTrimLaborMatrix__c cusTrimlabor;
                    for(CustomTrimLaborMatrix__c ctlabor:  ctrimlaborMat){
                        if(ctlabor.Bend_Value__c == rec.get('numCustomTrimBends__c') && ctlabor.Girth_End_Number__c >= (Decimal)rec.get('numCustomTrimGirth__c') && ctlabor.Girth_Start_Number__c <= (Decimal)rec.get('numCustomTrimGirth__c')){
                            cusTrimlabor = ctlabor;
                        }
                    }
                    System.debug(cusTrimPrice + ' cusTrimPrice'); 
                    rec.put('valueProductBaseCost__c',((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.get('numCustomTrimGirth__c')) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c)));
                    if(tierlevel == 'Will Call'){ 
                        rec.put('New_Sales_Price__c',((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.get('numCustomTrimGirth__c')) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T1__c/100)));
                    } else if(tierlevel == 'Tier 1'){ 
                        rec.put('New_Sales_Price__c',((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.get('numCustomTrimGirth__c')) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T1__c/100)));
                    } else if(tierlevel == 'Tier 2'){
                        rec.put('New_Sales_Price__c',((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.get('numCustomTrimGirth__c')) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T2__c/100)));
                    } else if(tierlevel == 'Tier 3'){
                        rec.put('New_Sales_Price__c',((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.get('numCustomTrimGirth__c')) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T3__c/100)));
                    } else {
                        rec.put('New_Sales_Price__c',((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.get('numCustomTrimGirth__c')) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T4__c/100)));
                    }
                }
            }
            if(SObjectName == 'Quote_Line_Estimate__c'){
                rec.put('Weight_per_UM__c',ProductMap.get(productId).Weight_per_UM__c);
                rec.put('Base_Cost_Price__c',ProductMap.get(productId).Current_Cost_Price__c);
                // Custom trim:
                if(rec.get('RecordTypeId') == quoteRecordTypeCustomTrim){
                    Custom_Trim_Price_Matrix__c cusTrimPrice = cTrimMatNameMap.get((String)rec.get('Custom_Trim_Material__c'));
                    CustomTrimLaborMatrix__c cusTrimlabor;
                    for(CustomTrimLaborMatrix__c ctlabor:  ctrimlaborMat){
                        if(ctlabor.Bend_Value__c == rec.get('valCustomTrimBends__c') && ctlabor.Girth_End_Number__c >= (Decimal)rec.get('valCustomTrimGirth__c') && ctlabor.Girth_Start_Number__c <= (Decimal)rec.get('valCustomTrimGirth__c')){
                            cusTrimlabor = ctlabor;
                        }
                    }
                    rec.put('Base_Cost_Price__c',((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.get('valCustomTrimGirth__c')) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c)));
                    if(tierlevel == 'Will Call'){ 
                        rec.put('New_Sales_Price__c',((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.get('valCustomTrimGirth__c')) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T1__c/100)));
                    } else if(tierlevel == 'Tier 1'){ 
                       rec.put('New_Sales_Price__c',((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.get('valCustomTrimGirth__c')) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T1__c/100)));
                    } else if(tierlevel == 'Tier 2'){
                        rec.put('New_Sales_Price__c',((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.get('valCustomTrimGirth__c')) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T2__c/100)));
                    } else if(tierlevel == 'Tier 3'){
                        rec.put('New_Sales_Price__c',((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.get('valCustomTrimGirth__c')) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T3__c/100)));
                    } else {
                        rec.put('New_Sales_Price__c',((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.get('valCustomTrimGirth__c')) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T4__c/100)));
                    }
                }
            }
            
        }
        
        
    }
}