public class BulkOLIsCSVHelper {

    private static Map<String, CSV_OLI_Mapping__mdt> mappingMdtsPrivate;
    public static Map<String, CSV_OLI_Mapping__mdt> mappingMdts {
        get {
            if (mappingMdtsPrivate == null) {
                mappingMdtsPrivate = new Map<String, CSV_OLI_Mapping__mdt>();
                for (CSV_OLI_Mapping__mdt mappingMdt : [SELECT Id, CSV_Column__c, OLI_Field_API__c, Type__c,
                                                                    (SELECT CSV_Value__c, Salesforce_Value__c FROM CSV_OLI_Field_Mappings__r)
                                                                FROM CSV_OLI_Mapping__mdt WHERE Object__c = 'Order']) {
                    mappingMdtsPrivate.put(mappingMdt.CSV_Column__c, mappingMdt);
                }
            }
            return mappingMdtsPrivate;
        }
    }

    public static List<Order_Line_Item__c> BuildOLIs(List<Map<String, String>> csvMapList, id recordid,Integer batchGroup) {

        List<Order_Line_Item__c> toReturn = new List<Order_Line_Item__c>();
        Set<String> productNameNotFound = new Set<String>();
        Integer lineInCSV = 1;

        for (Map<String, String> csvMap : csvMapList) {
            String prodName;
            lineInCSV++;
            Order_Line_Item__c prop = new Order_Line_Item__c();
            for (String csvKey : csvMap.keySet()) {
                if (mappingMdts.containsKey(csvKey)) {
                    CSV_OLI_Mapping__mdt mappingMdt = mappingMdts.get(csvKey);
                    if (mappingMdt.Type__c == 'Text') {
                        if(mappingMdt.OLI_Field_API__c != null)
                        	prop.put(mappingMdt.OLI_Field_API__c, csvMap.get(csvKey));
                    }
                    if (mappingMdt.Type__c == 'Number') {
                        try {
                            prop.put(mappingMdt.OLI_Field_API__c, decimal.valueOf(csvMap.get(csvKey)));
                        } catch (Exception ex) {}
                    }
                    if (mappingMdt.Type__c == 'Picklist') {
                        if (mappingMdt.CSV_OLI_Field_Mappings__r.size() == 0) {
                            prop.put(mappingMdt.OLI_Field_API__c, csvMap.get(csvKey));
                        } else {
                            for (CSV_OLI_Field_Mapping__mdt fieldMap : mappingMdt.CSV_OLI_Field_Mappings__r) {
                                if (csvMap.get(csvKey) == fieldMap.CSV_Value__c) {
                                    prop.put(mappingMdt.OLI_Field_API__c, fieldMap.Salesforce_Value__c);
                                }
                            }
                        }
                    }
                    if(mappingMdt.CSV_Column__c == 'Product Name'){
                        prodName = csvMap.get(csvKey);
                    }
                }
            }
            prop.Order__c = recordid;
            prop.Order_Line_WO_Status__c = 'Pending Work Order';
            
            if(prop.Length_Fraction_of_an_Inch__c == null)
                prop.Length_Fraction_of_an_Inch__c = '0';
            System.debug('OLI product name: ' + prodName);
            if(prop.RecordTypeId == null){
                prop.RecordTypeId = '01246000000hrgZAAQ';
                if(prop.Num_Qty_of_Pieces__c != null){
                    prop.RecordTypeId = '01246000000hrgX';
                    
                    System.debug('Custom trim: ' + prop.Custom_Trim_Bends__c);
                    if(prop.Custom_Trim_Bends__c == null || String.isEmpty((String)prop.Custom_Trim_Bends__c) || String.isBlank((String)prop.Custom_Trim_Bends__c)){
                        prop.RecordTypeId = '01246000000hrgYAAQ';
                    }
                }
            }
            if(prodName != null && !String.isBlank(prodName) && !String.isEmpty(prodName) && prodName.length()>0){
                System.debug(prodName);
                List<Product2> prod = [SELECT id, Total_LF_Available__c,Raw_Material_Assigned__c,Raw_Material_Assigned__r.LF_Metroll_After_ALL_WO__c,Total_LF__c,
                                 Raw_Material_Assigned__r.Total_Inventory_Available_to_Sell__c,Raw_Material_Assigned__r.LF_Ready_to_Ship_Local__c FROM Product2 WHERE name =: prodName];
                if(prod.size()>0){
                    prop.ProductID__c = prod[0].id;
                    Decimal qtyOnQLE = 0;
                    if(prop.Qty_Ordered__c != null && prop.Qty_Ordered__c != 0){
                        qtyOnQLE = prop.Qty_Ordered__c;
                    } else {
                        Decimal Num_Qty_of_Pieces = prop.Num_Qty_of_Pieces__c == null ? 0 : prop.Num_Qty_of_Pieces__c;
                        Decimal Length_Inches = prop.Length_Inches__c == null ? 0 : prop.Length_Inches__c;
                        Decimal Length_Feet = prop.Length_Feet__c == null ? 0 : prop.Length_Feet__c;
                        qtyOnQLE = Num_Qty_of_Pieces * (Length_Feet + (Length_Inches/12) );
                        prop.Length_Feet__c = prop.Length_Feet__c == null ? 0 : prop.Length_Feet__c;
                        prop.Length_Inches__c = prop.Length_Inches__c == null ? 0 : prop.Length_Inches__c;
                    }
                    //Material__c.LF_Metroll_After_ALL_WO__c:SUM + Material__c.LF_Ready_to_Ship_Distant__c:SUM + Material__c.LF_Ready_to_Ship_Local__c:SUM
                    toReturn.add(prop);
                }
                else{
                    productNameNotFound.add(prodName + ' On Line: ' + (lineInCSV+(batchGroup*20)));
                }
            }
            
        }
        if(productNameNotFound.size()>0){
            string body = '';
            for(String name : productNameNotFound){
                body += name + '\n\n';
            }
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new List<String> { UserInfo.getUserEmail() });//'ashley@omnivodigital.com'
            mail.setSenderDisplayName('BulkQLEs Upload Job');
            mail.setSubject('Product Names Not Found');
            mail.setUseSignature(false);
            mail.setPlainTextBody(body);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
        
        return toReturn;
    }
}