global with sharing class WorkOrdersWeekScheduleBatch implements Database.Batchable<sObject> {

    private Boolean isUrgent;
    private String machineName;
    private static final ID Manufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();

    global WorkOrdersWeekScheduleBatch(Boolean isUrgent, String machineName) {
        this.isUrgent = isUrgent;
        this.machineName = machineName;
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return WorkOrdersWeekSchedule.getWOQueryLocator(this.isUrgent, this.machineName);
    }
     
    global void execute(Database.BatchableContext BC, List<WorkOrder__c> workOrders) {
        if (!workOrders.isEmpty()) {
            processWorkOrder(workOrders.get(0));
        }
    }
          
    global void finish(Database.BatchableContext BC) {
        Machines_Order__c moObj = Machines_Order__c.getOrgDefaults();
        if (moObj != null) {
            List<WorkOrder__c> woLst;
            Scheduling__c prevScheduling;
            List<String> mOrder =  moObj.Order__c?.split(',');
            if (this.machineName == null) {
                woLst = getNonUrgentWOQueryLocator(mOrder.get(0));
                Machine__c machine = WorkOrdersWeekSchedule.getMachine(mOrder.get(0));
                if(machine != null){
                    List<Scheduling__c> prevList = WorkOrdersWeekSchedule.getMachinePreviousUrgentScheduling(machine.Id);
                    prevScheduling = prevList == null || prevList.isEmpty() ? null : prevList.get(0);
                    
                    WorkOrdersWeekNonUrgentScheduleBatch b = new WorkOrdersWeekNonUrgentScheduleBatch(woLst, prevScheduling, mOrder.get(0));
                    Database.executeBatch(b, 1);
                }
            } 
        }
    }

    public void processWorkOrder(WorkOrder__c wo) {
        System.debug('WorkOrdersWeekScheduleBatch.processWorkOrder work order ID: ' + wo.Id);
        WorkOrdersWeekSchedule.assignCoils(wo); 
        wo = WorkOrdersWeekSchedule.calculateProductionTime(wo,wo.Machine__c);
        
        wo.To_Be_Scheduled__c = false;
        if(wo.Override_Status_On_Hol__c == false){
            wo.Status__c = 'New';
            if(wo.RecordTypeId == Manufactured && (WO.Total_Linear_Ft_used__c > 0 || wo.Operator_Printed__c || wo.IsMachineSettled__c)){
                wo.Status__c = 'In Progress';
            }
        }
        update wo;

        //TODO: new logic for 2-part WO scheduling
        Boolean is2PartWO = String.isNotBlank(wo.Pre_Step_Machine__c);
        Scheduling__c preMachineSchedule;
        //Schedule the WO if it is NOT a 2-part WO
        // or
        // if it is a 2-part WO schedule the first part if it not scheduled yet or finished
        if ( is2PartWO == true){
            if( wo.Pre_Machine_Schedule_End__c == null ||
               (wo.Pre_Machine_Schedule_End__c != null && wo.Pre_Schedule_Bundle_Completed__c == false)) {

                wo = WorkOrdersWeekSchedule.calculateProductionTime(wo, wo.Pre_Step_Machine__c);
                preMachineSchedule = WorkOrdersWeekSchedule.processWorkOrder(wo, this.isUrgent, wo.Pre_Step_Machine__c, null);

                if (preMachineSchedule != null) {
                    if (is2PartWO && wo.Pre_Machine_Schedule_End__c == null) {
                        wo.Pre_Machine_Schedule_End__c = preMachineSchedule.EndTime__c;
                        update wo;
                    }
                }
            }

        }

        //Schedule the second part of the WO if it is a 2-part WO
        //if(is2PartWO == true &&  wo.Pre_Machine_Schedule_End__c != null ){

            wo = WorkOrdersWeekSchedule.calculateProductionTime(wo, wo.Machine__c);
            Scheduling__c sch = WorkOrdersWeekSchedule.processWorkOrder(wo, this.isUrgent, wo.Machine__c, preMachineSchedule);

        //}

    } 
    
    public static List<WorkOrder__c> getNonUrgentWOQueryLocator(String machineName) {
        return [
            SELECT Id, Machine__c, Pre_Step_Machine__c, Pre_Machine_Schedule_End__c, To_Be_Scheduled__c, Has_Schedulings_for_the_Week__c, Production_Time_In_Minutes__c, Slitting_Time__c, Work_Order_Total_Linear_Ft__c,  
                Product_Name__r.Products__c, Needed_Coil_Name__c, Needed_Coil_Name__r.Coil_Width__c, Bundles__c, Needed_Coil_Name__r.Coil_Gauge__c,
                Product_to_Manufacture__r.Coil_Gauge__c, Product_Name__r.Sub_Profile_3__c, Product_Name__r.Sub_Profile_1__c,  Total_Linear_Ft_used__c, Operator_Printed__c, Override_Status_On_Hol__c,
                Product_Name__r.Sub_Profile_2__c, Product_Name__r.Profile__c, Product_Name__r.Color__c,  IsMachineSettled__c, RecordTypeId, 
                Work_Order_Due_Date__c, Product_Name__r.Family, Is_this_a_Trim_Work_Order__c, Product_Name__c, Product_to_Manufacture__c, 
                Product_to_Manufacture__r.Product_Catalog_Name__c, Product_to_Manufacture__r.Product_Catalog_Name__r.Raw_Material_Assigned__c,  Pre_Schedule_Bundle_Completed__c,
                (SELECT Num_Qty_of_Pieces__c, Punch__c, Total_Length_in_Inches__c, Number_of_Bends__c FROM Order_Line_Items__r), 
                (SELECT StartTime__c, EndTime__c FROM Scheduling__r), 
                (SELECT Coil_ID__r.Total_Linear_Ft_Remaining__c, Linear_Feet_Used__c, Linear_Feet_Scrapped__c FROM Coil_Usages__r)
                FROM WorkOrder__c 
                WHERE To_Be_Scheduled__c = true
                AND Work_Order_Due_Date__c > :Date.today()
                AND Urgent__c = false
                AND ((Machine__c = :machineName AND Pre_Step_Machine__c = null) OR
                     (Machine__c = :machineName AND Pre_Machine_Schedule_End__c != null) OR
                     (Pre_Step_Machine__c = :machineName AND Pre_Machine_Schedule_End__c = null))
                AND Status__c != 'Completed'
                ORDER BY Work_Order_Due_Date__c ASC
        ];
    }
}