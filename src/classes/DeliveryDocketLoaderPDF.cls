public class DeliveryDocketLoaderPDF {
    Public List<Order_Line_Item__c> OLIsSelected {get;set;}
    Public Id OLIsSelectedIds {get;set;}
    public List<SObject> records {get;set;}
    Public Id recordId {get;set;}
    public Metadata.Layout layout {get;set;}
    public String objTypeName {get;set;}
    public SObjectType objType {get;set;} 
    public String objLabel {get;set;}
    public Map<String, Schema.SObjectField> fieldLabelsMap {get;set;}
    public Map<String, String> labelMap {get;set;}
    public String footerFieldName {get;set;}
    public Id lastId {get;set;}
    public String fileName {get;set;}
    public String signature {get;set;}
    public Date today {get;set;}
    public DeliveryDocketLoaderPDF(){
        recordId = apexpages.currentpage().getparameters().get('id');
        labelMap = new Map<String,String>();
        today =date.today();
        Id recordIdsString = apexpages.currentpage().getparameters().get('packSlip');
        OLIsSelectedIds = recordIdsString;
        String query = 'SELECT Id,Order__r.SignatureURL__c,Order__r.Signature_Date__c,order__r.Most_Recent_Signature__c,order__r.Signature_Name__c';
        for (Schema.FieldSetMember fsm : SObjectType.Order_Line_Item__c.FieldSets.Generate_Delivery.getFields()) {
            if (fsm.getFieldPath() != 'Id') {
                query += ', ' + fsm.getFieldPath();
            }
        }
        query += ' FROM Order_Line_Item__c WHERE Packing_Slip__c = : OLIsSelectedIds Order By Sort_Order__c';
        

        OLIsSelected = Database.query(query);
        if(OLIsSelected[0].Order__r.Signature_Date__c == null){
            OLIsSelected[0].Order__r.Signature_Date__c = date.today();
        }
        objType = recordId.getsobjecttype();
        records = getRecord('DeliveryDocket',objType);
        if(records.size() > 0) {
            lastId = records.get(records.size()-1).Id;
        }
        if(fileName != null) {
            Apexpages.currentPage().getHeaders().put('content-disposition', 'filename='+EncodingUtil.urlEncode(fileName,'UTF-8'));
        }
        else {
            Apexpages.currentPage().getHeaders().put('content-disposition', 'filename='+fileName);
        }
        
    }
    //Get Page Layout based on template name
    public void setPageLayout(string objName, string templateName) {
        system.debug(objName + ', ' + templateName);
        List<String> componentNameList = new List<String>{'Order' + '-' + 'DeliveryDocket'};
            List<Metadata.Metadata> components = Metadata.Operations.retrieve(Metadata.MetadataType.Layout, componentNameList);
        
        if(components.size() > 0) {
            this.layout = (Metadata.Layout) components.get(0);
        }
    }
	public List<SObject> getRecord(String fieldSetName,Schema.SObjectType targetType) {
        Schema.DescribeSObjectResult describe = targetType.getDescribe();
        this.objTypeName = describe.getName();
        this.objLabel = describe.getLabel();
        setPageLayout(describe.getName(), 'Template');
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
        
        s = s.removeEnd(',');
        s += ' '+'FROM ' + targetType + ' WHERE ID = :recordId';
        List<SObject> sts = database.query(s);

        
        return sts;
    }


}