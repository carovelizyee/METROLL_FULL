public with sharing class OperatorsPrintAvailCoils {
    
    public static string SCRAP_COIL_MATERIAL_NAME = 'SCRAP-COIL';
    public Id woId { get; set; }
    public WorkOrder__c wo { get; set; }
    public List<Coil_Inventory__c> coilOptions { get; set; }
    public List<Coil_Inventory__c> coilOptionsSecondary { get; set; }
    public List<String> fields { get; set; }
    public boolean additionalCoils { get; set; }

    public OperatorsPrintAvailCoils() {

        woId = apexpages.currentpage().getparameters().get('id');

        LoadData();
    }

    private void LoadData() {

        // Query Work Order
        String query = 'SELECT Id, Logo__c,Needed_Coil_Name__c, Product_Name__c,Work_Order_Total_Linear_Ft__c, Operator_Printed__c' +
                        ', Product_to_Manufacture__r.Product_Catalog_Name__c, Is_this_a_Trim_Work_Order__c' +
                        ', Product_to_Manufacture__r.Product_Catalog_Name__r.Raw_Material_Assigned__c';

        Set<String> usedFields = new Set<String> { 'Id', 'Needed_Coil_Name__c', 'Work_Order_Total_Linear_Ft__c', 'Operator_Printed__c' };
        for (Schema.FieldSetMember fsm : SObjectType.WorkOrder__c.FieldSets.Operators_Detail_View.getFields()) {
            if (!usedFields.contains(fsm.getFieldPath())) {
                query += ', ' + fsm.getFieldPath();
                usedFields.add(fsm.getFieldPath());
            }
        }
        for (Schema.FieldSetMember fsm : SObjectType.WorkOrder__c.FieldSets.Operators_Editable_Fields.getFields()) {
            if (!usedFields.contains(fsm.getFieldPath())) {
                query += ', ' + fsm.getFieldPath();
                usedFields.add(fsm.getFieldPath());
            }
        }
        query += ' FROM WorkOrder__c WHERE Id = :woId';

        wo = Database.query(query);

        LoadAvailableCoils();


    }
    
    
    private void LoadAvailableCoils() {
        additionalCoils = false;
        coilOptions = new List<Coil_Inventory__c>();
        coilOptionsSecondary = new List<Coil_Inventory__c>();
        Set<Id> matIds = new Set<Id>();
        Set<Id> matCoilReqIds = new Set<Id>();
        
        fields = new List<String>();
        fields.add('Name');
        fields.add('Coil_Vendor_Name__c');
        fields.add('Reference_Vendor_Coil_ID__c');
        fields.add('Material_Description__c');
        fields.add('Total_Linear_Ft_Remaining__c');
        fields.add('Estimated_Weight_Remaining__c');
        
        // Get the Scrap option
        for (Material__c mat : [SELECT Id FROM Material__c WHERE Name = :SCRAP_COIL_MATERIAL_NAME]) {
            matIds.add(mat.Id);
        }

        // Get the material id of raw material assigned coil options
        if(wo.Is_this_a_Trim_Work_Order__c == true){
            if (wo.Needed_Coil_Name__c != null  ) {
                matIds.add(wo.Needed_Coil_Name__c);
            }
            
            if (wo.Needed_Coil_Name__c != null && wo.Product_Name__c != null) {
                for (Coil_Requirement__c cReq : [SELECT Id, valMaterialID__c FROM Coil_Requirement__c  WHERE vProductID__c = :wo.Product_Name__c   AND valMaterialID__c NOT IN : matIds]) { 
                                                     matCoilReqIds.add(cReq.valMaterialID__c);
                                                 }
            }
            
            
        }
        else{
            
            if (wo.Product_to_Manufacture__r != null && wo.Product_to_Manufacture__r.Product_Catalog_Name__r != null ) {
                matIds.add(wo.Product_to_Manufacture__r.Product_Catalog_Name__r.Raw_Material_Assigned__c);
            }
            
            if (wo.Product_to_Manufacture__r != null && wo.Product_to_Manufacture__r.Product_Catalog_Name__c != null) {
                for (Coil_Requirement__c cReq : [SELECT Id, valMaterialID__c FROM Coil_Requirement__c  WHERE vProductID__c = :wo.Product_to_Manufacture__r.Product_Catalog_Name__c  AND valMaterialID__c NOT IN : matIds]) {  
                                                     matCoilReqIds.add(cReq.valMaterialID__c);
                                                 }
            }
        }

        if (matIds.size() > 0) {
            for (Coil_Inventory__c cReq : [SELECT Id, Name, Coil_Vendor_Name__c,Reference_Vendor_Coil_ID__c,Material_Description__c,Total_Linear_Ft_Remaining__c,Estimated_Weight_Remaining__c, Material_Name__r.Name FROM Coil_Inventory__c 
                                            WHERE Material_Name__c IN :matIds AND Coil_Used_Completely__c != true AND (Material_Name__r.Name = :SCRAP_COIL_MATERIAL_NAME OR Total_Linear_Ft_Remaining__c > 0)  ORDER BY Estimated_Cost_per_LF__c DESC]) {
                coilOptions.add(cReq);
                
            }
        }
        if (matCoilReqIds.size() > 0) {
            for (Coil_Inventory__c cReq : [SELECT Id, Name,Coil_Vendor_Name__c,Reference_Vendor_Coil_ID__c, Material_Description__c,Total_Linear_Ft_Remaining__c,Estimated_Weight_Remaining__c, Material_Name__r.Name FROM Coil_Inventory__c 
                                            WHERE Material_Name__c IN :matCoilReqIds AND Coil_Used_Completely__c != true AND (Material_Name__r.Name = :SCRAP_COIL_MATERIAL_NAME OR Total_Linear_Ft_Remaining__c > 0)
                                           ORDER BY Estimated_Cost_per_LF__c DESC]) {
                coilOptionsSecondary.add(cReq);
                
            }
        }
        if(coilOptionsSecondary.size()>0) additionalCoils = true;
    }

}