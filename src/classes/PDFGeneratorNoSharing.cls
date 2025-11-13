public without sharing class PDFGeneratorNoSharing {
    
    public String accountFieldName {get;set;}
    public String accountName {get;set;}
    public String objTypeName {get;set;}
    public SObjectType objType {get;set;}
    public Id recordId {get;set;}
    // public SObject record2 {get;set;}
    public string templateName {get;set;}
    public Metadata.Layout layout {get;set;}
    public Map<String, Schema.SObjectField> fieldLabelsMap {get;set;}
    public Map<String, String> labelMap {get;set;}
    public Map<String, List<sObjectWrapper>> childRecords {get;set;}
    public Map<String, List<String>> childFieldNames {get;set;}
    public Map<String, Map<String, String>> childFieldLabels {get;set;}

    public Map<Id, List<sObjectWrapper>> childRecordsById {get;set;}
    public Map<String, Map<Id, List<sObjectWrapper>>> childRecordsMap {get;set;}

    public Address billingAddress {get;set;}
    public String billingAddressStreet {get;set;}
    public String billingAddressState {get;set;}
    public String billingAddressCity {get;set;}
    public String billingAddressCountry {get;set;}
    public String billingAddressPostalCode {get;set;}

    public Address shippingAddress {get;set;}
    public String shippingAddressStreet {get;set;}
    public String shippingAddressState {get;set;}
    public String shippingAddressCity {get;set;}
    public String shippingAddressCountry {get;set;}
    public String shippingAddressPostalCode {get;set;}
    public String objLabel {get;set;}
    public String footerFieldName {get;set;}
    public String fileName {get;set;}
    public List<Id> recordIds {get;set;}
    public List<sObjectWrapper> records {get;set;}

    public Id lastId {get;set;}

    public PDFGeneratorNoSharing() {
        childRecordsById = new Map<Id, List<SObjectWrapper>>();
        childRecordsMap = new Map<String, Map<Id, List<SObjectWrapper>>>();
        
        labelMap = new Map<String,String>();
        fieldLabelsMap = new Map<String, Schema.SObjectField>();
        childRecords = new Map<String, List<SObjectWrapper>>();
        childFieldNames = new Map<String, List<String>>();
        childFieldLabels = new Map<String, Map<String, String>>();
        recordId = apexpages.currentpage().getparameters().get('id');
        fileName = apexpages.currentpage().getparameters().get('fileName');
        String recordIdsString = apexpages.currentpage().getparameters().get('recordIds');
        recordIds = (List<Id>)JSON.deserialize(recordIdsString, List<Id>.class);
        system.debug('[record Ids]: ' + recordIds);
        system.debug('[fileName]: ' + fileName);
        templateName = apexpages.currentpage().getparameters().get('templateName');

        objType = recordId.getsobjecttype();
        records = getRecord('PDFTemplate', objType);
        if(records.size() > 0) {
            lastId = records.get(records.size()-1).Id;
        }
        if(fileName != null) { Apexpages.currentPage().getHeaders().put('content-disposition', 'filename='+EncodingUtil.urlEncode(fileName,'UTF-8'));
        }
        else {
            Apexpages.currentPage().getHeaders().put('content-disposition', 'filename='+fileName);
        }
        system.debug('[end of PDFGenerator constructor]');
    }

    //Get Page Layout based on template name
    public void setPageLayout(string objName, string templateName) {
        system.debug(objName + ', ' + templateName);
        List<String> componentNameList = new List<String>{objName + '-' + templateName.trim()};
        List<Metadata.Metadata> components = Metadata.Operations.retrieve(Metadata.MetadataType.Layout, componentNameList);
        
        if(components.size() > 0) {
            this.layout = (Metadata.Layout) components.get(0);
        }
    }

    public List<SObjectWrapper> getRecord(String fieldSetName, Schema.SObjectType targetType) {
        Schema.DescribeSObjectResult describe = targetType.getDescribe();
        this.objTypeName = describe.getName();
        this.objLabel = describe.getLabel();
        setPageLayout(this.objTypeName, this.templateName);
        fieldLabelsMap = describe.fields.getMap();
        string s = 'SELECT ';
        
        //Fields
        for(Metadata.LayoutSection layoutSection : this.layout.layoutSections) {
            if(layoutSection.editHeading) {
                for(Metadata.LayoutColumn layoutColumn : layoutSection.layoutColumns) {
                    if(layoutColumn.layoutItems != null) {
                        for(Metadata.LayoutItem layoutItem : layoutColumn.layoutItems) {
                            if(layoutItem.field != null) {
                                s += layoutItem.field + ',';
                                Schema.DescribeFieldResult fDesc = fieldLabelsMap.get(layoutItem.field).getDescribe();
                                if (fDesc.getType() == Schema.DisplayType.REFERENCE) {
                                    s += fDesc.getRelationshipName() + '.Name,';
                                }
                                labelMap.put(layoutItem.field, fDesc.getLabel());
                                if(layoutItem.field.contains('Footer')) {
                                    footerFieldName = layoutItem.field;
                                }
                            }
                        }
                    }
                }
            }
        }

        //Related Lists
        if(this.layout.relatedLists != null) {
        for(Metadata.RelatedListItem relatedList : this.layout.relatedLists) {
            List<String> relList = relatedList.relatedList.split('\\.');
            system.debug('reList: ' + relList);
            string obj = relList.size() > 0 ? relList[0] : null;
            string lookup = relList.size() > 1 ? relList[1] : null;
            string sortField = relatedList.sortField;
            string sortOrder = relatedList.sortOrder == Metadata.SortOrder.Asc_x ? 'ASC': 'DESC';
            string query = 'SELECT ' + lookup + ', ';
            Map<String, Schema.SObjectField> describeChildFields = Schema.getGlobalDescribe().get(obj).getDescribe().fields.getMap();
            List<String> fieldNames = new List<String>();
            Map<String, String> fieldLabels = new Map<String, String>();
            
            for(String field : relatedList.fields) {
                if(field != 'RecordType') {
                    system.debug('field: ' + field);
                    if(field.contains('__c.NAME')) {  field = field.replace('__c.NAME', '_Name__c');
                    }
                    if(field != lookup && field != 'Sort_Order__c') {
                        query += field + ',';
                        Schema.DescribeFieldResult fDesc = describeChildFields.get(field).getDescribe();
                        if (fDesc.getType() == Schema.DisplayType.REFERENCE) {
                            query += fDesc.getRelationshipName() + '.Name,';
                        }
                        fieldNames.add(field);
                        fieldlabels.put(field, fDesc.getLabel());
                    }
                    
                }
            }
            
            if(sortField == NULL || sortField == '') {  sortField = lookup;
            }
            system.debug('SORT FIELD: ' + sortField);
            childFieldNames.put(relatedList.relatedList, fieldNames);
            childFieldLabels.put(relatedList.relatedList, fieldLabels);
            
            query = query.removeEnd(',');
            query += ' '+'FROM ' + obj;
            query += ' WHERE ' + lookup + ' IN :recordIds';
            // query += ' WHERE ' + lookup + ' = :recordIds';
            query += ' ORDER BY ' + lookup + ',' + sortField + ' ' + sortOrder;
            
            system.debug('QUERY: ' + query);
            List<SObjectWrapper> childRecordList = new List<SObjectWrapper>();
            for (sObject tmpObj : database.query(query)) {
                childRecordList.add(new sObjectWrapper(tmpObj));
            }
            
            childRecords.put(relatedList.relatedList, childRecordList);
            
            Id lookupValue = null;
            integer counter = 0;
            List<SObjectWrapper> childRecordListByParent = new List<SObjectWrapper>();
            for(SObjectWrapper obj2 : childRecordList) {
                
                system.debug('[lookup]: ' + obj2.record.get(lookup) + ' ' + lookupValue + ' ' + counter + ' ' + childRecordList.size());
                
                if((obj2.record.get(lookup) != lookupValue && lookupValue != null)) {
                    childRecordsById.put(lookupValue, childRecordListByParent);
                    system.debug('chidlRecordsById 1: ' + childRecordsById.size());
                    childRecordListByParent = new List<SObjectWrapper>();
                    // childRecordsById = new Map<Id, List<SObject>>();
                    
                    lookupValue = (Id)obj2.record.get(lookup);
                    childRecordListByParent.add(obj2);
                }
                else{
                    childRecordListByParent.add(obj2);
                    lookupValue = (Id)obj2.record.get(lookup);
                }
                counter += 1;
                if(counter == childRecordList.size()) {
                    childRecordsById.put(lookupValue, childRecordListByParent);
                    system.debug('chidlRecordsById 2: ' + childRecordsById.size());
                    childRecordListByParent = new List<SObjectWrapper>();
                }
                
            }
            for(Id i : recordIds) {
                if(childRecordsById.get(i) == null) {
                    childRecordsById.put(i, new List<SObjectWrapper>());
                }
            }
            childRecordsMap.put(relatedList.relatedList, childRecordsById);
        }}

        s = s.removeEnd(',');
        s += ' '+'FROM ' + targetType + ' WHERE ID IN :recordIds';
        // s += ' '+'FROM ' + targetType + ' WHERE ID = :recordIds';
        // s += ''+' '+'Limit 1';
        List<SObjectWrapper> sts = new List<SObjectWrapper>();
        
        for(SObject st : database.query(s)){
            sts.add(new sObjectWrapper(st));
            if(s.contains('BillingAddress')) {
                billingAddress = (Address)st.get('BillingAddress');
                billingAddressStreet = billingAddress.getStreet() != null ? billingAddress.getStreet() : '';
                billingAddressState = billingAddress.getState() != null ? billingAddress.getState() : '';
                billingAddressCity = billingAddress.getCity() != null ? billingAddress.getCity() : '';
                billingAddressCountry = billingAddress.getCountry() != null ? billingAddress.getCountry() : '';
                billingAddressPostalCode = billingAddress.getPostalCode() != null ? billingAddress.getPostalCode() : '';
            }
            
            if(s.contains('ShippingAddress')) {
                shippingAddress = (Address)st.get('ShippingAddress');
                shippingAddressStreet = shippingAddress.getStreet() != null ? shippingAddress.getStreet() : '';
                shippingAddressState = shippingAddress.getState() != null ? shippingAddress.getState() : '';
                shippingAddressCity = shippingAddress.getCity() != null ? shippingAddress.getCity() : '';
                shippingAddressCountry = shippingAddress.getCountry() != null ? shippingAddress.getCountry() : '';
                shippingAddressPostalCode = shippingAddress.getPostalCode() != null ? shippingAddress.getPostalCode() : '';
            }
        }
        
        return sts;
    }

    public class sObjectWrapper {
        public sObject record { get; set; }

        public Id Id {
            get {
                return record.Id;
            }
        }

        private Map<String, Object> recordMapCache = null;
        public Map<String, Object> recordMap {
            get {
                if (recordMapCache == null) {
                    recordMapCache = new Map<String, Object>();
                    Schema.SObjectType targetType = record.getSObjectType();
                    Map<String, Schema.SObjectField> fieldMap = targetType.getDescribe().fields.getMap();
                    for (Schema.SObjectField fieldObj : fieldMap.values()) {
                        Schema.DescribeFieldResult fieldDesc = fieldObj.getDescribe();
                        string fieldName = fieldDesc.getName();
                        try {
                            Object fieldVal = record.get(fieldName);
                            if (fieldVal == null) {
                                fieldVal = '';
                            } else {
                                if (fieldDesc.getType() == Schema.DisplayType.CURRENCY) {
                                    fieldVal = '$' + fieldVal;
                                }
                                if (fieldDesc.getType() == Schema.DisplayType.BOOLEAN) {
                                    fieldVal = fieldVal == true ? 'Yes' : 'No';
                                }
                                if (fieldDesc.getType() == Schema.DisplayType.REFERENCE) {
                                    fieldVal = record.getSObject(fieldDesc.getRelationshipName()).get('Name');
                                }
                                if (fieldDesc.getType() == Schema.DisplayType.DATETIME) {
                                    fieldVal = ((DateTime)fieldVal).format();
                                }
                                if (fieldDesc.getType() == Schema.DisplayType.DATE) {
                                    fieldVal = ((Date)fieldVal).format();
                                }
                            }
                            if (fieldVal instanceOf String) {
                                fieldVal = ((String)fieldVal).replace('\n', '<br />');
                            }
                            recordMapCache.put(fieldName, fieldVal);
                        } catch (Exception ex) {}
                    }
                }
                return recordMapCache;
            }
        }

        public sObjectWrapper(sObject record) {
            this.record = record;
        }
    }

}