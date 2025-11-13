public class MachineAddOperator {
    public List<Scheduling__c> lineItems {get;set;}
    public Id recordId {get;set;}
    public integer step {get;set;}
    public List<String> fieldNames {get;set;} 
    public String machineName {get;set;}
    public Scheduling__c newSchedule {get;set;}
    
    public MachineAddOperator(){
        recordId = apexpages.currentpage().getparameters().get('recordId');
        machineName = [SELECT id, name from Machine__c where id = :recordId].name;
        lineItems = [SELECT id, IsUrgent__c, Operator__c, Operator__r.Name, Selected__c, COT_Stamped__c, Machine__c,
                     WorkOrder__c, WorkOrder__r.Name, StartTime__c, EndTime__c, Placeholder_Scheduling__c
                     FROM Scheduling__c 
                     WHERE Machine__c = :recordId
                     Order By StartTime__c ASC
                    ];
        for(Scheduling__c sch : lineItems){
            sch.Selected__c = false;
        }
        step = 0;
        fieldNames = new List<String>();
        fieldNames.add('Selected__c');
        fieldNames.add('WorkOrder__r.Name');
        fieldNames.add('Operator__r.Name');
        fieldNames.add('StartTime__c');
        fieldNames.add('EndTime__c');
        fieldNames.add('IsUrgent__c');
        fieldNames.add('Placeholder_Scheduling__c');
        newSchedule = new Scheduling__c();
    }
    
    Public Void confirm(){
        List<Scheduling__c> toCreateSchedules = new List<Scheduling__c>();
        Set<Id> workOrderIds = new Set<Id>();
        if(newSchedule.Operator__c != null){
            for(Scheduling__c sch : lineItems){
                if(sch.Selected__c && sch.WorkOrder__c != null && !workOrderIds.contains(sch.WorkOrder__c)){
                    workOrderIds.add(sch.WorkOrder__c);
                    Scheduling__c newSch = new Scheduling__c();
                    //newSch.Coil_Name_to_be_Used__c = sch.Coil_Name_to_be_Used__c;
                    //newSch.COT__c = sch.COT__c;
                    newSch.COT_Stamped__c = sch.COT_Stamped__c;
                    newSch.EndTime__c = sch.EndTime__c;
                    newSch.IsUrgent__c = sch.IsUrgent__c;
                    newSch.Machine__c = sch.Machine__c;
                    newSch.Operator__c = newSchedule.Operator__c;
                    newSch.StartTime__c = sch.StartTime__c;
                    //newSch.Work_Order_Calculated_Production_Time__c = sch.Work_Order_Calculated_Production_Time__c;
                    //newSch.Work_Order_Description__c = sch.Work_Order_Description__c;
                    //newSch.Work_Order_Due_Date__c = sch.Work_Order_Due_Date__c;
                    //newSch.Work_Order_Qty_Ordered__c = sch.Work_Order_Qty_Ordered__c;
                    newSch.WorkOrder__c = sch.WorkOrder__c;
                    toCreateSchedules.add(newSch);
                }
            }
            if(toCreateSchedules.size() > 0){
                insert toCreateSchedules;
            }
            step = 1;
        }
    }
    public void selectAll(){
        for(Scheduling__c sch : lineItems){
            sch.Selected__c = true;
        }
    }
    public PageReference exit(){
        return new PageReference('/'+ recordId);
    }
    public PageReference cancel(){
        return new PageReference('/'+ recordId);
    }
}