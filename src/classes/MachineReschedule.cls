public class MachineReschedule {
    public List<Scheduling__c> lineItems {get;set;}
    public Id recordId {get;set;}
    public integer step {get;set;}
    public List<String> fieldNames {get;set;} 
    public String machineName {get;set;}
    
    public MachineReschedule(){
        recordId = apexpages.currentpage().getparameters().get('recordId');
        machineName = [SELECT id, name from Machine__c where id = :recordId].name;
        lineItems = [SELECT id, IsUrgent__c, Operator__c, Operator__r.Name, Selected__c, 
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
    }
    
    Public Void confirm(){
        List<Scheduling__c> toDeleteSchedules = new List<Scheduling__c>();
        DateTime startTime;
        for(Scheduling__c sch : lineItems){
            if(sch.get('Selected__c') == true){ 
                startTime = sch.StartTime__c;
                break;
            }
        }
        System.debug('StartTime  ' + startTime);
        if(startTime != null){
            toDeleteSchedules = [SELECT id, IsUrgent__c, Operator__c, Operator__r.Name, Selected__c, 
                                 WorkOrder__c, WorkOrder__r.Name, StartTime__c, EndTime__c 
                                 FROM Scheduling__c 
                                 WHERE Machine__c = :recordId AND StartTime__c >= :startTime
                                 Order By StartTime__c ASC
                                ];
            if(toDeleteSchedules.size() > 0)
                delete toDeleteSchedules;
            step = 1;
            WorkOrdersWeekSchedule.prepareWOToBeScheduledOneMachine(machineName);
            
            WorkOrdersWeekScheduleBatch b = new WorkOrdersWeekScheduleBatch(true, null);
            Database.executeBatch(b, 1);
        }
    }
    public PageReference exit(){
        return new PageReference('/'+ recordId);
    }
    public PageReference cancel(){
        return new PageReference('/'+ recordId);
    }
}