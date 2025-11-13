public with sharing class OperatorsWorkOrders {
    
    
    public String workorderSearch { get; set; }
    public List<WorkOrder__c> workOrders { get; set; }
    public boolean hasWorkOrders {
        get {
            return workOrders != null && workOrders.size() > 0;
        }
    }
    public integer noColumns {
        get {
            return SObjectType.WorkOrder__c.FieldSets.Operators_List_View.getFields().size();
        }
    }

    public OperatorsWorkOrders() {

        Set<String> statuses = new Set<String> { 'New', 'In Progress', 'Ready to Review', 'Further Review Required'};

        String query = 'SELECT Id';
        for (Schema.FieldSetMember fsm : SObjectType.WorkOrder__c.FieldSets.Operators_List_View.getFields()) {
            if (fsm.getFieldPath() != 'Id') {
                query += ', ' + fsm.getFieldPath();
            }
        }
        query += ' FROM WorkOrder__c WHERE Status__c IN :statuses ORDER BY Work_Order_Due_Date__c NULLS FIRST LIMIT 1000';

        workOrders = Database.query(query);
    }
    public void search(){
        Set<String> statuses = new Set<String> { 'New', 'In Progress', 'Ready to Review', 'Further Review Required'};
        String query = 'SELECT Id';
        for (Schema.FieldSetMember fsm : SObjectType.WorkOrder__c.FieldSets.Operators_List_View.getFields()) {
            if (fsm.getFieldPath() != 'Id') {
                query += ', ' + fsm.getFieldPath();
            }
        }
        query += ' FROM WorkOrder__c WHERE Status__c IN :statuses AND name like \'%'+workorderSearch+'%\' ORDER BY Work_Order_Due_Date__c NULLS FIRST LIMIT 1000'; 
        
        workOrders = Database.query(query);
    }

}