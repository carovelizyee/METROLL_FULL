public class MassDeleteCtrl {
    public List<SObject> lineItems {get;set;}
    public List<SObject> toDeleteLineItems {get;set;}
    public Id recordId {get;set;}
    public String SObjectName {get;set;}
    public String lookupField {get;set;}
    public String displayField {get;set;}
    public String sortField {get;set;}
    public integer step {get;set;}
    public integer display200 {get;set;}
    public List<String> fieldNames {get;set;}
    
    
    public MassDeleteCtrl() {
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
        fieldNames.add('Name');
        fieldNames.add('Item_Ordered__c');
        fieldNames.add(displayField);
        if(SObjectName == 'Order_Line_Item__c')
            fieldNames.add('Qty_Ordered__c');
        if(SObjectName == 'Quote_Line_Estimate__c')
            fieldNames.add('valQty__c');
        fieldNames.add('Sales_Price__c');
        if(SObjectName == 'Order_Line_Item__c')
            fieldNames.add('Line_Item_Total__c');
        if(SObjectName == 'Quote_Line_Estimate__c')
            fieldNames.add('Line_Item_Total_After_Discount__c');
        if(SObjectName == 'Order_Line_Item__c')
            fieldNames.add('Order_Line_WO_Status__c');
        
    }
    public List<SObject> getLineItems() {
        String query = 'SELECT Id, Name, Item_Ordered__c, Selected__c, Sort_Order__c, Sales_Price__c, ' + displayField;
        if(SObjectName == 'Order_Line_Item__c')
            query += ', Qty_Ordered__c, Line_Item_Total__c, Order_Line_WO_Status__c';
        if(SObjectName == 'Quote_Line_Estimate__c')
            query += ', valQty__c, Line_Item_Total_After_Discount__c';
        query += ' FROM ' + SObjectName;
        query += ' WHERE ' + lookupField + ' = :recordId';
        if(SObjectName == 'Order_Line_Item__c')
            query += ' AND Invoiced__c != true';
        query += ' ORDER BY ' + sortField;
        query += ' LIMIT 200';
        system.debug(query);
        return database.query(query);

    }
    Public Void Next200(){
        display200 = display200 + 200;
        String query = 'SELECT Id, Name, Item_Ordered__c, Selected__c, Sort_Order__c, Sales_Price__c, ' + displayField;
        if(SObjectName == 'Order_Line_Item__c')
            query += ', Qty_Ordered__c, Line_Item_Total__c, Order_Line_WO_Status__c';
        if(SObjectName == 'Quote_Line_Estimate__c')
            query += ', valQty__c, Line_Item_Total_After_Discount__c';
        query += ' FROM ' + SObjectName;
        query += ' WHERE ' + lookupField + ' = :recordId';
        if(SObjectName == 'Order_Line_Item__c')
            query += ' AND Invoiced__c != true';
        query += ' ORDER BY ' + sortField;
        query += ' LIMIT 200';
        query += ' OFFSET '+ (display200);
        system.debug(query);
        lineItems = database.query(query);
        for(SObject rec : lineItems){
            rec.put('Selected__c', false);
        }
    }
    Public Void confirm(){
        toDeleteLineItems = new List<SObject>();
        for(SObject rec : lineItems){
            if(rec.get('Selected__c') == true){
                toDeleteLineItems.add(rec);
            }
        }
        step = 1;
    }
    public PageReference deleteLines(){
        if(toDeleteLineItems.size()>0)
        	delete toDeleteLineItems;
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

}