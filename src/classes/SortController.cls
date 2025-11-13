public class SortController {
    public List<SObject> lineItems {get;set;}
    public Id recordId {get;set;}
    public String SObjectName {get;set;}
    public String lookupField {get;set;}
    public String displayField {get;set;}
    public String sortField {get;set;}
    public String[] selectedItems {get;set;}
    public String selectedItemsString {get;set;}
    public String JSONString {get;set;}
    
    
    public SortController() {
        recordId = apexpages.currentpage().getparameters().get('recordId');
        SObjectName = apexpages.currentpage().getparameters().get('SObjectName');
        lookupField = apexpages.currentpage().getparameters().get('lookupField');
        displayField = apexpages.currentpage().getparameters().get('displayField').trim();
        sortField = apexpages.currentpage().getparameters().get('sortField');
        
        system.debug('Parameters: ' + recordId + ' - ' + SObjectName + ' - ' + lookupField + ' - ' + displayField + ' - ' + sortField);
        
        lineItems = getLineItems();
        
        String s = JSON.serialize(lineItems);
        JSONString = s.ReplaceAll('\\\"', '\\\\\\\"');
        JSONString = String.escapeSingleQuotes(s);

        system.debug(JSONString);
    }
    
    public List<SObject> getLineItems() {
        String query = 'SELECT Id, Name, ' + displayField;
        query += ' FROM ' + SObjectName;
        query += ' WHERE ' + lookupField + ' = :recordId';
        query += ' ORDER BY ' + sortField;
        system.debug(query);
        return database.query(query);

    }
    
    // public List<SelectOption> getItems() {
    //     List<SelectOption> op = new List<SelectOption>();
        
    //     for(SObject p : lineItems) {
    //         op.add(new SelectOption(p.Id, p.get('Name').toString()));
    //     }

    //     return op;
    // } 
    
    public List<String> getItems() {
        List<String> op = new List<String>();
        
        for(SObject p : lineItems) {
            op.add(p.get(displayField).toString());
        }

        return op;
    } 
    
    public PageReference save() {
        system.debug('selectedItems: ' + selectedItemsString);
        selectedItems = (List<String>)JSON.deserialize(selectedItemsString, List<String>.class);
        List<String> params = new List<String>();
        
        for(String item : selectedItems) {
            params = item.split('\\|');
            system.debug(params);
            for(SObject lineItem : lineItems) {
                if(lineItem.get('Id') == params[1]) {
                    lineItem.put(sortField, Decimal.valueOf(params[2])+1);
                }
            }
        }
        
        Database.update(lineItems, false);
        
        // return null;
        return new PageReference('/'+ recordId);
    }
    
}