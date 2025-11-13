public class DocketPDFGenerator {
    
    public String accountFieldName {get;set;}
    public String accountName {get;set;}
    public String objTypeName {get;set;}
    public SObjectType objType {get;set;} 
    public Id recordId {get;set;}
    
    public string templateName {get;set;}
    public Metadata.Layout layout {get;set;}
    public Map<String, Schema.SObjectField> fieldLabelsMap {get;set;}
    public Map<String, String> labelMap {get;set;}
    public Map<String, List<SObject>> childRecords {get;set;}
    public Map<String, List<SObject>> childRecords2 {get;set;}
    public List<String> childFieldNames {get;set;}
    public List<String> childFieldNames2 {get;set;}
    public List<SObject> childRecordList{get;set;}
    public String objectRef{get;set;}
    
    public Map<Id, List<SObject>> childRecordsById {get;set;}
    public Map<String, Map<Id, List<SObject>>> childRecordsMap {get;set;}

    public String objLabel {get;set;}
    public String footerFieldName {get;set;}
    public String fileName {get;set;}
    public List<Id> recordIds {get;set;}
    public List<SObject> records {get;set;}
    
    public Id lastId {get;set;}
    
    public DocketPDFGenerator() {
        childRecordsById = new Map<Id, List<SObject>>();
        childRecordsMap = new Map<String, Map<Id, List<SObject>>>();
        
        labelMap = new Map<String,String>();
        fieldLabelsMap = new Map<String, Schema.SObjectField>();
        childRecords = new Map<String, List<SObject>>();
        // first related list
        childFieldNames = new List<String>();
        // second related list
        childFieldNames2 = new List<String>();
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
        if(fileName != null) {
            Apexpages.currentPage().getHeaders().put('content-disposition', 'filename='+EncodingUtil.urlEncode(fileName,'UTF-8'));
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
    
    public List<SObject> getRecord(String fieldSetName,Schema.SObjectType targetType) {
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
                                labelMap.put(layoutItem.field, fieldLabelsMap.get(layoutItem.field).getDescribe().getLabel());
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
            // double related lists
            String queryFirstHalf = '';
            String queryInsideSelect = '';
            String querySecondHalf = '';
            String rlrl = '';
            for(Metadata.RelatedListItem relatedList : this.layout.relatedLists) {
                List<String> relList = relatedList.relatedList.split('\\.');
                system.debug('reList: ' + relList);
                if(rlrl == '')
                	rlrl = relatedList.relatedList;
                string obj = relList.size() > 0 ? relList[0] : null;
                string lookup = relList.size() > 1 ? relList[1] : null;
                string sortField = relatedList.sortField;
                string sortOrder = relatedList.sortOrder == Metadata.SortOrder.Asc_x ? 'ASC': 'DESC';
                string query = 'SELECT ' + lookup + ', ';
                SObjectType describeChild = Schema.getGlobalDescribe().get(obj);
                List<String> fieldNames = new List<String>();
                
                for(String field : relatedList.fields) {
                    if(field != 'RecordType') {
                        system.debug('field: ' + field);
                        if(field.contains('__c.NAME')) {
                            field = field.replace('__c.NAME', '_Name__c');
                        }
                        if(field != lookup && field != 'Sort_Order__c') {
                            query += field + ',';
                            fieldNames.add(field);
                        }
                        
                    }
                }
                
                if(sortField == NULL || sortField == '') {
                    sortField = lookup;
                }
                system.debug('SORT FIELD: ' + sortField);
                
                query = query.removeEnd(',');
                
                if(childFieldNames.isEmpty()){ 
                    childFieldNames=fieldNames;
                    queryFirstHalf = query;
                    querySecondHalf += ' FROM ' + obj;
                    querySecondHalf += ' WHERE ' + lookup + ' IN :recordIds';
                    querySecondHalf += ' ORDER BY Date_Order_Released__c, ' + lookup + ',' + sortField + ' ' + sortOrder;
                }
                else{
                    childFieldNames2=fieldNames;
                    objectRef = obj.replace('__c', 's__r');
                    query += ', Selected__c, Id '+'FROM ' + objectRef;
                    query += ' WHERE Order_Line_WO_Status__c != \'Picked Up Or Delivered\'';
                    query += ' ORDER BY ' + sortField + ' ' + sortOrder;
                    queryInsideSelect =',( '+ query+') ';
                }
                System.debug('childFieldNames '+childFieldNames);
                System.debug('childFieldNames2 '+childFieldNames2);
                
            }
            String fullQuery = queryFirstHalf + queryInsideSelect + querySecondHalf;
            childRecordList = database.query(fullQuery);
            childRecords.put(rlrl, childRecordList);
            
            for(Id i : recordIds) {
                if(childRecordsById.get(i) == null) {
                    childRecordsById.put(i, new List<SObject>());
                }
            }
            childRecordsMap.put(rlrl, childRecordsById);
        }
        
        s = s.removeEnd(',');
        s += ' '+'FROM ' + targetType + ' WHERE ID IN :recordIds';
        // s += ' '+'FROM ' + targetType + ' WHERE ID = :recordIds';
        // s += ''+' '+'Limit 1';
        List<SObject> sts = database.query(s);

        
        return sts;
    }
}