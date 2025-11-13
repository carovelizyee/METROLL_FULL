public class PDFGeneratorMultipleRelatedList {
    
    
    public String accountFieldName {get;set;}
    public String accountName {get;set;}
    public String objTypeName {get;set;}
    public SObjectType objType {get;set;} 
    public Id recordId {get;set;}
    
    public string templateName {get;set;}
    public Metadata.Layout layout {get;set;}
    public Map<String, Schema.SObjectField> fieldLabelsMap {get;set;}
    public Map<String, String> labelMap {get;set;}
    public Map<String, String> TotalsRow {get;set;}
    public Map<String, List<SObject>> childRecords {get;set;}
    public Map<String, List<SObject>> childRecords2 {get;set;}
    public List<String> childFieldNames {get;set;}
    public List<String> childFieldNames2 {get;set;}
    public List<SObject> childRecordList{get;set;}
    public List<SObject> childRecordList2{get;set;}
    public String objectRef{get;set;}
    public boolean twoRelatedLists { get; set; }
        
    public Map<Id, List<SObject>> childRecordsById {get;set;}
    public Map<String, Map<Id, List<SObject>>> childRecordsMap {get;set;}
    
    public String objLabel {get;set;}
    public String footerFieldName {get;set;}
    public String fileName {get;set;}
    public List<Id> recordIds {get;set;}
    public List<SObject> records {get;set;}
    
    public Id lastId {get;set;}
    
    public PDFGeneratorMultipleRelatedList() {
        childRecordsById = new Map<Id, List<SObject>>();
        childRecordsMap = new Map<String, Map<Id, List<SObject>>>();
        TotalsRow = new Map<String,String>();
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
        twoRelatedLists = false;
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
            Boolean firstTime = true;
            for(Metadata.RelatedListItem relatedList : this.layout.relatedLists) {
                queryFirstHalf = '';
                queryInsideSelect = '';
                querySecondHalf = '';
                List<String> relList = relatedList.relatedList.split('\\.');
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
                
                query = query.removeEnd(',');
                // First Related List
                if(childFieldNames.isEmpty()){ 
                    childFieldNames=fieldNames;
                    queryFirstHalf = query;
                    querySecondHalf += ' FROM ' + obj;
                    querySecondHalf += ' WHERE ' + lookup + ' IN :recordIds';
                    querySecondHalf += ' ORDER BY ' + lookup + ',' + sortField + ' ' + sortOrder;
                }
                else{ // Second Related List
                    childFieldNames2=fieldNames;
                    queryFirstHalf = query;
                    querySecondHalf += ' FROM ' + obj;
                    querySecondHalf += ' WHERE ' + lookup + ' IN :recordIds';
                    querySecondHalf += ' ORDER BY ' + lookup + ',' + sortField + ' ' + sortOrder;
                }            
                
                String fullQuery = queryFirstHalf + querySecondHalf;
                if(firstTime){
                    childRecordList = database.query(fullQuery);
                    childRecords.put(rlrl, childRecordList);
                    firstTime = false;
                }
                else{
                    childRecordList2 = database.query(fullQuery);
                    if(childRecordList2.size()>0){
                        twoRelatedLists = true;
                        if(obj == 'Coil_Usage__c'){
                            Integer totalLFRemaining = 0;
                            Integer totalEstWeight = 0;
                            List<Coil_Usage__c> coilUsage = childRecordList2;
                            for(Coil_Usage__c childRecord : coilUsage){
                                if(childRecord.Coil_Material_Description__c != 'Designated as Scrap Coil'){
                                	totalLFRemaining += childRecord.Total_LF_Remaining__c != null ? (Integer) childRecord.Total_LF_Remaining__c : 0;
                                	totalEstWeight += childRecord.Estimated_Weight_Remaining_LBS__c != null ? (Integer) childRecord.Estimated_Weight_Remaining_LBS__c : 0;
                                }
                            }
                            TotalsRow.put('Coil_ID_Name__c', 'Total');
                            TotalsRow.put('Total_LF_Remaining__c', String.valueOf(totalLFRemaining));
                            TotalsRow.put('Coil_Material_Description__c', '');
                            TotalsRow.put('Estimated_Weight_Remaining_LBS__c', String.valueOf(totalEstWeight));
                            TotalsRow.put('Coil_Vendor_Name__c', ''); 
                            TotalsRow.put('Reference_Vendor_Coil_ID__c', ''); 
                        }
                    }
                    childRecords.put(rlrl, childRecordList2);
                }
            }
            
            for(Id i : recordIds) {
                if(childRecordsById.get(i) == null) {
                    childRecordsById.put(i, new List<SObject>());
                }
            }
            childRecordsMap.put(rlrl, childRecordsById);
        }
        
        s = s.removeEnd(',');
        s += ' '+'FROM ' + targetType + ' WHERE ID IN :recordIds';
        List<SObject> sts = database.query(s);
        System.debug('Value of ChildRecordList1 '+childRecordList);
        System.debug('Value of ChildRecordList2 '+childRecordList2);
        
        return sts;
        
    }
}